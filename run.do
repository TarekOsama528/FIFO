vlib work
vlog -sv shared_pkg.sv FIFO_transaction.sv FIFO_if.sv FIFO_coverage.sv \
FIFO_scoreboard.sv FIFO.sv FIFO_tb.sv FIFO_mon.sv FIFO_top.sv +cover
vsim -voptargs=+acc FIFO_top -cover
add wave *
coverage save FIFO_top.ucdb -onexit
run -all
vcover report FIFO_top.ucdb -details -annotate -all -output coverage_rpt.txt
coverage report -detail -cvg -directive -comments -output fcover_report.txt {}