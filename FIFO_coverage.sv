package FIFO_coverage_pkg;
import FIFO_transaction_pkg::*;

class FIFO_coverage;

FIFO_transaction F_cvg_txn;

covergroup cg;

cp1: coverpoint F_cvg_txn.wr_en {
    bins zero = {0};
    bins one = {1};
    //option.weight=0;
}

cp2: coverpoint F_cvg_txn.rd_en {
    bins zero = {0};
    bins one = {1};
    //option.weight=0;
}

cross1: cross cp1,cp2,F_cvg_txn.full;
cross2: cross cp1,cp2,F_cvg_txn.underflow;
cross3: cross cp1,cp2,F_cvg_txn.overflow;
cross4: cross cp1,cp2,F_cvg_txn.almostfull;
cross5: cross cp1,cp2,F_cvg_txn.empty;
cross6: cross cp1,cp2,F_cvg_txn.almostempty;
cross7: cross cp1,cp2,F_cvg_txn.wr_ack;

endgroup

function new;
cg = new();
endfunction

function void sample_data (FIFO_transaction trans);
F_cvg_txn = trans;
cg.sample();

endfunction
endclass
endpackage