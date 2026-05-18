module FIFO(FIFO_if.DUT fifo_if);
parameter FIFO_WIDTH = 16;
parameter FIFO_DEPTH = 8;
localparam max_fifo_addr = $clog2(FIFO_DEPTH);

reg [FIFO_WIDTH-1:0] mem [FIFO_DEPTH-1:0];

reg [max_fifo_addr-1:0] wr_ptr, rd_ptr;
reg [max_fifo_addr:0] count;

always @(posedge fifo_if.clk or negedge fifo_if.rst_n) begin
	if (!fifo_if.rst_n) begin
		wr_ptr <= 0;
		fifo_if.overflow <= 0; //BUG: sequential should be reset
	end
	else if (fifo_if.wr_en && count < FIFO_DEPTH) begin
		mem[wr_ptr] <= fifo_if.data_in;
		fifo_if.wr_ack <= 1;
		wr_ptr <= wr_ptr + 1;
	end
	else begin 
		fifo_if.wr_ack <= 0; 
		if (fifo_if.full & fifo_if.wr_en)
			fifo_if.overflow <= 1;
		else
			fifo_if.overflow <= 0;
	end
end

always @(posedge fifo_if.clk or negedge fifo_if.rst_n) begin
	if (!fifo_if.rst_n) begin
		rd_ptr <= 0;
		fifo_if.underflow <= 0; //BUG: sequential should be reset
		//fifo_if.data_out <= 0;
	end
	else if (fifo_if.rd_en && count != 0) begin
		fifo_if.data_out <= mem[rd_ptr];
		rd_ptr <= rd_ptr + 1;
	end
	else begin //BUG: underflow is sequential
		if (fifo_if.empty && fifo_if.rd_en) fifo_if.underflow <= 1;
		else fifo_if.underflow <= 0;
	end
end

always @(posedge fifo_if.clk or negedge fifo_if.rst_n) begin
	if (!fifo_if.rst_n) begin
		count <= 0;
	end
	else begin
		if	( ({fifo_if.wr_en, fifo_if.rd_en} == 2'b10) && !fifo_if.full) 
			count <= count + 1;
		else if ( ({fifo_if.wr_en, fifo_if.rd_en} == 2'b01) && !fifo_if.empty)
			count <= count - 1;
		//bug detected
		else if ( ({fifo_if.wr_en, fifo_if.rd_en} == 2'b11) && fifo_if.empty)
			count <= count + 1;
		// Bug detected: Unhandled cases,  If a read and write enables were high and the FIFO was FIFO_IF.full, only reading will take place.
		else if ( ({fifo_if.wr_en, fifo_if.rd_en} == 2'b11) && fifo_if.full)
			count <= count - 1;
	end
end

assign fifo_if.full = (count == FIFO_DEPTH)? 1 : 0;
assign fifo_if.empty = (count == 0)? 1 : 0;
//assign fifo_if.underflow = (fifo_if.empty && fifo_if.rd_en)? 1 : 0; this should be sequential
assign fifo_if.almostfull = (count == FIFO_DEPTH-1)? 1 : 0; //BUG: FIFO_DEPTH-1 not -2
assign fifo_if.almostempty = (count == 1)? 1 : 0;

////////// *Assertions* //////////////////////////////

always_comb begin
if (!fifo_if.rst_n) begin
a_reset: assert final (count == 0 && rd_ptr==0 && wr_ptr==0);
cover final (count == 0 && rd_ptr==0 && wr_ptr==0);
end
end

always_comb begin
if (fifo_if.rst_n && count==FIFO_DEPTH-1) begin
almostfull: assert final (fifo_if.almostfull);
cover final (fifo_if.almostfull);
end
end

always_comb begin
if (fifo_if.rst_n && count==1'b1) begin
almostempty: assert final (fifo_if.almostempty);
cover final (fifo_if.almostempty);
end
end

always_comb begin
if (fifo_if.rst_n && count==FIFO_DEPTH) begin
full: assert final (fifo_if.full);
cover final (fifo_if.full);
end
end

always_comb begin
if (fifo_if.rst_n && count==0) begin
empty: assert final (fifo_if.empty);
cover final (fifo_if.empty);
end
end

property write_ACK;
    @(posedge fifo_if.clk) disable iff (!fifo_if.rst_n)
    ((!fifo_if.full && fifo_if.wr_en) |=> (fifo_if.wr_ack));
endproperty

property write_OVERFLOW;
    @(posedge fifo_if.clk) disable iff (!fifo_if.rst_n)
    ((fifo_if.full && fifo_if.wr_en) |=> (fifo_if.overflow));
endproperty

property read_UNDERFLOW;
    @(posedge fifo_if.clk) disable iff (!fifo_if.rst_n)
    ((fifo_if.empty && fifo_if.rd_en) |=> (fifo_if.underflow));
endproperty


first: assert property(write_ACK);
first1: cover property (write_ACK);

second: assert property(write_OVERFLOW);
second1: cover property (write_OVERFLOW);

third: assert property(read_UNDERFLOW);
third1: cover property (read_UNDERFLOW);

endmodule