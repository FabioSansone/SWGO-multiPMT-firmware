# Paths that do not have to settle in one clock cycle. The limits are kept, not removed.

# Input of the TDC delay lines (carry chains sampled by the 7 phases): the hits are
# asynchronous, the edge can fall anywhere between two samples. Only the first register of
# each tap: the transfers between the phases stay fully checked.
set_max_delay -datapath_only -from [get_clocks -of_objects [get_nets CLK_MAIN200]] -to [get_pins -hierarchical -filter {NAME =~ *Inst_flip_flop_time/*o_digital_reg/D}] 5.000

# Reset of a channel that is switched on or off: with no hit in progress the channel stays in
# its initial state, the registers do not have to leave the reset in the same cycle.
set_max_delay -datapath_only -from [get_cells -hierarchical -filter {NAME =~ inst_MULTYCHANNEL/*CH_Disable_reg*}] 10.000

# slv_reg15 holds the settings of the board: written by software and then still. Its way to the
# TDC inputs has no relation with the clock, so one period is not needed.
set_max_delay -datapath_only -from [get_cells -hierarchical -filter {NAME =~ *slv_reg15_reg*}] -to [get_pins -hierarchical -filter {NAME =~ *Inst_flip_flop_time/*o_digital_reg/D}] 10.000
