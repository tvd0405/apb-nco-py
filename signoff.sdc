###############################################################################
# Created by write_sdc
###############################################################################
current_design apb_s
###############################################################################
# Timing Constraints
###############################################################################
create_clock -name pclk -period 10.0000 [get_ports {pclk}]
set_clock_transition 0.1500 [get_clocks {pclk}]
set_clock_uncertainty 0.1500 pclk
set_propagated_clock [get_clocks {pclk}]
set_input_delay 2.0000 -clock [get_clocks {pclk}] -add_delay [get_ports {paddr[*]}]
set_input_delay 2.0000 -clock [get_clocks {pclk}] -add_delay [get_ports {penable}]
set_input_delay 2.0000 -clock [get_clocks {pclk}] -add_delay [get_ports {prst}]
set_input_delay 2.0000 -clock [get_clocks {pclk}] -add_delay [get_ports {psel}]
set_input_delay 2.0000 -clock [get_clocks {pclk}] -add_delay [get_ports {pwdata[*]}]
set_input_delay 2.0000 -clock [get_clocks {pclk}] -add_delay [get_ports {pwrite}]
set_output_delay 2.0000 -clock [get_clocks {pclk}] -add_delay [get_ports {prdata[*]}]
set_output_delay 2.0000 -clock [get_clocks {pclk}] -add_delay [get_ports {pready}]
###############################################################################
# Environment
###############################################################################
set_load -pin_load 0.0334 [get_ports {pready}]
set_load -pin_load 0.0334 [get_ports {prdata[*]}]
set_driving_cell -lib_cell sky130_fd_sc_hd__inv_2 -pin {Y} -input_transition_rise 0.0000 -input_transition_fall 0.0000 [get_ports {pclk}]
set_driving_cell -lib_cell sky130_fd_sc_hd__inv_2 -pin {Y} -input_transition_rise 0.0000 -input_transition_fall 0.0000 [get_ports {penable}]
set_driving_cell -lib_cell sky130_fd_sc_hd__inv_2 -pin {Y} -input_transition_rise 0.0000 -input_transition_fall 0.0000 [get_ports {prst}]
set_driving_cell -lib_cell sky130_fd_sc_hd__inv_2 -pin {Y} -input_transition_rise 0.0000 -input_transition_fall 0.0000 [get_ports {psel}]
set_driving_cell -lib_cell sky130_fd_sc_hd__inv_2 -pin {Y} -input_transition_rise 0.0000 -input_transition_fall 0.0000 [get_ports {pwrite}]
set_driving_cell -lib_cell sky130_fd_sc_hd__inv_2 -pin {Y} -input_transition_rise 0.0000 -input_transition_fall 0.0000 [get_ports {paddr[*]}]
set_driving_cell -lib_cell sky130_fd_sc_hd__inv_2 -pin {Y} -input_transition_rise 0.0000 -input_transition_fall 0.0000 [get_ports {pwdata[*]}]
###############################################################################
# Design Rules
###############################################################################
set_max_transition 1.5 [current_design]
set_max_capacitance 0.200 [current_design]
set_max_fanout 10.0000 [current_design]
set_false_path -from [get_ports {prst}] -to [get_clocks {pclk}]