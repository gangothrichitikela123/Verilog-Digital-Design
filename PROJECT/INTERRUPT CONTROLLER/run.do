vlog intr_cntrl_tb.v
vsim tb +test_name=random_prio
add wave -r sim:/tb/dut/*
run -all
