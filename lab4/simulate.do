onerror {quit -code 1}
set QSYS_SIMDIR ./nios_system/simulation
set TOP_LEVEL_NAME work.tb_system
source $QSYS_SIMDIR/mentor/msim_setup.tcl
dev_com
file_copy
com
vlog -sv ../lab2/apb_slave.sv apb_peripheral.sv board.v tb_system.sv
elab_debug
run 400 us
if {[examine /tb_system/passed] ne "1"} {quit -code 2}
quit -code 0
