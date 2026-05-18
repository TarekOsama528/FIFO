interface FIFO_if(clk);

// 2. Add the clock as an input port
input clk;
// 3. Add the internal signals of the interface
logic [15:0] data_in;
logic rst_n, wr_en, rd_en;
logic [15:0] data_out;
logic wr_ack, overflow;
logic full, empty, almostfull, almostempty, underflow;

// 4. Add the modports
modport DUT (input clk,data_in,rst_n,wr_en,rd_en, output data_out,wr_ack,
full,almostfull,empty,almostempty,overflow,underflow);
modport TEST (input clk, data_out,full,almostfull,empty,almostempty,overflow,underflow,wr_ack, 
output rst_n, data_in,wr_en,rd_en);
modport MONITOR (input clk,data_in,rst_n,wr_en,rd_en, data_out,wr_ack,
full,almostfull,empty,almostempty,overflow,underflow);

endinterface 