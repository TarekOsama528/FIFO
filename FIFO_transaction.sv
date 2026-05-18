package FIFO_transaction_pkg;

class FIFO_transaction;

rand logic [15:0] data_in;
rand logic rst_n;
rand logic wr_en, rd_en;
logic [15:0] data_out;
logic wr_ack, overflow;
logic full, empty, almostfull, almostempty, underflow;
int WR_EN_ON_DIST, RD_EN_ON_DIST;

function new (int wr_en_on_dist = 70, int rd_en_on_dist=30);
WR_EN_ON_DIST=wr_en_on_dist;
RD_EN_ON_DIST=rd_en_on_dist;
endfunction

constraint c1 {rst_n dist {1:=90, 0:=10};}
constraint c2 {wr_en dist {1:=WR_EN_ON_DIST, 0:=100-WR_EN_ON_DIST};}
constraint c3 {rd_en dist {1:=RD_EN_ON_DIST, 0:=100-RD_EN_ON_DIST};}

endclass

endpackage