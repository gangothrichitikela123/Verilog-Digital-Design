vlog spi_cntrl_tb.v
vsim tb
add wave -r sim:/tb/dut/*
add wave -r sim:/tb/dut/addr_regA
add wave -r sim:/tb/dut/data_regA
run -all
