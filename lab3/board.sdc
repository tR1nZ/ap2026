create_clock -name CLOCK_50 -period 20.000 [get_ports CLOCK_50]
# The pushbutton and slide switches originate outside the synchronous domain.
set_false_path -from [get_ports KEY0]
set_false_path -from [get_ports {SW[*]}]
# LEDs are visual indicators without an external capture clock.
set_false_path -to [get_ports {LEDR[*]}]
derive_clock_uncertainty
