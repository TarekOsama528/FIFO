import FIFO_transaction_pkg::*;
import shared_pkg::*;
module FIFO_tb (FIFO_if.TEST fifo_if);

FIFO_transaction trans;

initial begin
    trans = new();
    fifo_if.rst_n=0;
    #5;
    fifo_if.rst_n=1;
    #5;

    repeat (1000) begin
        assert(trans.randomize());
        fifo_if.data_in = trans.data_in;
        fifo_if.rst_n = trans.rst_n;
        fifo_if.wr_en = trans.wr_en;
        fifo_if.rd_en = trans.rd_en;
        @(negedge fifo_if.clk);
    end
    #5;
    test_finished=1;
end

endmodule