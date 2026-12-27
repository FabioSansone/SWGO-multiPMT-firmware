# White Rabbit clocks and clock domain crossings
#
# The board clocks (CLK_OUT, 200 MHz) come from clk_wiz_1 and are independent of these.

# Reference clocks from the pins. clk_sys (62.5 MHz) and clk_dmtd (62.5 MHz) are derived
# by Vivado through the PLLs of the WR platform.
create_clock -name wr_gtx_ref -period 8.000 [get_ports GTX125_REF_P]
create_clock -name wr_pll_ref -period 8.000 [get_ports PLL125_REF_P]
create_clock -name wr_vcxo20 -period 50.000 [get_ports CLK20_VCXO]

# GTP parallel clocks: 1.25 Gb/s / 20 bit = 62.5 MHz. RX is recovered from the fibre.
create_clock -name wr_gtp_tx -period 16.000 [get_pins wrc_board_swgo_i/cmp_xwrc_board_swgo/cmp_xwrc_platform/gen_phy_artix7.cmp_gtx/U_GTP_INST/GT_INST/gtpe2_i/TXOUTCLK]
create_clock -name wr_gtp_rx -period 16.000 [get_pins wrc_board_swgo_i/cmp_xwrc_board_swgo/cmp_xwrc_platform/gen_phy_artix7.cmp_gtx/U_GTP_INST/GT_INST/gtpe2_i/RXOUTCLK]

# Crossings between unrelated clocks: the data path must stay within one period of the
# destination clock, skew and hold are not checked. Do NOT replace these with
# set_clock_groups -asynchronous: it would also cancel the limits that the Xilinx FIFOs
# (axis_clock_converter_0/1) set on their own paths.
set_max_delay -datapath_only -from [get_clocks clk_sys] -to [get_clocks {*clk_dmtd wr_gtp_tx wr_gtp_rx}] 16.000
set_max_delay -datapath_only -from [get_clocks *clk_dmtd] -to [get_clocks {clk_sys wr_gtp_tx wr_gtp_rx}] 16.000
set_max_delay -datapath_only -from [get_clocks wr_gtp_tx] -to [get_clocks {clk_sys *clk_dmtd wr_gtp_rx}] 16.000
set_max_delay -datapath_only -from [get_clocks wr_gtp_rx] -to [get_clocks {clk_sys *clk_dmtd wr_gtp_tx}] 16.000
set_max_delay -datapath_only -from [get_clocks wr_gtx_ref] -to [get_clocks {wr_gtp_tx wr_gtp_rx}] 16.000
set_max_delay -datapath_only -from [get_clocks {wr_gtp_tx wr_gtp_rx}] -to [get_clocks wr_gtx_ref] 8.000
set_max_delay -datapath_only -from [get_clocks wr_pll_ref] -to [get_clocks clk_sys] 16.000
set_max_delay -datapath_only -from [get_clocks clk_sys] -to [get_clocks wr_pll_ref] 8.000

# White Rabbit <-> board clock (AXI, streamers, UART, WR_time_snapshot)
set_max_delay -datapath_only -from [get_clocks -of_objects [get_nets CLK_MAIN200]] -to [get_clocks clk_sys] 16.000
set_max_delay -datapath_only -from [get_clocks {clk_sys wr_gtp_tx}] -to [get_clocks -of_objects [get_nets CLK_MAIN200]] 5.000

# The DMTD samples the TX and RX clocks as data: asynchronous by design
set_false_path -to [get_pins -hierarchical -filter {NAME =~ *U_Sampler/*clk_i_d0_reg/D}]
