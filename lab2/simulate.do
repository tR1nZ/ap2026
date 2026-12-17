onerror {quit -code 1}
if {![file isdirectory work]} {vlib work}
vlog -sv apb_slave.sv apb_master.sv tb_apb.sv
vsim -onfinish stop -gPATTERN_MODE=1 work.tb_apb
run 1200 ns
quit -sim
vsim -onfinish stop -gPATTERN_MODE=0 work.tb_apb
run 1200 ns
quit -code 0
