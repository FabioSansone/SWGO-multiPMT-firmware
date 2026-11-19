create_property async_reg net -type string

set_property ASYNC_REG true [get_cells sync/rst*];


set_property -dict {PACKAGE_PIN U2 IOSTANDARD LVCMOS25} [get_ports CLK_25MHZ]

#set_property PACKAGE_PIN W12 [get_ports I2C_SDA]
#set_property IOSTANDARD LVCMOS33 [get_ports I2C_SDA]
#set_property PULLUP true [get_ports I2C_SDA]

#set_property PACKAGE_PIN W13 [get_ports I2C_SCL]
#set_property IOSTANDARD LVCMOS33 [get_ports I2C_SCL]
#set_property PULLUP true [get_ports I2C_SCL]

set_property PACKAGE_PIN F1 [get_ports TX_OUT]
set_property IOSTANDARD LVCMOS33 [get_ports TX_OUT]
set_property PULLTYPE PULLUP [get_ports TX_OUT]

set_property PACKAGE_PIN AB11 [get_ports {RX_IN[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {RX_IN[0]}]
set_property PULLTYPE PULLUP [get_ports {RX_IN[0]}]

set_property PACKAGE_PIN F7 [get_ports {RX_IN[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {RX_IN[1]}]
set_property PULLTYPE PULLUP [get_ports {RX_IN[1]}]

set_property PACKAGE_PIN G4 [get_ports {RX_IN[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {RX_IN[2]}]
set_property PULLTYPE PULLUP [get_ports {RX_IN[2]}]

set_property PACKAGE_PIN A6 [get_ports {RX_IN[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {RX_IN[3]}]
set_property PULLTYPE PULLUP [get_ports {RX_IN[3]}]

set_property PACKAGE_PIN B4 [get_ports {RX_IN[4]}]
set_property IOSTANDARD LVCMOS33 [get_ports {RX_IN[4]}]
set_property PULLTYPE PULLUP [get_ports {RX_IN[4]}]

set_property PACKAGE_PIN Y12 [get_ports {RX_IN[5]}]
set_property IOSTANDARD LVCMOS33 [get_ports {RX_IN[5]}]
set_property PULLTYPE PULLUP [get_ports {RX_IN[5]}]

set_property PACKAGE_PIN B6 [get_ports {RX_IN[6]}]
set_property IOSTANDARD LVCMOS33 [get_ports {RX_IN[6]}]
set_property PULLTYPE PULLUP [get_ports {RX_IN[6]}]

set_property -dict {PACKAGE_PIN R3 IOSTANDARD LVDS_25 DIFF_TERM 1} [get_ports {OUT_TIME_P[0]}]

set_property -dict {PACKAGE_PIN R2 IOSTANDARD LVDS_25 DIFF_TERM 1} [get_ports {OUT_TIME_N[0]}]

set_property -dict {PACKAGE_PIN J2 IOSTANDARD LVDS_25 DIFF_TERM 1} [get_ports {OUT_TIME_P[1]}]

set_property -dict {PACKAGE_PIN J1 IOSTANDARD LVDS_25 DIFF_TERM 1} [get_ports {OUT_TIME_N[1]}]

set_property -dict {PACKAGE_PIN J5 IOSTANDARD LVDS_25 DIFF_TERM 1} [get_ports {OUT_TIME_P[2]}]

set_property -dict {PACKAGE_PIN K5 IOSTANDARD LVDS_25 DIFF_TERM 1} [get_ports {OUT_TIME_N[2]}]

set_property -dict {PACKAGE_PIN M8 IOSTANDARD LVDS_25 DIFF_TERM 1} [get_ports {OUT_TIME_P[3]}]

set_property -dict {PACKAGE_PIN M7 IOSTANDARD LVDS_25 DIFF_TERM 1} [get_ports {OUT_TIME_N[3]}]

set_property -dict {PACKAGE_PIN M2 IOSTANDARD LVDS_25 DIFF_TERM 1} [get_ports {OUT_TIME_P[4]}]

set_property -dict {PACKAGE_PIN M1 IOSTANDARD LVDS_25 DIFF_TERM 1} [get_ports {OUT_TIME_N[4]}]

set_property -dict {PACKAGE_PIN N4 IOSTANDARD LVDS_25 DIFF_TERM 1} [get_ports {OUT_TIME_P[5]}]

set_property -dict {PACKAGE_PIN N3 IOSTANDARD LVDS_25 DIFF_TERM 1} [get_ports {OUT_TIME_N[5]}]

set_property -dict {PACKAGE_PIN P6 IOSTANDARD LVDS_25 DIFF_TERM 1} [get_ports {OUT_TIME_P[6]}]

set_property -dict {PACKAGE_PIN P5 IOSTANDARD LVDS_25 DIFF_TERM 1} [get_ports {OUT_TIME_N[6]}]

set_property -dict {PACKAGE_PIN V16 IOSTANDARD LVCMOS33} [get_ports {ADC_SCL[0]}]

set_property -dict {PACKAGE_PIN E4 IOSTANDARD LVCMOS33} [get_ports {ADC_SCL[1]}]

set_property -dict {PACKAGE_PIN G6 IOSTANDARD LVCMOS33} [get_ports {ADC_SCL[2]}]

set_property -dict {PACKAGE_PIN A4 IOSTANDARD LVCMOS33} [get_ports {ADC_SCL[3]}]

set_property -dict {PACKAGE_PIN D3 IOSTANDARD LVCMOS33} [get_ports {ADC_SCL[4]}]

set_property -dict {PACKAGE_PIN Y17 IOSTANDARD LVCMOS33} [get_ports {ADC_SCL[5]}]

set_property -dict {PACKAGE_PIN AB12 IOSTANDARD LVCMOS33} [get_ports {ADC_SCL[6]}]

set_property -dict {PACKAGE_PIN Y13 IOSTANDARD LVCMOS33} [get_ports {ADC_CS[0]}]

set_property -dict {PACKAGE_PIN E8 IOSTANDARD LVCMOS33} [get_ports {ADC_CS[1]}]

set_property -dict {PACKAGE_PIN F6 IOSTANDARD LVCMOS33} [get_ports {ADC_CS[2]}]

set_property -dict {PACKAGE_PIN F5 IOSTANDARD LVCMOS33} [get_ports {ADC_CS[3]}]

set_property -dict {PACKAGE_PIN B3 IOSTANDARD LVCMOS33} [get_ports {ADC_CS[4]}]

set_property -dict {PACKAGE_PIN AA17 IOSTANDARD LVCMOS33} [get_ports {ADC_CS[5]}]

set_property -dict {PACKAGE_PIN U14 IOSTANDARD LVCMOS33} [get_ports {ADC_CS[6]}]

set_property -dict {PACKAGE_PIN AA11 IOSTANDARD LVCMOS33} [get_ports {ADC_SDATA[0]}]

set_property -dict {PACKAGE_PIN D8 IOSTANDARD LVCMOS33} [get_ports {ADC_SDATA[1]}]

set_property -dict {PACKAGE_PIN E5 IOSTANDARD LVCMOS33} [get_ports {ADC_SDATA[2]}]

set_property -dict {PACKAGE_PIN F4 IOSTANDARD LVCMOS33} [get_ports {ADC_SDATA[3]}]

set_property -dict {PACKAGE_PIN D5 IOSTANDARD LVCMOS33} [get_ports {ADC_SDATA[4]}]

set_property -dict {PACKAGE_PIN AA16 IOSTANDARD LVCMOS33} [get_ports {ADC_SDATA[5]}]

set_property -dict {PACKAGE_PIN V11 IOSTANDARD LVCMOS33} [get_ports {ADC_SDATA[6]}]

set_property -dict {PACKAGE_PIN T2 IOSTANDARD LVDS_25 DIFF_TERM 1} [get_ports REF_CLK_P]

set_property -dict {PACKAGE_PIN T1 IOSTANDARD LVDS_25 DIFF_TERM 1} [get_ports REF_CLK_N]

set_property -dict {PACKAGE_PIN L5 IOSTANDARD LVDS_25 DIFF_TERM 1} [get_ports EXT_TRG_P]

set_property -dict {PACKAGE_PIN L4 IOSTANDARD LVDS_25 DIFF_TERM 1} [get_ports EXT_TRG_N]

set_property -dict {PACKAGE_PIN B7 IOSTANDARD LVCMOS33} [get_ports {PWR_EN[0]}]

set_property -dict {PACKAGE_PIN G7 IOSTANDARD LVCMOS33} [get_ports {PWR_EN[1]}]

set_property -dict {PACKAGE_PIN G3 IOSTANDARD LVCMOS33} [get_ports {PWR_EN[2]}]

set_property -dict {PACKAGE_PIN F2 IOSTANDARD LVCMOS33} [get_ports {PWR_EN[3]}]

set_property -dict {PACKAGE_PIN A1 IOSTANDARD LVCMOS33} [get_ports {PWR_EN[4]}]

set_property -dict {PACKAGE_PIN W11 IOSTANDARD LVCMOS33} [get_ports {PWR_EN[5]}]

set_property -dict {PACKAGE_PIN E7 IOSTANDARD LVCMOS33} [get_ports {PWR_EN[6]}]

set_property -dict {PACKAGE_PIN C6 IOSTANDARD LVCMOS33} [get_ports {OVC_CH[0]}]

set_property -dict {PACKAGE_PIN H3 IOSTANDARD LVCMOS33} [get_ports {OVC_CH[1]}]

set_property -dict {PACKAGE_PIN G2 IOSTANDARD LVCMOS33} [get_ports {OVC_CH[2]}]

set_property -dict {PACKAGE_PIN H1 IOSTANDARD LVCMOS33} [get_ports {OVC_CH[3]}]

set_property -dict {PACKAGE_PIN C4 IOSTANDARD LVCMOS33} [get_ports {OVC_CH[4]}]

set_property -dict {PACKAGE_PIN W16 IOSTANDARD LVCMOS33} [get_ports {OVC_CH[5]}]

set_property -dict {PACKAGE_PIN C5 IOSTANDARD LVCMOS33} [get_ports {OVC_CH[6]}]

set_property -dict {PACKAGE_PIN B8 IOSTANDARD LVCMOS33} [get_ports EXT_TRG]
set_property CLOCK_DEDICATED_ROUTE FALSE [get_nets EXT_TRG]
set_property async_reg TRUE [get_nets EXT_TRG]

#set_property -dict {PACKAGE_PIN B8 IOSTANDARD LVCMOS33} [get_ports WR_CLK]
#set_property CLOCK_DEDICATED_ROUTE FALSE [get_nets WR_CLK]
#set_property async_reg TRUE [get_nets WR_CLK]

set_property async_reg TRUE [get_nets trigger_signal]
set_property async_reg TRUE [get_nets trg_in_ext]
set_property async_reg TRUE [get_nets EXT_TRG_P]
set_property async_reg TRUE [get_nets EXT_TRG_N]


set_property -dict {PACKAGE_PIN C8 IOSTANDARD LVCMOS33} [get_ports OUT_TRG]

set_property -dict {PACKAGE_PIN D7 IOSTANDARD LVCMOS33} [get_ports SPI_CS]
set_property -dict {PACKAGE_PIN A7 IOSTANDARD LVCMOS33} [get_ports SPI_MOSI]
set_property -dict {PACKAGE_PIN G1 IOSTANDARD LVCMOS33} [get_ports SPI_SCLK]
set_property -dict {PACKAGE_PIN E2 IOSTANDARD LVCMOS33} [get_ports SPI_MISO]

set_property -dict {PACKAGE_PIN B2 IOSTANDARD LVCMOS33} [get_ports EEPROM_SDATA]
set_property -dict {PACKAGE_PIN C1 IOSTANDARD LVCMOS33} [get_ports EEPROM_SCL]



set_property -dict {PACKAGE_PIN K2 IOSTANDARD LVCMOS25} [get_ports FCLK125]
set_property CLOCK_DEDICATED_ROUTE FALSE [get_nets FCLK125]

# ---------------------------------------------------------------------------
# AXI Ethernet 1000BASE-X over fiber (SFP DAQ)
#   GTP channel 2 (GTPE2_CHANNEL_X0Y2), PLL0 of the shared GTPE2_COMMON
#   reference clock MGTREFCLK1_112 (U5/V5), 125 MHz
#   (WR uses channel 0 + MGTREFCLK0 U9/V9 + PLL1)
# GT pins: no IOSTANDARD. Note: calibration had sfp_0_rxn on AB19 (typo),
# the correct pin for MGTPRXN2_112 is AB9.
# ---------------------------------------------------------------------------
set_property -dict {PACKAGE_PIN AB22 IOSTANDARD LVCMOS33} [get_ports {fiber_detect[0]}]
set_property -dict {PACKAGE_PIN V18 IOSTANDARD LVCMOS33} [get_ports {fiber_detect[1]}]

set_property PACKAGE_PIN AA9 [get_ports sfp_0_rxp]
set_property PACKAGE_PIN AB9 [get_ports sfp_0_rxn]
set_property PACKAGE_PIN AA5 [get_ports sfp_0_txp]
set_property PACKAGE_PIN AB5 [get_ports sfp_0_txn]

set_property PACKAGE_PIN U5 [get_ports CLK_MGT_clk_p]
set_property PACKAGE_PIN V5 [get_ports CLK_MGT_clk_n]
create_clock -period 8.000 -name eth_gtrefclk [get_ports CLK_MGT_clk_p]

set_property -dict {PACKAGE_PIN Y18 IOSTANDARD LVCMOS33} [get_ports CLK20_VCXO]

set_property -dict {PACKAGE_PIN Y14 IOSTANDARD LVDS_25 DIFF_TERM 0} [get_ports PLL125_REF_P]
set_property -dict {PACKAGE_PIN Y15 IOSTANDARD LVDS_25 DIFF_TERM 0} [get_ports PLL125_REF_N]

set_property PACKAGE_PIN U9 [get_ports GTX125_REF_P]
set_property PACKAGE_PIN V9 [get_ports GTX125_REF_N]

set_property -dict {PACKAGE_PIN U13 IOSTANDARD LVCMOS33} [get_ports PLLDAC_SCLK]
set_property -dict {PACKAGE_PIN E3 IOSTANDARD LVCMOS33} [get_ports PLLDAC_DIN]
set_property -dict {PACKAGE_PIN R17 IOSTANDARD LVCMOS33} [get_ports PLL25DAC_CS]
set_property -dict {PACKAGE_PIN T17 IOSTANDARD LVCMOS33} [get_ports PLL20DAC_CS]
set_property -dict {PACKAGE_PIN D1 IOSTANDARD LVCMOS33} [get_ports UART_DBG_TX]
set_property -dict {PACKAGE_PIN B1 IOSTANDARD LVCMOS33} [get_ports UART_DBG_RX]

set_property PACKAGE_PIN AB7 [get_ports SFP_RX_N]
set_property PACKAGE_PIN AA7 [get_ports SFP_RX_P]
set_property PACKAGE_PIN AB3 [get_ports SFP_TX_N]
set_property PACKAGE_PIN AA3 [get_ports SFP_TX_P]

set_property -dict {PACKAGE_PIN Y19 IOSTANDARD LVCMOS33} [get_ports SFP_DAQ_TX_DISABLE]

set_property -dict {PACKAGE_PIN AB14 IOSTANDARD LVCMOS33} [get_ports SFP_RATE_SELECT]
set_property -dict {PACKAGE_PIN U12 IOSTANDARD LVCMOS33} [get_ports SFP_TX_FAULT]
set_property -dict {PACKAGE_PIN U11 IOSTANDARD LVCMOS33} [get_ports SFP_TX_DISABLE]
set_property -dict {PACKAGE_PIN V14 IOSTANDARD LVCMOS33} [get_ports SFP_LOS]
set_property -dict {PACKAGE_PIN AB13 IOSTANDARD LVCMOS33} [get_ports SFP_DET]
set_property -dict {PACKAGE_PIN W12 IOSTANDARD LVCMOS33} [get_ports SFP_WR_SCL]
set_property -dict {PACKAGE_PIN W13 IOSTANDARD LVCMOS33} [get_ports SFP_WR_SDA]

#set_property -dict {PACKAGE_PIN C8 IOSTANDARD LVCMOS33} [get_ports PPS_OUT_WR]
#set_property -dict {PACKAGE_PIN H4 IOSTANDARD LVCMOS33} [get_ports 10M_WR]





create_debug_core u_ila_0 ila
set_property ALL_PROBE_SAME_MU true [get_debug_cores u_ila_0]
set_property ALL_PROBE_SAME_MU_CNT 2 [get_debug_cores u_ila_0]
set_property C_ADV_TRIGGER false [get_debug_cores u_ila_0]
set_property C_DATA_DEPTH 1024 [get_debug_cores u_ila_0]
set_property C_EN_STRG_QUAL true [get_debug_cores u_ila_0]
set_property C_INPUT_PIPE_STAGES 0 [get_debug_cores u_ila_0]
set_property C_TRIGIN_EN false [get_debug_cores u_ila_0]
set_property C_TRIGOUT_EN false [get_debug_cores u_ila_0]
set_property port_width 1 [get_debug_ports u_ila_0/clk]
connect_debug_port u_ila_0/clk [get_nets [list {inst_MULTYCHANNEL/pp1[0].Inst_single_channel/Inst_CS_latch/Inst_OSCILLATORE/FREQ}]]
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe0]
set_property port_width 1 [get_debug_ports u_ila_0/probe0]
connect_debug_port u_ila_0/probe0 [get_nets [list {inst_MULTYCHANNEL/pp1[0].Inst_single_channel/time_t}]]
create_debug_core u_ila_1 ila
set_property ALL_PROBE_SAME_MU true [get_debug_cores u_ila_1]
set_property ALL_PROBE_SAME_MU_CNT 2 [get_debug_cores u_ila_1]
set_property C_ADV_TRIGGER false [get_debug_cores u_ila_1]
set_property C_DATA_DEPTH 1024 [get_debug_cores u_ila_1]
set_property C_EN_STRG_QUAL true [get_debug_cores u_ila_1]
set_property C_INPUT_PIPE_STAGES 0 [get_debug_cores u_ila_1]
set_property C_TRIGIN_EN false [get_debug_cores u_ila_1]
set_property C_TRIGOUT_EN false [get_debug_cores u_ila_1]
set_property port_width 1 [get_debug_ports u_ila_1/clk]
connect_debug_port u_ila_1/clk [get_nets [list multiphase_clock/inst/clk_out1]]
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_1/probe0]
set_property port_width 5 [get_debug_ports u_ila_1/probe0]
connect_debug_port u_ila_1/probe0 [get_nets [list {inst_MULTYCHANNEL/pp1[0].Inst_single_channel/Inst_blocco_time/Inst_flip_flop_time/q_compatto_scendi[0]} {inst_MULTYCHANNEL/pp1[0].Inst_single_channel/Inst_blocco_time/Inst_flip_flop_time/q_compatto_scendi[1]} {inst_MULTYCHANNEL/pp1[0].Inst_single_channel/Inst_blocco_time/Inst_flip_flop_time/q_compatto_scendi[2]} {inst_MULTYCHANNEL/pp1[0].Inst_single_channel/Inst_blocco_time/Inst_flip_flop_time/q_compatto_scendi[3]} {inst_MULTYCHANNEL/pp1[0].Inst_single_channel/Inst_blocco_time/Inst_flip_flop_time/q_compatto_scendi[4]}]]
create_debug_port u_ila_1 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_1/probe1]
set_property port_width 5 [get_debug_ports u_ila_1/probe1]
connect_debug_port u_ila_1/probe1 [get_nets [list {inst_MULTYCHANNEL/pp1[0].Inst_single_channel/Inst_blocco_time/Inst_flip_flop_time/q_compatto_sali[0]} {inst_MULTYCHANNEL/pp1[0].Inst_single_channel/Inst_blocco_time/Inst_flip_flop_time/q_compatto_sali[1]} {inst_MULTYCHANNEL/pp1[0].Inst_single_channel/Inst_blocco_time/Inst_flip_flop_time/q_compatto_sali[2]} {inst_MULTYCHANNEL/pp1[0].Inst_single_channel/Inst_blocco_time/Inst_flip_flop_time/q_compatto_sali[3]} {inst_MULTYCHANNEL/pp1[0].Inst_single_channel/Inst_blocco_time/Inst_flip_flop_time/q_compatto_sali[4]}]]
create_debug_port u_ila_1 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_1/probe2]
set_property port_width 6 [get_debug_ports u_ila_1/probe2]
connect_debug_port u_ila_1/probe2 [get_nets [list {inst_MULTYCHANNEL/pp1[0].Inst_single_channel/Inst_blocco_time/conta_alto[0]} {inst_MULTYCHANNEL/pp1[0].Inst_single_channel/Inst_blocco_time/conta_alto[1]} {inst_MULTYCHANNEL/pp1[0].Inst_single_channel/Inst_blocco_time/conta_alto[2]} {inst_MULTYCHANNEL/pp1[0].Inst_single_channel/Inst_blocco_time/conta_alto[3]} {inst_MULTYCHANNEL/pp1[0].Inst_single_channel/Inst_blocco_time/conta_alto[4]} {inst_MULTYCHANNEL/pp1[0].Inst_single_channel/Inst_blocco_time/conta_alto[5]}]]
create_debug_port u_ila_1 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_1/probe3]
set_property port_width 1 [get_debug_ports u_ila_1/probe3]
connect_debug_port u_ila_1/probe3 [get_nets [list {inst_MULTYCHANNEL/pp1[0].Inst_single_channel/Time_o_Pulser}]]
create_debug_port u_ila_1 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_1/probe4]
set_property port_width 1 [get_debug_ports u_ila_1/probe4]
connect_debug_port u_ila_1/probe4 [get_nets [list {inst_MULTYCHANNEL/pp1[0].Inst_single_channel/Inst_blocco_time/valid_time}]]
create_debug_port u_ila_1 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_1/probe5]
set_property port_width 1 [get_debug_ports u_ila_1/probe5]
connect_debug_port u_ila_1/probe5 [get_nets [list {inst_MULTYCHANNEL/pp1[0].Inst_single_channel/Inst_blocco_time/valid_alto}]]
set_property C_CLK_INPUT_FREQ_HZ 300000000 [get_debug_cores dbg_hub]
set_property C_ENABLE_CLK_DIVIDER false [get_debug_cores dbg_hub]
set_property C_USER_SCAN_CHAIN 1 [get_debug_cores dbg_hub]
connect_debug_port dbg_hub/clk [get_nets CLK_MAIN200]
