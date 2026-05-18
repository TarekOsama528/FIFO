import FIFO_transaction_pkg::*;
import FIFO_coverage_pkg::*;
import FIFO_scoreboard_pkg::*;
import shared_pkg::*;

module FIFO_monitor (FIFO_if.MONITOR fifo_if);
FIFO_transaction trans;
FIFO_scoreboard score;
FIFO_coverage coverage;

initial begin
    trans = new();
    score = new();
    coverage = new();
    forever begin
        @(negedge fifo_if.clk);
        trans.rst_n = fifo_if.rst_n;
        trans.data_in = fifo_if.data_in;
        trans.wr_en = fifo_if.wr_en;
        trans.rd_en = fifo_if.rd_en;

        trans.data_out =fifo_if.data_out;
        trans.full = fifo_if.full;
        trans.almostfull = fifo_if.almostfull;
        trans.empty = fifo_if.empty;
        trans.almostempty = fifo_if.almostempty;
        trans.overflow = fifo_if.overflow;
        trans.underflow = fifo_if.underflow;
        trans.wr_ack = fifo_if.wr_ack;

        fork
            begin
                coverage.sample_data(trans);
            end

            begin
                //score.reference(trans);
                //@(negedge fifo_if.clk);
                score.check_data(trans);
            end
        join

        if (test_finished) begin
            $display("end of simulation. error_count=%d, correct_count=%d",error_count,correct_count);
            $stop;
        end
    end
end
endmodule