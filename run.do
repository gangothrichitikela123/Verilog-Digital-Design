vlog mem_tb.v
vsim tb +test_name=1WR
add wave -r sim:/tb/dut/*
run -all
