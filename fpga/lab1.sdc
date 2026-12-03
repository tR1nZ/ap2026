create_clock -name virt_clk -period 20.000
set_input_delay -clock virt_clk 0.000 [get_ports {D[*]}]
set_output_delay -clock virt_clk 0.000 [get_ports {Y[*]}]
