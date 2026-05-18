module FIFO_top();
// 1. Generate the clock
bit clk;
initial clk = 0;
always #1 clk = ~clk;
// 2. instantiate the interface, and pass the clock
FIFO_if fifo_if (clk);
// 3. instantiate the tb, DUT, monitor, and pass the interface
FIFO DUT (fifo_if);
FIFO_tb tb (fifo_if);
FIFO_monitor mon(fifo_if); 
endmodule
