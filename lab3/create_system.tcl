package require -exact qsys 13.0
create_system nios_system
set_project_property DEVICE_FAMILY "Cyclone II"
set_project_property DEVICE EP2C20F484C7

add_instance sys_clock clock_source
set_instance_parameter_value sys_clock clockFrequency 50000000
set_instance_parameter_value sys_clock clockFrequencyKnown true
add_instance cpu altera_nios2_qsys
set_instance_parameter_value cpu impl Tiny
set_instance_parameter_value cpu resetSlave ram.s1
set_instance_parameter_value cpu exceptionSlave ram.s1
set_instance_parameter_value cpu resetOffset 0
set_instance_parameter_value cpu exceptionOffset 32
add_instance ram altera_avalon_onchip_memory2
set_instance_parameter_value ram memorySize 4096
set_instance_parameter_value ram dataWidth 32
set_instance_parameter_value ram writable true
set_instance_parameter_value ram initMemContent true
set_instance_parameter_value ram useNonDefaultInitFile true
set_instance_parameter_value ram initializationFileName firmware.hex
add_instance switches altera_avalon_pio
set_instance_parameter_value switches width 8
set_instance_parameter_value switches direction Input
add_instance leds altera_avalon_pio
set_instance_parameter_value leds width 8
set_instance_parameter_value leds direction Output
add_instance uart altera_avalon_jtag_uart
add_instance timer altera_avalon_timer
set_instance_parameter_value timer period 1
set_instance_parameter_value timer periodUnits MSEC

foreach {unit clk rst} {cpu clk reset_n ram clk1 reset1 switches clk reset leds clk reset uart clk reset timer clk reset} {
    add_connection sys_clock.clk $unit.$clk
    add_connection sys_clock.clk_reset $unit.$rst
}
proc connect_mm {master slave address} {
    add_connection $master $slave
    set_connection_parameter_value $master/$slave baseAddress $address
}
connect_mm cpu.instruction_master ram.s1 0x0000
connect_mm cpu.data_master ram.s1 0x0000
connect_mm cpu.data_master switches.s1 0x1000
connect_mm cpu.data_master leds.s1 0x1010
connect_mm cpu.data_master uart.avalon_jtag_slave 0x1020
connect_mm cpu.data_master timer.s1 0x1040
connect_mm cpu.data_master cpu.jtag_debug_module 0x2000
connect_mm cpu.instruction_master cpu.jtag_debug_module 0x2000
add_connection cpu.d_irq uart.irq
set_connection_parameter_value cpu.d_irq/uart.irq irqNumber 0
add_connection cpu.d_irq timer.irq
set_connection_parameter_value cpu.d_irq/timer.irq irqNumber 1

if {[file exists apb_peripheral.sv]} {
    add_instance bridge altera_avalon_mm_bridge
    set_instance_parameter_value bridge ADDRESS_WIDTH 4
    set_instance_parameter_value bridge MAX_PENDING_RESPONSES 1
    set_instance_parameter_value bridge PIPELINE_COMMAND 0
    set_instance_parameter_value bridge PIPELINE_RESPONSE 0
    add_connection sys_clock.clk bridge.clk
    add_connection sys_clock.clk_reset bridge.reset
    connect_mm cpu.data_master bridge.s0 0x1080
    add_interface avalon avalon start
    set_interface_property avalon EXPORT_OF bridge.m0
}

foreach {name type direction target} {
    clk clock sink sys_clock.clk_in
    reset reset sink sys_clock.clk_in_reset
    sw conduit end switches.external_connection
    led conduit end leds.external_connection
} {
    add_interface $name $type $direction
    set_interface_property $name EXPORT_OF $target
}
save_system nios_system.qsys
