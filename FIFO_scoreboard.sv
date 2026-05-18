package FIFO_scoreboard_pkg;
import FIFO_transaction_pkg::*;
import shared_pkg::*;

class FIFO_scoreboard;
logic [15:0] data_out_ref;
logic empty_ref,full_ref;
int count_ref;
reg [15:0] queue_ref [$];

task check_data (input FIFO_transaction trans);
reference(trans);
if (data_out_ref != trans.data_out) begin
    $display("ERROR! Data_out_ref=%d while data_out=%d at time=%t",
    data_out_ref,trans.data_out,$time());
    //$display("queue content is %p",queue_ref);
    error_count++;
end else begin
    //$display("CORRECT! Data_out_ref=%d and data_out=%d at time=%t",
    //data_out_ref,trans.data_out,$time());
    correct_count++;
end
endtask

 function void reference(input FIFO_transaction trans);
			// Reset logic
			if (!trans.rst_n) begin
				queue_ref <= {}; 
				count_ref <= 0;
			end
			else begin
				// Write operation if not full
				if (trans.wr_en && count_ref < FIFO_DEPTH) begin
					queue_ref.push_back(trans.data_in);  
					count_ref <= queue_ref.size();       
				end
				// Read operation if not empty
				if (trans.rd_en && count_ref != 0) begin
					data_out_ref <= queue_ref.pop_front();
					count_ref <= queue_ref.size();          
				end
			end
			// Update reference flags
			full_ref = (count_ref == FIFO_DEPTH);
			empty_ref = (count_ref == 0);
		endfunction
endclass
endpackage