###############################################################################
# Created by write_sdc
###############################################################################
current_design async_comm_top
###############################################################################
# Timing Constraints
###############################################################################
create_clock -name CLK_A -period 10.0000 [get_ports {CLK_A}]
set_clock_uncertainty 0.2000 CLK_A
set_propagated_clock [get_clocks {CLK_A}]
create_clock -name CLK_B -period 14.0000 [get_ports {CLK_B}]
set_clock_uncertainty 0.2000 CLK_B
set_propagated_clock [get_clocks {CLK_B}]
set_clock_groups -name group1 -asynchronous \
 -group [get_clocks {CLK_A}]\
 -group [get_clocks {CLK_B}]
set_input_delay 2.0000 -clock [get_clocks {CLK_A}] -add_delay [get_ports {DATA_IN[0]}]
set_input_delay 2.0000 -clock [get_clocks {CLK_A}] -add_delay [get_ports {DATA_IN[10]}]
set_input_delay 2.0000 -clock [get_clocks {CLK_A}] -add_delay [get_ports {DATA_IN[11]}]
set_input_delay 2.0000 -clock [get_clocks {CLK_A}] -add_delay [get_ports {DATA_IN[12]}]
set_input_delay 2.0000 -clock [get_clocks {CLK_A}] -add_delay [get_ports {DATA_IN[13]}]
set_input_delay 2.0000 -clock [get_clocks {CLK_A}] -add_delay [get_ports {DATA_IN[14]}]
set_input_delay 2.0000 -clock [get_clocks {CLK_A}] -add_delay [get_ports {DATA_IN[15]}]
set_input_delay 2.0000 -clock [get_clocks {CLK_A}] -add_delay [get_ports {DATA_IN[1]}]
set_input_delay 2.0000 -clock [get_clocks {CLK_A}] -add_delay [get_ports {DATA_IN[2]}]
set_input_delay 2.0000 -clock [get_clocks {CLK_A}] -add_delay [get_ports {DATA_IN[3]}]
set_input_delay 2.0000 -clock [get_clocks {CLK_A}] -add_delay [get_ports {DATA_IN[4]}]
set_input_delay 2.0000 -clock [get_clocks {CLK_A}] -add_delay [get_ports {DATA_IN[5]}]
set_input_delay 2.0000 -clock [get_clocks {CLK_A}] -add_delay [get_ports {DATA_IN[6]}]
set_input_delay 2.0000 -clock [get_clocks {CLK_A}] -add_delay [get_ports {DATA_IN[7]}]
set_input_delay 2.0000 -clock [get_clocks {CLK_A}] -add_delay [get_ports {DATA_IN[8]}]
set_input_delay 2.0000 -clock [get_clocks {CLK_A}] -add_delay [get_ports {DATA_IN[9]}]
set_input_delay 2.0000 -clock [get_clocks {CLK_A}] -add_delay [get_ports {IN_VALID}]
set_input_delay 2.0000 -clock [get_clocks {CLK_B}] -add_delay [get_ports {OUT_READY}]
set_output_delay 2.0000 -clock [get_clocks {CLK_B}] -add_delay [get_ports {DATA_OUT[0]}]
set_output_delay 2.0000 -clock [get_clocks {CLK_B}] -add_delay [get_ports {DATA_OUT[10]}]
set_output_delay 2.0000 -clock [get_clocks {CLK_B}] -add_delay [get_ports {DATA_OUT[11]}]
set_output_delay 2.0000 -clock [get_clocks {CLK_B}] -add_delay [get_ports {DATA_OUT[12]}]
set_output_delay 2.0000 -clock [get_clocks {CLK_B}] -add_delay [get_ports {DATA_OUT[13]}]
set_output_delay 2.0000 -clock [get_clocks {CLK_B}] -add_delay [get_ports {DATA_OUT[14]}]
set_output_delay 2.0000 -clock [get_clocks {CLK_B}] -add_delay [get_ports {DATA_OUT[15]}]
set_output_delay 2.0000 -clock [get_clocks {CLK_B}] -add_delay [get_ports {DATA_OUT[1]}]
set_output_delay 2.0000 -clock [get_clocks {CLK_B}] -add_delay [get_ports {DATA_OUT[2]}]
set_output_delay 2.0000 -clock [get_clocks {CLK_B}] -add_delay [get_ports {DATA_OUT[3]}]
set_output_delay 2.0000 -clock [get_clocks {CLK_B}] -add_delay [get_ports {DATA_OUT[4]}]
set_output_delay 2.0000 -clock [get_clocks {CLK_B}] -add_delay [get_ports {DATA_OUT[5]}]
set_output_delay 2.0000 -clock [get_clocks {CLK_B}] -add_delay [get_ports {DATA_OUT[6]}]
set_output_delay 2.0000 -clock [get_clocks {CLK_B}] -add_delay [get_ports {DATA_OUT[7]}]
set_output_delay 2.0000 -clock [get_clocks {CLK_B}] -add_delay [get_ports {DATA_OUT[8]}]
set_output_delay 2.0000 -clock [get_clocks {CLK_B}] -add_delay [get_ports {DATA_OUT[9]}]
set_output_delay 2.0000 -clock [get_clocks {CLK_A}] -add_delay [get_ports {IN_READY}]
set_output_delay 2.0000 -clock [get_clocks {CLK_B}] -add_delay [get_ports {OUT_DONE}]
set_output_delay 2.0000 -clock [get_clocks {CLK_B}] -add_delay [get_ports {OUT_VALID}]
set_output_delay 2.0000 -clock [get_clocks {CLK_B}] -add_delay [get_ports {RX_DONE}]
set_false_path\
    -from [get_ports {RESET}]
set_false_path\
    -to [list [get_pins {u_rst_sync_a.rst_meta$_DFF_PP1_/D}]\
           [get_pins {u_rst_sync_a.sync_rst$_DFF_PP1_/D}]\
           [get_pins {u_rst_sync_b.rst_meta$_DFF_PP1_/D}]\
           [get_pins {u_rst_sync_b.sync_rst$_DFF_PP1_/D}]\
           [get_pins {u_sync_ack.d_out$_DFF_PP0_/D}]\
           [get_pins {u_sync_ack.meta$_DFF_PP0_/D}]\
           [get_pins {u_sync_req.d_out$_DFF_PP0_/D}]\
           [get_pins {u_sync_req.meta$_DFF_PP0_/D}]]
###############################################################################
# Environment
###############################################################################
###############################################################################
# Design Rules
###############################################################################
