vlog asyn_fifo_tb.v
vsim tb +test_name=CONCURRENT
add wave -r sim:/tb/dut/*
run -all
