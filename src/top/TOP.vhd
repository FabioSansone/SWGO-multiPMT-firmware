----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 03/04/2024 01:03:58 PM
-- Design Name: 
-- Module Name: TOP - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
--  
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.instruction_buffer_type.all;
library work;
use work.wishbone_pkg.all;
use work.gencores_pkg.all;
use work.etherbone_pkg.all;
use work.streamers_pkg.all;
use work.wr_xilinx_pkg.all;
use work.wrcore_pkg.all;
use work.wr_fabric_pkg.all;
use work.endpoint_pkg.all;
use work.wr_board_pkg.all;
use work.streamers_pkg.all;
use work.axi4_pkg.all; 
use work.gtp_shared_pkg.all;
Library UNISIM;
use UNISIM.vcomponents.all;


-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity TOP is
  Port (
  
   -----------------------------------------------------------------------
    --PS PORTS TOP MODULE
    -----------------------------------------------------------------------
    DDR_addr : inout STD_LOGIC_VECTOR ( 14 downto 0 );
    DDR_ba : inout STD_LOGIC_VECTOR ( 2 downto 0 );
    DDR_cas_n : inout STD_LOGIC;
    DDR_ck_n : inout STD_LOGIC;
    DDR_ck_p : inout STD_LOGIC;
    DDR_cke : inout STD_LOGIC;
    DDR_cs_n : inout STD_LOGIC;
    DDR_dm : inout STD_LOGIC_VECTOR ( 3 downto 0 );
    DDR_dq : inout STD_LOGIC_VECTOR ( 31 downto 0 );
    DDR_dqs_n : inout STD_LOGIC_VECTOR ( 3 downto 0 );
    DDR_dqs_p : inout STD_LOGIC_VECTOR ( 3 downto 0 );
    DDR_odt : inout STD_LOGIC;
    DDR_ras_n : inout STD_LOGIC;
    DDR_reset_n : inout STD_LOGIC;
    DDR_we_n : inout STD_LOGIC;
    FIXED_IO_ddr_vrn : inout STD_LOGIC;
    FIXED_IO_ddr_vrp : inout STD_LOGIC;
    FIXED_IO_mio : inout STD_LOGIC_VECTOR ( 53 downto 0 );
    FIXED_IO_ps_clk : inout STD_LOGIC;
    FIXED_IO_ps_porb : inout STD_LOGIC;
    FIXED_IO_ps_srstb : inout STD_LOGIC;
    
    
     
    -----------------------------------------------------------------------
    -----------------------------------------------------------------------
    --PL PORTS TOP MODULE FOR LOGIC
    -----------------------------------------------------------------------
    -----------------------------------------------------------------------
    
    --SFP TO FPGA-- (AXI Ethernet 1000BASE-X, GTP channel 2, MGTREFCLK1)
    fiber_detect : in STD_LOGIC_VECTOR ( 1 downto 0 );
    sfp_0_rxn : in STD_LOGIC;
    sfp_0_rxp : in STD_LOGIC;
    sfp_0_txn : out STD_LOGIC;
    sfp_0_txp : out STD_LOGIC;
    CLK_MGT_clk_n : in STD_LOGIC;
    CLK_MGT_clk_p : in STD_LOGIC;
    
    -----------------------------------------------------------------------
    --ADC and POWER, OVC for CHANNELS SECTION
    -----------------------------------------------------------------------
    
     --PowerEnable
    PWR_EN               :       out     STD_LOGIC_VECTOR(6 downto 0);
    
    --ADC
    ADC_SCL              :       out     STD_LOGIC_VECTOR(6 downto 0);
    ADC_CS               :       out     STD_LOGIC_VECTOR(6 downto 0);
    ADC_SDATA            :       in      STD_LOGIC_VECTOR(6 downto 0);
    
    --OverCurrent
    OVC_CH               :       in      STD_LOGIC_VECTOR(6 downto 0);


    -----------------------------------------------------------------------
    --I2C for system monitoring to EMIO SECTION
    -----------------------------------------------------------------------     
--    I2C_SDA              :      inout       STD_LOGIC;
--    I2C_SCL              :      inout       STD_LOGIC;
    
    -----------------------------------------------------------------------
    --UART TO CHANNELs SECTION
    -----------------------------------------------------------------------   
    RX_IN : in STD_LOGIC_vector(6 downto 0);
    TX_OUT : out STD_LOGIC;
    
    -----------------------------------------------------------------------
    --TRG from channels SECTION
    -----------------------------------------------------------------------
    OUT_TIME_P          :in      STD_LOGIC_VECTOR(6 downto 0);
    OUT_TIME_N          :in      STD_LOGIC_VECTOR(6 downto 0);

    -----------------------------------------------------------------------
    --TRIGGER from CABLE SECTION to gate Trigger and Pulse
    -----------------------------------------------------------------------
    EXT_TRG_P           :       in      STD_LOGIC;
    EXT_TRG_N           :       in      STD_LOGIC;
    
    -----------------------------------------------------------------------
--    EXT_TRG from outside to gate Trigger and Pulse
    EXT_TRG             :       in       STD_LOGIC;  --Nuovo
    -----------------------------------------------------------------------
    
    -----------------------------------------------------------------------
    --Trigger Out for Debug
    OUT_TRG            :       out       STD_LOGIC;  --Nuovo
    -----------------------------------------------------------------------
    SPI_CS				:	out		STD_LOGIC;
    SPI_SCLK				:	out		STD_LOGIC;
    SPI_MISO				:	in		STD_LOGIC;
    SPI_MOSI				:	out		STD_LOGIC;
    
    EEPROM_SDATA 			: inout STD_LOGIC;
    EEPROM_SCL				: inout STD_LOGIC;
    
    -----------------------------------------------------------------------
    --CLK SECTION
    -----------------------------------------------------------------------
    
    --CABLE CLOCK 25 MHZ
    REF_CLK_P           :       out      STD_LOGIC;
    REF_CLK_N           :       out      STD_LOGIC;
    
    --Si5338 Clock
    FCLK125             :   in      std_logic;
    
    -- Oscillator CLOCK
    CLK_25MHZ           :       in      STD_LOGIC;
    
    -----------------------------------------------------------------------
    --WR PTP CORE
    -----------------------------------------------------------------------
    CLK20_VCXO          :       in      STD_LOGIC;
    
--    PPS_OUT_WR			:		out 	STD_LOGIC;
--    WR_CLK				:		out 	STD_LOGIC;
    
    
    PLL125_REF_P        :       in      STD_LOGIC;
    PLL125_REF_N        :       in      STD_LOGIC;
    GTX125_REF_P        :       in      STD_LOGIC;
    GTX125_REF_N        :       in      STD_LOGIC;
                        
    PLLDAC_SCLK         :       out      STD_LOGIC;
    PLLDAC_DIN          :       out      STD_LOGIC;
    PLL25DAC_CS         :       out      STD_LOGIC;
    PLL20DAC_CS         :       out      STD_LOGIC;
    
    UART_DBG_RX	:	out STD_LOGIC;
    UART_DBG_TX	:	in STD_LOGIC;
    
    SFP_DAQ_TX_DISABLE : out STD_LOGIC;
    
    SFP_TX_P            :       out      STD_LOGIC;
    SFP_TX_N            :       out      STD_LOGIC;
    SFP_RX_P            :       in      STD_LOGIC;
    SFP_RX_N            :       in      STD_LOGIC;
    SFP_RATE_SELECT     :       out      STD_LOGIC;
    SFP_TX_FAULT        :       in      STD_LOGIC;
    SFP_TX_DISABLE      :       out      STD_LOGIC;
    SFP_LOS             :       in      STD_LOGIC;
    SFP_DET             :       in      STD_LOGIC;
    SFP_WR_SCL          :       inout   STD_LOGIC;
    SFP_WR_SDA          :       inout   STD_LOGIC

   );
   
end TOP;

architecture Behavioral of TOP is


component TOP_block_wrapper is
  port (
    DDR_cas_n : inout STD_LOGIC;
    DDR_cke : inout STD_LOGIC;
    DDR_ck_n : inout STD_LOGIC;
    DDR_ck_p : inout STD_LOGIC;
    DDR_cs_n : inout STD_LOGIC;
    DDR_reset_n : inout STD_LOGIC;
    DDR_odt : inout STD_LOGIC;
    DDR_ras_n : inout STD_LOGIC;
    DDR_we_n : inout STD_LOGIC;
    DDR_ba : inout STD_LOGIC_VECTOR ( 2 downto 0 );
    DDR_addr : inout STD_LOGIC_VECTOR ( 14 downto 0 );
    DDR_dm : inout STD_LOGIC_VECTOR ( 3 downto 0 );
    DDR_dq : inout STD_LOGIC_VECTOR ( 31 downto 0 );
    DDR_dqs_n : inout STD_LOGIC_VECTOR ( 3 downto 0 );
    DDR_dqs_p : inout STD_LOGIC_VECTOR ( 3 downto 0 );
    FIXED_IO_mio : inout STD_LOGIC_VECTOR ( 53 downto 0 );
    FIXED_IO_ddr_vrn : inout STD_LOGIC;
    FIXED_IO_ddr_vrp : inout STD_LOGIC;
    FIXED_IO_ps_srstb : inout STD_LOGIC;
    FIXED_IO_ps_clk : inout STD_LOGIC;
    FIXED_IO_ps_porb : inout STD_LOGIC;
    FCLK_CLK_0 : out STD_LOGIC;
    FCLK_CLK_1 : out STD_LOGIC;
    S_AXIS_0_tdata : in STD_LOGIC_VECTOR (31 downto 0 );
    S_AXIS_0_tlast : in STD_LOGIC;
    S_AXIS_0_tready : out STD_LOGIC;
    S_AXIS_0_tvalid : in STD_LOGIC;
    --s_axis_aresetn_0 : in STD_LOGIC;
    ext_reset_in_0 : in STD_LOGIC;
    
    
    --sfp to fpga--
    fiber_detect : in STD_LOGIC_VECTOR ( 1 downto 0 );
    sfp_0_rxn : in STD_LOGIC;
    sfp_0_rxp : in STD_LOGIC;
    sfp_0_txn : out STD_LOGIC;
    sfp_0_txp : out STD_LOGIC;
    -- AXI Ethernet shared logic (SupportLevel = 0), see eth_gtp_support
    eth_gtref_clk : in STD_LOGIC;
    eth_gtref_clk_buf : in STD_LOGIC;
    eth_gt0_pll0outclk : in STD_LOGIC;
    eth_gt0_pll0outrefclk : in STD_LOGIC;
    eth_gt0_pll1outclk : in STD_LOGIC;
    eth_gt0_pll1outrefclk : in STD_LOGIC;
    eth_gt0_pll0lock : in STD_LOGIC;
    eth_gt0_pll0refclklost : in STD_LOGIC;
    eth_gt0_pll0reset : out STD_LOGIC;
    eth_userclk : in STD_LOGIC;
    eth_userclk2 : in STD_LOGIC;
    eth_rxuserclk : in STD_LOGIC;
    eth_rxuserclk2 : in STD_LOGIC;
    eth_mmcm_locked : in STD_LOGIC;
    eth_mmcm_reset : out STD_LOGIC;
    eth_pma_reset : in STD_LOGIC;
    eth_txoutclk : out STD_LOGIC;
    eth_rxoutclk : out STD_LOGIC;

    


    
    --Reset--
     peripheral_aresetn : out STD_LOGIC_VECTOR ( 0 to 0 );
    

    
    --I2C--
--    IIC_0_scl_io : inout STD_LOGIC;
--    IIC_0_sda_io : inout STD_LOGIC;
    
    --UART--
    UART1_TX : out STD_LOGIC;
    UART1_RX : in STD_LOGIC;
    
    --RunControl--
    PWR_EN_0 : out STD_LOGIC_VECTOR ( 6 downto 0 );
    Rc_CLK_est_int : out STD_LOGIC;
    RunC_CLK_OK : in STD_LOGIC;
    Runc_CLK_Lost : in STD_LOGIC;
    Runc_CLK_Found : in STD_LOGIC;
    Runc_CLK_ResFlg : out STD_LOGIC;
    Letto_CLK_res_flag : in STD_LOGIC;
    Clock_register : in STD_LOGIC_VECTOR ( 14 downto 0 );
    Clock_register_out : out STD_LOGIC_VECTOR ( 3 downto 0 );
    FIFO_DATA_COUNT_0 : in STD_LOGIC_VECTOR ( 14 downto 0 );
    RC_Tag_OK : in STD_LOGIC_VECTOR ( 2 downto 0 );
    Res_TagFlg : out STD_LOGIC;
    Runc_Val_Tag0 : out STD_LOGIC_VECTOR ( 15 downto 0 );
    UnixTime_ARM : out STD_LOGIC_VECTOR ( 31 downto 0 );
    FLAG_WR_Unix_Time : out STD_LOGIC;
    PPS_contati : in STD_LOGIC_VECTOR ( 31 downto 0 );
    RC_Puls_1ms : out STD_LOGIC_VECTOR ( 13 downto 0 );
    CS_ENABLE : out STD_LOGIC_VECTOR ( 6 downto 0 );
    FREQ_EVENTI_0 : in STD_LOGIC_VECTOR ( 15 downto 0 );
    FREQ_EVENTI_1 : in STD_LOGIC_VECTOR ( 15 downto 0 );
    FREQ_EVENTI_2 : in STD_LOGIC_VECTOR ( 15 downto 0 );
    FREQ_EVENTI_3 : in STD_LOGIC_VECTOR ( 15 downto 0 );
    FREQ_EVENTI_4 : in STD_LOGIC_VECTOR ( 15 downto 0 );
    FREQ_EVENTI_5 : in STD_LOGIC_VECTOR ( 15 downto 0 );
    FREQ_EVENTI_6 : in STD_LOGIC_VECTOR ( 15 downto 0 );
    FREQ_EVENTI_7 : in STD_LOGIC_VECTOR ( 15 downto 0 );
    FREQ_EVENTI_8 : in STD_LOGIC_VECTOR ( 15 downto 0 );
    FREQ_EVENTI_9 : in STD_LOGIC_VECTOR ( 15 downto 0 );
    FREQ_EVENTI_10 : in STD_LOGIC_VECTOR ( 15 downto 0 );
    FREQ_EVENTI_11 : in STD_LOGIC_VECTOR ( 15 downto 0 );
    FREQ_EVENTI_12 : in STD_LOGIC_VECTOR ( 15 downto 0 );
    FREQ_EVENTI_13 : in STD_LOGIC_VECTOR ( 15 downto 0 );
    FREQ_EVENTI_14 : in STD_LOGIC_VECTOR ( 15 downto 0 );
    FREQ_EVENTI_15 : in STD_LOGIC_VECTOR ( 15 downto 0 );
    FREQ_EVENTI_16 : in STD_LOGIC_VECTOR ( 15 downto 0 );
    FREQ_EVENTI_17 : in STD_LOGIC_VECTOR ( 15 downto 0 );
    FREQ_EVENTI_18 : in STD_LOGIC_VECTOR ( 15 downto 0 );
    FREQ_EVENTI_0_gate : in STD_LOGIC_VECTOR ( 15 downto 0 );
    FREQ_EVENTI_1_gate : in STD_LOGIC_VECTOR ( 15 downto 0 );
    FREQ_EVENTI_2_gate : in STD_LOGIC_VECTOR ( 15 downto 0 );
    FREQ_EVENTI_3_gate : in STD_LOGIC_VECTOR ( 15 downto 0 );
    FREQ_EVENTI_4_gate : in STD_LOGIC_VECTOR ( 15 downto 0 );
    FREQ_EVENTI_5_gate : in STD_LOGIC_VECTOR ( 15 downto 0 );
    FREQ_EVENTI_6_gate : in STD_LOGIC_VECTOR ( 15 downto 0 );
    FREQ_TRG           : in STD_LOGIC_VECTOR (15 downto 0);
    FREQ_PPS_TRG           : in STD_LOGIC_VECTOR (15 downto 0);
    Dead_Time : in STD_LOGIC_VECTOR ( 31 downto 0 );
    Fifo_HF : in STD_LOGIC;
    COUNTER200M : in STD_LOGIC_VECTOR ( 27 downto 0 );
    locked : in STD_LOGIC;
    PSDONE : in STD_LOGIC;
    CLK_failed : in STD_LOGIC;
    OVC_CH : in STD_LOGIC_VECTOR ( 6 downto 0 );
    CALIBRAZIONE : out STD_LOGIC;
    CLK_SEL_out : out STD_LOGIC;
    ENERGY_MAX : out STD_LOGIC_VECTOR ( 10 downto 0 );
    RITARDO : out STD_LOGIC_VECTOR ( 7 downto 0 );
    RC_EvSecEn : out STD_LOGIC;
    
    CLK_MAIN200 : in STD_LOGIC;
    
    EN_GATE : out STD_LOGIC_VECTOR(3 downto 0);
    trg_choice : out std_logic;
    Window  : out std_logic_vector(31 downto 0);
    Delay : out std_logic_vector(31 downto 0);
    boot_enable : out STD_LOGIC_VECTOR(6 downto 0);
    
    Acq_enable : out std_logic_vector(8 downto 0);
    Rate_enable: out std_logic_vector(8 downto 0);
    
    multi_trg  : out std_logic_vector(7 downto 0);
    flush_tlast: out std_logic;
    check_flush : in std_logic;
    
    trg_mux		: out std_logic;
    trg_edge_mux: out std_logic;
    
    UART_WR_RX : in STD_LOGIC;
    UART_WR_TX : out STD_LOGIC;
    
    M05_CLK_WR : in STD_LOGIC;
    M05_ARESETN_WR : in STD_LOGIC;

    M05_AXI_WR_awaddr : out STD_LOGIC_VECTOR ( 31 downto 0 );
    M05_AXI_WR_awprot : out STD_LOGIC_VECTOR ( 2 downto 0 );
    M05_AXI_WR_awvalid : out STD_LOGIC_VECTOR ( 0 to 0 );
    M05_AXI_WR_awready : in STD_LOGIC_VECTOR ( 0 to 0 );
    M05_AXI_WR_wdata : out STD_LOGIC_VECTOR ( 31 downto 0 );
    M05_AXI_WR_wstrb : out STD_LOGIC_VECTOR ( 3 downto 0 );
    M05_AXI_WR_wvalid : out STD_LOGIC_VECTOR ( 0 to 0 );
    M05_AXI_WR_wready : in STD_LOGIC_VECTOR ( 0 to 0 );
    M05_AXI_WR_bresp : in STD_LOGIC_VECTOR ( 1 downto 0 );
    M05_AXI_WR_bvalid : in STD_LOGIC_VECTOR ( 0 to 0 );
    M05_AXI_WR_bready : out STD_LOGIC_VECTOR ( 0 to 0 );
    M05_AXI_WR_araddr : out STD_LOGIC_VECTOR ( 31 downto 0 );
    M05_AXI_WR_arprot : out STD_LOGIC_VECTOR ( 2 downto 0 );
    M05_AXI_WR_arvalid : out STD_LOGIC_VECTOR ( 0 to 0 );
    M05_AXI_WR_arready : in STD_LOGIC_VECTOR ( 0 to 0 );
    M05_AXI_WR_rdata : in STD_LOGIC_VECTOR ( 31 downto 0 );
    M05_AXI_WR_rresp : in STD_LOGIC_VECTOR ( 1 downto 0 );
    M05_AXI_WR_rvalid : in STD_LOGIC_VECTOR ( 0 to 0 );
    M05_AXI_WR_rready : out STD_LOGIC_VECTOR ( 0 to 0 );
    
    M_AXIS_AXIS_TO_WBS_tdata : out STD_LOGIC_VECTOR ( 31 downto 0 );
    M_AXIS_AXIS_TO_WBS_tkeep : out STD_LOGIC_VECTOR ( 3 downto 0 );
    M_AXIS_AXIS_TO_WBS_tlast : out STD_LOGIC;
    M_AXIS_AXIS_TO_WBS_tready : in STD_LOGIC;
    M_AXIS_AXIS_TO_WBS_tvalid : out STD_LOGIC;
    
    
    S_AXIS_WBS_TO_AXIS_tdata : in STD_LOGIC_VECTOR ( 31 downto 0 );
    S_AXIS_WBS_TO_AXIS_tkeep : in STD_LOGIC_VECTOR ( 3 downto 0 );
    S_AXIS_WBS_TO_AXIS_tlast : in STD_LOGIC;
    S_AXIS_WBS_TO_AXIS_tready : out STD_LOGIC;
    S_AXIS_WBS_TO_AXIS_tvalid : in STD_LOGIC;
    
    
    FIFO_AXI_RSTN : in STD_LOGIC


  );
  end component TOP_block_wrapper;
  
  
component wrc_board_swgo is

    generic(
    -- set to 1 to speed up some initialization processes during simulation
    g_simulation                : integer := 0; 
    -- Select whether to include external ref clock input
    g_with_external_clock_input : integer := 0; --(Controllare)
    -- Number of aux clocks syntonized by WRPC to WR timebase
    g_aux_clks                  : integer := 0; --(Controllare)
    -- "plainfbrc" = expose WRC fabric interface
    -- "streamers" = attach WRC streamers to fabric interface
    -- "etherbone" = attach Etherbone slave to fabric interface
    g_fabric_iface              : string  := "streamers";
    -- parameters configuration when g_fabric_iface = "streamers" (otherwise ignored)
    --g_streamers_op_mode        : t_streamers_op_mode  := TX_AND_RX;
    --g_tx_streamer_params       : t_tx_streamer_params := c_tx_streamer_params_defaut;
    --g_rx_streamer_params       : t_rx_streamer_params := c_rx_streamer_params_defaut;
    -- memory initialisation file for embedded CPU
    g_dpram_initf               : string  := "wrc_last.bram";--wrc_phy16.bram";  --(Controllare)
    -- identification (id and ver) of the layout of words in the generic diag interface
    g_diag_id                   : integer := 0;
    g_diag_ver                  : integer := 0;
    -- size the generic diag interface
    g_diag_ro_vector_width      : integer := 0;
    g_diag_rw_vector_width      : integer := 0
    );
    
  port (
    ---------------------------------------------------------------------------
    -- Clocks/resets
    ---------------------------------------------------------------------------
    -- Reset from system fpga
    areset_n_i          : in  std_logic;
    -- Optional reset input active low with rising edge detection. Does not
    -- reset PLLs.
    areset_edge_n_i     : in  std_logic := '1';
    -- Clock inputs from the board
    clk_20m_vcxo_i      : in  std_logic;
    clk_125m_pllref_p_i : in  std_logic;
    clk_125m_pllref_n_i : in  std_logic;
    clk_125m_gtp_n_i    : in  std_logic;
    clk_125m_gtp_p_i    : in  std_logic;
    -- 10MHz ext ref clock input (g_with_external_clock_input = TRUE)
    clk_10m_ext_i       : in  std_logic := '0';  --(Controllare ma non dovrebbe servire avendo tutto sulla main)
    -- External PPS input (g_with_external_clock_input = TRUE)
    pps_ext_i           : in  std_logic := '0';  --(Controllare ma non dovrebbe servire )
    -- 62.5MHz sys clock output
    clk_sys_62m5_o      : out std_logic; --(Controllare)
    -- 125MHz ref clock output
    clk_ref_125m_o      : out std_logic;
    -- active low reset outputs, synchronous to 62m5 and 125m clocks
    rst_sys_62m5_n_o    : out std_logic;
    rst_ref_125m_n_o    : out std_logic;

    ---------------------------------------------------------------------------
    -- Shared SPI interface to DACs
    ---------------------------------------------------------------------------
    plldac_sclk_o   : out std_logic;
    plldac_din_o    : out std_logic;
    pll25dac_cs_n_o : out std_logic;
    pll20dac_cs_n_o : out std_logic;

    ---------------------------------------------------------------------------
    -- SFP I/O for transceiver and SFP management info
    ---------------------------------------------------------------------------
    sfp_tx_p_o         : out std_logic;
    sfp_tx_n_o         : out std_logic;
    sfp_rx_p_i         : in  std_logic;
    sfp_rx_n_i         : in  std_logic;
    sfp_det_i         : in  std_logic := '1'; --(Controllare forse necessario per il detect dell'SFP)
    sfp_sda_i         : in  std_logic;  --(Controllare perche in teoria non servono avendo l'i2c sxi con la eeprom dedicata)
    sfp_sda_o         : out std_logic;  --(Controllare)
    sfp_sda_t         : out std_logic;  --(Controllare)
    sfp_scl_i         : in  std_logic;  --(Controllare)
    sfp_scl_o         : out std_logic;  --(Controllare)
    sfp_scl_t         : out std_logic;  --(Controllare)
    sfp_rate_select_o : out std_logic;
    sfp_tx_fault_i    : in  std_logic := '0';
    sfp_tx_disable_o  : out std_logic;
    sfp_los_i         : in  std_logic := '0';

    ---------------------------------------------------------------------------
    -- I2C EEPROM
    ---------------------------------------------------------------------------
    eeprom_sda_i : in  std_logic;
    eeprom_sda_o : out std_logic;
    eeprom_sda_t : out std_logic;
    eeprom_scl_i : in  std_logic;
    eeprom_scl_o : out std_logic;
    eeprom_scl_t : out std_logic;

    ---------------------------------------------------------------------------
    -- Onewire interface
    ---------------------------------------------------------------------------
--    thermo_id_i : in  std_logic;
--    thermo_id_o : out std_logic;
--    thermo_id_t : out std_logic;

    ---------------------------------------------------------------------------
    -- UART
    ---------------------------------------------------------------------------
    uart_rxd_i : in  std_logic;
    uart_txd_o : out std_logic;

    ---------------------------------------------------------------------------
    -- Flash memory SPI interface  --(Controllare)
    ---------------------------------------------------------------------------
    flash_sclk_o : out std_logic;
    flash_ncs_o  : out std_logic;
    flash_mosi_o : out std_logic;
    flash_miso_i : in  std_logic;

    ---------------------------------------------------------------------------
    -- External WB interface  --(Controllare)
    ---------------------------------------------------------------------------
    --aux_master_adr_o   : out std_logic_vector(c_wishbone_address_width-1 downto 0);
    --aux_master_dat_o   : out std_logic_vector(c_wishbone_data_width-1 downto 0);
    --aux_master_dat_i   : in  std_logic_vector(c_wishbone_data_width-1 downto 0) := (others => '0');
    --aux_master_sel_o   : out std_logic_vector(c_wishbone_address_width/8-1 downto 0);
    --aux_master_we_o    : out std_logic;
    --aux_master_cyc_o   : out std_logic;
    --aux_master_stb_o   : out std_logic;
    --aux_master_ack_i   : in  std_logic                                          := '0';
    --aux_master_int_i   : in  std_logic                                          := '0';
    --aux_master_err_i   : in  std_logic                                          := '0';
    --aux_master_rty_i   : in  std_logic                                          := '0';
    --aux_master_stall_i : in  std_logic                                          := '0';

    ------------------------------------------
    -- Axi Slave Bus Interface S00_AXI
    ------------------------------------------
    s00_axi_aclk_o  : out std_logic;
    s00_axi_aresetn : in  std_logic := '1';
    s00_axi_awaddr  : in  std_logic_vector(31 downto 0) := (others=>'0');
    --s00_axi_awprot  : in  std_logic_vector(2 downto 0);
    s00_axi_awvalid : in  std_logic := '0';
    s00_axi_awready : out std_logic;
    s00_axi_wdata   : in  std_logic_vector(31 downto 0) := (others=>'0');
    s00_axi_wstrb   : in  std_logic_vector(3 downto 0)  := (others=>'0');
    s00_axi_wvalid  : in  std_logic := '0';
    s00_axi_wready  : out std_logic;
    s00_axi_bresp   : out std_logic_vector(1 downto 0);
    s00_axi_bvalid  : out std_logic;
    s00_axi_bready  : in  std_logic := '0';
    s00_axi_araddr  : in  std_logic_vector(31 downto 0) := (others=>'0');
    --s00_axi_arprot  : in std_logic_vector(2 downto 0);
    s00_axi_arvalid : in  std_logic := '0';
    s00_axi_arready : out std_logic;
    s00_axi_rdata   : out std_logic_vector(31 downto 0);
    s00_axi_rresp   : out std_logic_vector(1 downto 0);
    s00_axi_rvalid  : out std_logic;
    s00_axi_rready  : in  std_logic := '0';
    s00_axi_rlast   : out std_logic;
    axi_int_o       : out std_logic;

    
    ---------------------------------------------------------------------------
    -- WR streamers (when g_fabric_iface = "streamers")
    ---------------------------------------------------------------------------
    --wrs_tx_data_i  : in  std_logic_vector(c_tx_streamer_params_defaut.data_width-1 downto 0) := (others => '0');
    wrs_tx_data_i  : in  std_logic_vector(31 downto 0) := (others => '0');
    wrs_tx_valid_i : in  std_logic                                        := '0';
    wrs_tx_dreq_o  : out std_logic;
    wrs_tx_last_i  : in  std_logic                                        := '1';
    wrs_tx_flush_i : in  std_logic                                        := '0';
    wrs_tx_cfg_mac_l_i : in  std_logic_vector(47 downto 0)                := x"000000000000";
    wrs_tx_cfg_mac_t_i : in  std_logic_vector(47 downto 0)                := x"ffffffffffff";
    wrs_tx_cfg_etype_i : in  std_logic_vector(15 downto 0)                := x"dbff";
    wrs_rx_first_o : out std_logic;
    wrs_rx_last_o  : out std_logic;
    --wrs_rx_data_o  : out std_logic_vector(c_rx_streamer_params_defaut.data_width-1 downto 0);
    wrs_rx_data_o  : out std_logic_vector(31 downto 0);
    wrs_rx_valid_o : out std_logic;
    wrs_rx_dreq_i  : in  std_logic                                        := '0';
    wrs_rx_cfg_mac_l_i : in std_logic_vector(47 downto 0)                 := x"000000000000";
    wrs_rx_cfg_mac_r_i : in std_logic_vector(47 downto 0)                 := x"000000000000";
    wrs_rx_cfg_etype_i : in std_logic_vector(15 downto 0)                 := x"dbff";
    wrs_rx_cfg_acc_b_i : in std_logic                                     := '1';
    wrs_rx_cfg_flt_r_i : in std_logic                                     := '0';
    wrs_rx_cfg_fix_l_i : in std_logic_vector(27 downto 0)                 := x"0000000";

    ---------------------------------------------------------------------------
    -- Generic diagnostics interface (access from WRPC via SNMP or uart console  
    ---------------------------------------------------------------------------
    aux_diag_i : in  std_logic_vector(g_diag_ro_vector_width - 1 downto 0) := (others => '0');
    aux_diag_o : out std_logic_vector(g_diag_rw_vector_width - 1 downto 0) := (others => '0');

    ---------------------------------------------------------------------------
    -- Aux clocks control
    ---------------------------------------------------------------------------
    tm_dac_value_o       : out std_logic_vector(31 downto 0);
    tm_dac_wr_o          : out std_logic_vector(g_aux_clks-1 downto 0);
    tm_clk_aux_lock_en_i : in  std_logic_vector(g_aux_clks-1 downto 0) := (others => '0');
    tm_clk_aux_locked_o  : out std_logic_vector(g_aux_clks-1 downto 0);

    ---------------------------------------------------------------------------
    -- External Tx Timestamping I/F 
    ---------------------------------------------------------------------------
    tstamps_stb_o       : out std_logic;
    tstamps_tsval_o     : out std_logic_vector(31 downto 0);
    tstamps_port_id_o   : out std_logic_vector(5 downto 0);
    tstamps_frame_id_o  : out std_logic_vector(15 downto 0);
    tstamps_incorrect_o : out std_logic;
    tstamps_ack_i       : in  std_logic := '1';

    -----------------------------------------
    -- Timestamp helper signals, used for Absolute Calibration
    -----------------------------------------
    abscal_txts_o       : out std_logic;
    abscal_rxts_o       : out std_logic;


    ---------------------------------------------------------------------------
    -- Pause Frame Control
    ---------------------------------------------------------------------------
    fc_tx_pause_req_i   : in  std_logic                     := '0';
    fc_tx_pause_delay_i : in  std_logic_vector(15 downto 0) := x"0000";
    fc_tx_pause_ready_o : out std_logic;

    ---------------------------------------------------------------------------
    -- Timecode I/F  
    ---------------------------------------------------------------------------
    tm_link_up_o    : out std_logic;
    tm_time_valid_o : out std_logic;
    tm_tai_o        : out std_logic_vector(39 downto 0);
    tm_cycles_o     : out std_logic_vector(27 downto 0);

    ---------------------------------------------------------------------------
    -- Buttons, LEDs and PPS output
    ---------------------------------------------------------------------------
    led_act_o  : out std_logic;
    led_link_o : out std_logic;
    --btn1_i     : in  std_logic := '1';
    --btn2_i     : in  std_logic := '1';
    -- 1PPS output
    pps_p_o    : out std_logic;
    pps_led_o  : out std_logic;
    -- Link ok indication
    link_ok_o  : out std_logic
    );


end component;
  
component synchronizer 

    port(
    
        clk: in std_logic;
        rst_in : in std_logic;
        rst_out : out std_logic
    
    );
end component;
  
component raccolta_canali is
generic (numerodicanali       : integer:= 9);
    Port ( CLK_OUT 		: in  STD_LOGIC_VECTOR (6 downto 0); --Multifase		   
           RESET 			: in  STD_LOGIC;
		   COUNTER200M 	: IN  STD_LOGIC_VECTOR (27 downto 0); -- Step 5ns
		   
-- PPS x Canale tempo 1sec			  
			  PPS				: in  STD_LOGIC;
			  COUNTA_sec	: IN  STD_LOGIC_VECTOR (31 downto 0); -- Conta Secondi
			  
-- Dal RunC ecc.		  
			   massimo 		: in  STD_LOGIC_VECTOR (10 downto 0);
			   RITARDO 		: IN  STD_LOGIC_VECTOR (7 downto 0);
			   ch_disable 	: in  STD_LOGIC_VECTOR (numerodicanali -2 downto 0);
			   rate_enable 	: in  STD_LOGIC_VECTOR (numerodicanali -2 downto 0);
               calibrazione : in  STD_LOGIC;
               RC_EvSecEn 	: in  STD_LOGIC;
		       eventi_freq 	: OUT F_ARRAY_Type;	  
		       eventi_freq_gate 	: OUT F_ARRAY_Type;	
		       eventi_freq_trg : out std_logic_vector (15 downto 0); 
			   Pulser 		: in  STD_LOGIC;
			  
	-- Al CANALE		  
           time_p 		: in  STD_LOGIC_VECTOR (numerodicanali -2 downto 0);
           time_n 		: in  STD_LOGIC_VECTOR (numerodicanali -2 downto 0);
		   miso 			: in  STD_LOGIC_VECTOR (numerodicanali -2 downto 0);
           sclk 			: out  STD_LOGIC_VECTOR (numerodicanali -2 downto 0);	
           chip_select 	: out  STD_LOGIC_VECTOR (numerodicanali -2 downto 0);
           gate : in std_logic;
           gate_star : in std_logic;
           gate_pulser : in std_logic;
           gen_trg : in std_logic;
           trg_choice_ch : in std_logic;
           
	-- To FIFO	
		  Fifo_HFull	: in   STD_LOGIC;
		  wr_enable 	: out  STD_LOGIC;
          data_out 		: out  STD_LOGIC_VECTOR (79 downto 0);
          
          
    -- FROM CHANNEL 
          flag_event_out : out std_logic_vector (numerodicanali-1 downto 0);
          trg_time : out std_logic_vector(numerodicanali-1 downto 0)
          ); 
           
end component raccolta_canali;

component clk_wiz_1
port
 (-- Clock in ports
  -- Clock out ports
  clk_out1          : out    std_logic;
  clk_out2          : out    std_logic;
  clk_out3          : out    std_logic;
  clk_out4          : out    std_logic;
  clk_out5          : out    std_logic;
  clk_out6          : out    std_logic;
  clk_out7          : out    std_logic;
  -- Status and control signals
  reset             : in     std_logic;
  locked            : out    std_logic;
  CLK_IN1           : in     std_logic
 );
end component;


COMPONENT fifo_generator_0
  PORT (
    clk : IN STD_LOGIC;
    rst : IN STD_LOGIC;
    din : IN STD_LOGIC_VECTOR(127 DOWNTO 0);
    wr_en : IN STD_LOGIC;
    rd_en : IN STD_LOGIC;
    dout : OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
    full : OUT STD_LOGIC;
    empty : OUT STD_LOGIC;
    valid : OUT STD_LOGIC;
    wr_data_count : OUT STD_LOGIC_VECTOR(13 DOWNTO 0);
    prog_full : OUT STD_LOGIC
  );
  END COMPONENT;


COMPONENT FIFO_DATA
  PORT (
    rst : IN STD_LOGIC;
    wr_clk : IN STD_LOGIC;
    rd_clk : IN STD_LOGIC;
    din : IN STD_LOGIC_VECTOR(127 DOWNTO 0);
    wr_en : IN STD_LOGIC;
    rd_en : IN STD_LOGIC;
    dout : OUT STD_LOGIC_VECTOR(15 DOWNTO 0);
    full : OUT STD_LOGIC;
    empty : OUT STD_LOGIC;
    prog_full : OUT STD_LOGIC
  );
END COMPONENT;

COMPONENT fifo_generator_1
  PORT (
    clk : IN STD_LOGIC;
    srst : IN STD_LOGIC;
    din : IN STD_LOGIC_VECTOR(95 DOWNTO 0);
    wr_en : IN STD_LOGIC;
    rd_en : IN STD_LOGIC;
    dout : OUT STD_LOGIC_VECTOR(95 DOWNTO 0);
    full : OUT STD_LOGIC;
    empty : OUT STD_LOGIC;
    prog_full : OUT STD_LOGIC
  );
END COMPONENT;

--Extending in time the trigger signal
component Trigger_EXT
    port(
    
        Reset : in STD_LOGIC;
        CLK : in STD_LOGIC;
        Trigger_IN : in STD_LOGIC;
        EN_Ext_TRG   : in STD_LOGIC;
        Window : in STD_LOGIC_VECTOR (31 downto 0);
        Delay : in STD_LOGIC_VECTOR(31 downto 0);
        TRG_Out : out STD_LOGIC
        
    );
end component;


component trigger_out_generation
    generic(
    
        numero_canali : integer := 8
        
    );

    port(
    
        clk: in std_logic;
        rst : in std_logic;
        trigger_time_ch : in std_logic_vector(numero_canali-2 downto 0);
        multiplicity : std_logic_vector(numero_canali-1 downto 0);
        trg_out : out std_logic
  
    );
end component;


  
attribute keep : string;

--Clock--  
--signal FCLK_CLK_0 : std_logic;
signal FCLK_CLK_1 : std_logic;
signal Mast_CLK25MHz : STD_LOGIC;
signal CLK_IN_Cavo	 : STD_LOGIC;
signal FCLK_25 : std_logic;
SIGNAL CLK_SEL_out : std_logic:='0';




--AXI--
signal S_AXIS_0_tlast : std_logic;
signal S_AXIS_0_tready : std_logic;
signal S_AXIS_0_tvalid : std_logic;
signal S_AXIS_0_tdata : std_logic_vector(31 downto 0);

--Segnale UART--
signal RX_IN_ps :   std_logic;

--Power Enable--
signal  PWR_EN_0 : std_logic_vector(6 downto 0); --Bisogna stare attenti che nel vecchio TOP aveva un nome diverso

--I2C--
signal I2C0_SCL_I  : STD_LOGIC;
signal I2C0_SCL_O  : STD_LOGIC;
signal I2C0_SCL_T  : STD_LOGIC;
signal I2C0_SDA_I  : STD_LOGIC;
signal I2C0_SDA_O  : STD_LOGIC;
signal I2C0_SDA_T  : STD_LOGIC;

--MultyChannel--
signal CLK_OUT      :   STD_LOGIC_VECTOR(6 downto 0);
signal reset : std_logic := '0';
signal COUNTER200M : std_logic_vector(27 downto 0);
signal PPS: STD_LOGIC:='0';
signal COUNTA_sec: STD_LOGIC_VECTOR (31 downto 0);
signal calibrazione: STD_LOGIC:='0';
signal RC_EvSecEn: STD_LOGIC;
signal FREQ_METER: F_ARRAY_Type;
signal FREQ_METER_GATE: F_ARRAY_Type;
signal FREQ_ABS_TRG: std_logic_vector(15 downto 0);
signal FREQ_METER_TRG: std_logic_vector(15 downto 0);
signal PULSER_Out: STD_LOGIC;

--FIFO--
signal Fifo_HFull_int: STD_LOGIC;
attribute keep of Fifo_HFull_int : signal is "true";
signal wr_en_fifo: std_logic;
signal AXI_Reset : STD_LOGIC;
signal DATA_128bit : std_logic_vector(127 downto 0);
signal RD_EN_FIFO : std_logic;
signal valid : std_logic;
signal FIFO_Empty_32 : STD_LOGIC;
signal wr_data_count : STD_LOGIC_VECTOR(14 downto 0);

--Reset--
signal peripheral_aresetn : STD_LOGIC_VECTOR(0 downto 0);

-- AXI Ethernet 1000BASE-X shared logic / shared GTPE2_COMMON
signal gtp_pll0_ctrl          : t_gtp_pll0_ctrl;
signal gtp_common             : t_gtp_common_out;
signal eth_gtref_clk          : std_logic;
signal eth_gtref_clk_buf      : std_logic;
signal eth_gt0_pll0reset      : std_logic;
signal eth_userclk            : std_logic;
signal eth_userclk2           : std_logic;
signal eth_rxuserclk          : std_logic;
signal eth_rxuserclk2         : std_logic;
signal eth_mmcm_locked        : std_logic;
signal eth_mmcm_reset         : std_logic;
signal eth_pma_reset          : std_logic;
signal eth_txoutclk           : std_logic;
signal eth_rxoutclk           : std_logic;
signal eth_reset              : std_logic;


constant PKT_SIZE : positive := 512;
SIGNAL tlast_cnt : natural range 0 to PKT_SIZE-1 := 0;

attribute KEEP of tlast_cnt : signal is "true";







--DATA--
signal CHIP_SELECT_sig: std_logic_vector(6 downto 0);
signal massimo: STD_LOGIC_VECTOR (10 downto 0);
signal set_ritardo: STD_LOGIC_VECTOR (7 downto 0):=X"20";
signal DATA_event: std_logic_vector(95 downto 0);


signal din_to_AXI: STD_LOGIC_VECTOR (31 downto 0);
signal din_to_AXI_le: STD_LOGIC_VECTOR (31 downto 0);

--RESET--
signal RESET_or: std_logic;
signal EOS_Reset: std_logic;

signal LOCKED_fasi: std_logic;
signal clk_failed: std_logic;

signal AXI_STR_RXD_0_tlast_int: std_logic;
signal AXI_STR_RXD_0_tready: std_logic;
signal FIFO_nEmpty_32: std_logic;

--Si5338 Clock
signal FCLK125_int : std_logic;
signal counter_prova : std_logic_vector(11 downto 0);
attribute KEEP of counter_prova : signal is "true";
attribute dont_touch : string;
attribute dont_touch of counter_prova : signal is "true";

--RC--
signal Rc_CLK_est_int : STD_LOGIC;
signal RunC_CLK_OK : STD_LOGIC;
signal Runc_CLK_Lost : STD_LOGIC;
signal Runc_CLK_Found : STD_LOGIC;
signal Runc_CLK_ResFlg : STD_LOGIC;
signal CLK_Register_int : std_logic_vector(11 downto 0);
signal Clock_register_out_int : STD_LOGIC_VECTOR(3 downto 0);
signal Letto_CLK_res_flag_0  : STD_LOGIC;
signal CLK_Register_RC : std_logic_vector(14 downto 0);
signal RC_Tag_OK : STD_LOGIC_VECTOR (2 downto 0);
signal Res_TagFlg : STD_LOGIC;
signal Runc_Val_Tag0 : STD_LOGIC_VECTOR (15 downto 0);
signal UnixTime_ARM	: STD_LOGIC_VECTOR (31 downto 0);
signal FLAG_WR_Unix_Time : STD_LOGIC;
signal PPS_contati : STD_LOGIC_VECTOR (31 downto 0);
signal RC_Puls_1ms : STD_LOGIC_VECTOR (13 downto 0);
SIGNAL CHIP_SELECT_ENABLE : std_logic_vector(6 downto 0);
signal Dead_Time : STD_LOGIC_VECTOR(31 downto 0);
signal PSDONE : STD_LOGIC;



--Data Type--
SIGNAL DATA_event_96bits : std_logic_vector(95 downto 0);
SIGNAL CRC_8bit : std_logic_vector(7 downto 0);
CONSTANT TESTA : STD_LOGIC_VECTOR (15 downto 0):=X"BAAB";--
CONSTANT CODA : STD_LOGIC_VECTOR (15 downto 0):=X"FEEF";--

--CLK Quartz--
signal XCLK_25 : std_logic;

--Gating trigger and pulser
signal en_gate : std_logic_vector(3 downto 0);
signal trg_choice : std_logic;
signal window : std_logic_vector(31 downto 0);
signal delay : std_logic_vector(31 downto 0);
signal trg_in_ext : std_logic;
signal trg_in_ext_int : std_logic;
signal trg_out_ext : std_logic;
signal trg_out_ext_star : std_logic;
signal trg_out_ext_pulser : std_logic;
signal gen_in_trg : std_logic;
signal BOOT : std_logic_vector(6 downto 0);
signal trg_mux : std_logic;
signal trg_edge_mux : std_logic;
signal trigger_signal: std_logic;

signal acq_enable : std_logic_vector(8 downto 0); --Aggiunto canale
signal rate_enable: std_logic_vector(8 downto 0);

signal morte : std_logic;
signal rst_out_ext : std_logic;
constant rst_length : std_logic_vector(31 downto 0) := "00000000000111101000010010000000" ; --2000000 cicli (10 ms)
constant rst_delay : std_logic_vector(31 downto 0) := (others => '0'); 

signal reset_trg_out : std_logic;




signal ext_reset_in_0 : std_logic;


signal FLAG_EV : std_logic_vector(9 downto 0);
signal trigger : std_logic_vector(6 downto 0);
signal multi_trg : std_logic_vector(7 downto 0);
signal TRG_OUT_GEN : std_logic;
signal GEN_IN_TRG_EXT : std_logic;
signal num_ch_triggered: std_logic_vector(3 downto 0);

--GEN RST FIFO, AXI_FIFO, AXI_DMA--
signal reset_rc : std_logic;
signal s_axis_aresetn_0 : std_logic;
signal rst_fifo32 : std_logic;
signal flush_tlast : std_logic;
signal flush_fifo_extended : std_logic;
signal wr_en_fifo_tlast : std_logic;
signal check_flush : std_logic := '0';
signal DATA_128bit_sync: std_logic_vector(127 downto 0);





--WR Core--
signal clk_20m_vcxo: std_logic;
signal clk_125m_pllref_p: std_logic;
signal clk_125m_pllref_n: std_logic;
signal clk_125m_gtp_n: std_logic;
signal clk_125m_gtp_p: std_logic;
signal clk_sys_62m5_out: std_logic;
signal clk_ref_125m_out: std_logic;
signal rst_sys_62m5_n_out: std_logic;
signal rst_ref_125m_n_out: std_logic;

signal plldac_sclk_out: std_logic;
signal plldac_din_out: std_logic;
signal pll25dac_cs_n_out: std_logic;
signal pll20dac_cs_n_out: std_logic;

signal sfp_tx_p_out: std_logic;
signal sfp_tx_n_out: std_logic;
signal sfp_rx_p_in: std_logic;
signal sfp_rx_n_in: std_logic;
signal sfp_det_in: std_logic := '1'; --inizializzato a 1
signal sfp_sda_in: std_logic;
signal sfp_sda_out: std_logic;
signal sfp_sda_tri: std_logic;
signal sfp_scl_in: std_logic;
signal sfp_scl_out: std_logic;
signal sfp_scl_tri: std_logic;
signal sfp_rate_select_out: std_logic;
signal sfp_tx_fault_in: std_logic := '0'; --inizializzato a 0
signal sfp_tx_disable_out: std_logic;
signal sfp_los_in: std_logic := '0'; --inizializzato a 0

signal eeprom_sda_in: std_logic;
signal eeprom_sda_out: std_logic;
signal eeprom_sda_tri: std_logic;
signal eeprom_scl_in: std_logic;
signal eeprom_scl_out: std_logic;
signal eeprom_scl_tri: std_logic;

signal uart_rxd_in: std_logic;
signal uart_txd_out: std_logic;

signal s00_axi_aclk_out: std_logic;
signal s00_axi_awaddr: std_logic_vector(31 downto 0) := (others => '0'); --inizializzato a 0
signal s00_axi_awvalid: std_logic := '0'; --inizializzato a 0
signal s00_axi_awready: std_logic;
signal s00_axi_wdata: std_logic_vector(31 downto 0) := (others => '0'); --inizializzato a 0
signal s00_axi_wstrb: std_logic_vector(3 downto 0) := (others => '0'); --inizializzato a 0
signal s00_axi_wvalid: std_logic := '0'; --inizializzato a 0
signal s00_axi_wready: std_logic;
signal s00_axi_bresp: std_logic_vector(1 downto 0);
signal s00_axi_bvalid: std_logic;
signal s00_axi_bready: std_logic;
signal s00_axi_araddr: std_logic_vector(31 downto 0) := (others => '0'); --inizializzato a 0
signal s00_axi_arvalid: std_logic := '0'; --inizializzato a 0
signal s00_axi_arready: std_logic;
signal s00_axi_rdata: std_logic_vector(31 downto 0);
signal s00_axi_rresp: std_logic_vector(1 downto 0);
signal s00_axi_rvalid: std_logic;
signal s00_axi_rready: std_logic := '0'; --inizializzato a 0
signal s00_axi_rlast: std_logic;
signal axi_int_o: std_logic;

signal M_AXIS_AXIS_TO_WBS_tdata : STD_LOGIC_VECTOR ( 31 downto 0 );
signal M_AXIS_AXIS_TO_WBS_tkeep : STD_LOGIC_VECTOR ( 3 downto 0 );
signal M_AXIS_AXIS_TO_WBS_tlast : STD_LOGIC;
signal M_AXIS_AXIS_TO_WBS_tready : STD_LOGIC;
signal M_AXIS_AXIS_TO_WBS_tvalid : STD_LOGIC;
 
signal S_AXIS_WBS_TO_AXIS_tdata : STD_LOGIC_VECTOR ( 31 downto 0 );
signal S_AXIS_WBS_TO_AXIS_tkeep : STD_LOGIC_VECTOR ( 3 downto 0 );
signal S_AXIS_WBS_TO_AXIS_tlast : STD_LOGIC;
signal S_AXIS_WBS_TO_AXIS_tready : STD_LOGIC;
signal S_AXIS_WBS_TO_AXIS_tvalid : STD_LOGIC;


signal wrs_tx_data_i  :  std_logic_vector(31 downto 0) := (others => '0');
signal wrs_tx_valid_i :  std_logic := '0';
signal wrs_tx_dreq_o  :  std_logic;
signal wrs_tx_last_i  :   std_logic := '1';
signal wrs_tx_flush_i :   std_logic := '0';

signal wrs_rx_first_o : std_logic;
signal wrs_rx_last_o  : std_logic;
signal wrs_rx_data_o  : std_logic_vector(31 downto 0);
signal wrs_rx_valid_o : std_logic;
signal wrs_rx_dreq_i  : std_logic := '0';



signal aux_diag_in: std_logic_vector(0 downto 0) := (others => '0'); --IMPOSTATA A ZERO SECONDO IL GENERIC DEL WRAPPER DEL PTP CORE   inizializzato a 0
signal aux_diag_out: std_logic_vector(0 downto 0) := (others => '0'); --IMPOSTATA A ZERO SECONDO IL GENERIC DEL WRAPPER DEL PTP CORE  inizializzato a 0

signal tm_dac_value_out: std_logic_vector(31 downto 0);
signal tm_dac_wr_out: std_logic_vector(0 downto 0); --IMPOSTATA A ZERO SECONDO IL GENERIC DEL WRAPPER DEL PTP CORE  
signal tm_clk_aux_lock_en_in: std_logic_vector(0 downto 0) := (others => '0'); --IMPOSTATA A ZERO SECONDO IL GENERIC DEL WRAPPER DEL PTP CORE inizializzato a 0
signal tm_clk_aux_locked_out:  std_logic_vector(0 downto 0); --IMPOSTATA A ZERO SECONDO IL GENERIC DEL WRAPPER DEL PTP CORE 

signal tstamps_stb_out: std_logic;
signal tstamps_tsval_out: std_logic_vector(31 downto 0);
signal tstamps_port_id_out: std_logic_vector(5 downto 0);
signal tstamps_frame_id_out: std_logic_vector(15 downto 0);
signal tstamps_incorrect_out: std_logic;
signal tstamps_ack_in: std_logic := '1'; --inizializzato a 1

signal abscal_txts_out: std_logic;
signal abscal_rxts_out: std_logic;

signal fc_tx_pause_req_in: std_logic := '0'; --inizializzato a 0
signal fc_tx_pause_delay_in: std_logic_vector(15 downto 0) := (others => '0'); --inizializzato a 0
signal fc_tx_pause_ready_out: std_logic;

signal tm_link_up_out: std_logic;
signal tm_time_valid_out: std_logic;
signal tm_tai_out: std_logic_vector(39 downto 0);
signal tm_cycles_out: std_logic_vector(27 downto 0);

signal led_act_out: std_logic;
signal led_link_out: std_logic;
signal pps_p_out: std_logic;
signal pps_led_out: std_logic;
signal link_ok_out: std_logic;

signal rc_reset_pipe_i    : std_logic_vector(1 downto 0) := (others => '1');

signal UART_LB	:	STD_LOGIC;
signal flash_cs_n : std_logic;
signal flash_sck  : std_logic;
signal flash_mosi : std_logic;
signal flash_miso : std_logic;

attribute KEEP of trigger_signal : signal is "TRUE";
attribute KEEP of trg_in_ext : signal is "TRUE";
attribute KEEP of EXT_TRG_P : signal is "TRUE";
attribute KEEP of EXT_TRG_N : signal is "TRUE";



begin



--PPS_OUT_WR <= pps_p_out;
--WR_CLK <= s00_axi_aclk_out;

SFP_DAQ_TX_DISABLE <= '0';

trigger_signal <= trg_in_ext when trg_mux = '0' else EXT_TRG;
trg_in_ext <= trg_in_ext_int when trg_edge_mux = '0' else (not trg_in_ext_int);

TOP_block_i: component TOP_block_wrapper
     port map (
     
     
     
      S_AXIS_0_tdata(31 downto 0) => din_to_AXI_le,
      S_AXIS_0_tlast => AXI_STR_RXD_0_tlast_int,
      S_AXIS_0_tready => AXI_STR_RXD_0_tready,
      S_AXIS_0_tvalid => FIFO_nEmpty_32,
      DDR_addr(14 downto 0) => DDR_addr(14 downto 0),
      DDR_ba(2 downto 0) => DDR_ba(2 downto 0),
      DDR_cas_n => DDR_cas_n,
      DDR_ck_n => DDR_ck_n,
      DDR_ck_p => DDR_ck_p,
      DDR_cke => DDR_cke,
      DDR_cs_n => DDR_cs_n,
      DDR_dm(3 downto 0) => DDR_dm(3 downto 0),
      DDR_dq(31 downto 0) => DDR_dq(31 downto 0),
      DDR_dqs_n(3 downto 0) => DDR_dqs_n(3 downto 0),
      DDR_dqs_p(3 downto 0) => DDR_dqs_p(3 downto 0),
      DDR_odt => DDR_odt,
      DDR_ras_n => DDR_ras_n,
      DDR_reset_n => DDR_reset_n,
      DDR_we_n => DDR_we_n,
      FIXED_IO_ddr_vrn => FIXED_IO_ddr_vrn,
      FIXED_IO_ddr_vrp => FIXED_IO_ddr_vrp,
      FIXED_IO_mio(53 downto 0) => FIXED_IO_mio(53 downto 0),
      FIXED_IO_ps_clk => FIXED_IO_ps_clk,
      FIXED_IO_ps_porb => FIXED_IO_ps_porb,
      FIXED_IO_ps_srstb => FIXED_IO_ps_srstb,
      FCLK_CLK_0 => FCLK_25, --aggiunto --Dubbio
      FCLK_CLK_1 => FCLK_CLK_1,
      
      --sfp to FPGA--
      fiber_detect => fiber_detect,
      sfp_0_rxn => sfp_0_rxn,
      sfp_0_rxp => sfp_0_rxp,
      sfp_0_txn => sfp_0_txn,
      sfp_0_txp => sfp_0_txp,
      eth_gtref_clk => eth_gtref_clk,
      eth_gtref_clk_buf => eth_gtref_clk_buf,
      eth_gt0_pll0outclk => gtp_common.pll0_outclk,
      eth_gt0_pll0outrefclk => gtp_common.pll0_outrefclk,
      eth_gt0_pll1outclk => gtp_common.pll1_outclk,
      eth_gt0_pll1outrefclk => gtp_common.pll1_outrefclk,
      eth_gt0_pll0lock => gtp_common.pll0_lock,
      eth_gt0_pll0refclklost => gtp_common.pll0_refclklost,
      eth_gt0_pll0reset => eth_gt0_pll0reset,
      eth_userclk => eth_userclk,
      eth_userclk2 => eth_userclk2,
      eth_rxuserclk => eth_rxuserclk,
      eth_rxuserclk2 => eth_rxuserclk2,
      eth_mmcm_locked => eth_mmcm_locked,
      eth_mmcm_reset => eth_mmcm_reset,
      eth_pma_reset => eth_pma_reset,
      eth_txoutclk => eth_txoutclk,
      eth_rxoutclk => eth_rxoutclk,
      
      --Reset--
      peripheral_aresetn => peripheral_aresetn,
      
      --RC--
      Rc_CLK_est_int => Rc_CLK_est_int,
      RunC_CLK_OK => RunC_CLK_OK,
      Runc_CLK_Found => Runc_CLK_Found,
      Runc_CLK_Lost => Runc_CLK_Lost,
      Runc_CLK_ResFlg => Runc_CLK_ResFlg,
      Letto_CLK_res_flag => Letto_CLK_res_flag_0,
      Clock_register => CLK_Register_RC,
      Clock_register_out => Clock_register_out_int,    
      FIFO_DATA_COUNT_0(14 downto 0) => wr_data_count,
      RC_Tag_OK(2 downto 0) => RC_Tag_OK(2 downto 0),
      Res_TagFlg => Res_TagFlg,
      Runc_Val_Tag0(15 downto 0) => Runc_Val_Tag0(15 downto 0),
      UnixTime_ARM(31 downto 0) => UnixTime_ARM(31 downto 0),
      FLAG_WR_Unix_Time => FLAG_WR_Unix_Time,
      PPS_contati(31 downto 0) => PPS_contati(31 downto 0),
      RC_Puls_1ms(13 downto 0) => RC_Puls_1ms(13 downto 0),
      CS_ENABLE(6 downto 0) => CHIP_SELECT_ENABLE,
      FREQ_EVENTI_0(15 downto 0) => FREQ_METER(0),
      FREQ_EVENTI_1(15 downto 0) => FREQ_METER(1),
      FREQ_EVENTI_2(15 downto 0) => FREQ_METER(2),
      FREQ_EVENTI_3(15 downto 0) => FREQ_METER(3),
      FREQ_EVENTI_4(15 downto 0) => FREQ_METER(4),
      FREQ_EVENTI_5(15 downto 0) => FREQ_METER(5),
      FREQ_EVENTI_6(15 downto 0) => FREQ_METER(6),
      FREQ_EVENTI_7(15 downto 0) => FREQ_METER(7),
      FREQ_EVENTI_8(15 downto 0) => FREQ_METER(8),
      FREQ_EVENTI_9(15 downto 0) => FREQ_METER(9),
      FREQ_EVENTI_10(15 downto 0) => FREQ_METER(10),
      FREQ_EVENTI_11(15 downto 0) => FREQ_METER(11),
      FREQ_EVENTI_12(15 downto 0) => FREQ_METER(12),
      FREQ_EVENTI_13(15 downto 0) => FREQ_METER(13),
      FREQ_EVENTI_14(15 downto 0) => FREQ_METER(14),
      FREQ_EVENTI_15(15 downto 0) => FREQ_METER(15),
      FREQ_EVENTI_16(15 downto 0) => FREQ_METER(16),
      FREQ_EVENTI_17(15 downto 0) => FREQ_METER(17),
      FREQ_EVENTI_18(15 downto 0) => FREQ_METER(18),
      FREQ_EVENTI_0_gate(15 downto 0) => FREQ_METER_GATE(0),
      FREQ_EVENTI_1_gate(15 downto 0) => FREQ_METER_GATE(1),
      FREQ_EVENTI_2_gate(15 downto 0) => FREQ_METER_GATE(2),
      FREQ_EVENTI_3_gate(15 downto 0) => FREQ_METER_GATE(3),
      FREQ_EVENTI_4_gate(15 downto 0) => FREQ_METER_GATE(4),
      FREQ_EVENTI_5_gate(15 downto 0) => FREQ_METER_GATE(5),
      FREQ_EVENTI_6_gate(15 downto 0) => FREQ_METER_GATE(6),
      FREQ_TRG(15 downto 0) => FREQ_ABS_TRG,
      FREQ_PPS_TRG(15 downto 0) => FREQ_METER_TRG,
      Dead_Time(31 downto 0) => Dead_Time(31 downto 0),
      Fifo_HF => Fifo_HFull_int,
      COUNTER200M(27 downto 0) => COUNTER200M(27 downto 0),
      locked => '0',
      PSDONE => PSDONE,
      CLK_failed => clk_failed,
      OVC_CH(6 downto 0) => OVC_CH(6 downto 0), --Dubbio
      CALIBRAZIONE => calibrazione,
      CLK_SEL_out => CLK_SEL_out,
      ENERGY_MAX(10 downto 0) => massimo,
      RITARDO(7 downto 0) => set_ritardo,
      RC_EvSecEn => RC_EvSecEn,



--     IIC_0_scl_io => I2C_SCL,
--     IIC_0_sda_io => I2C_SDA,


  





	  trg_mux => trg_mux,
	  trg_edge_mux => trg_edge_mux,



      UART1_TX => TX_OUT ,
      UART1_RX => RX_IN_ps,
      PWR_EN_0(6 downto 0) => PWR_EN_0(6 downto 0),

      
      CLK_MAIN200 => CLK_OUT(0),
      
      
      --Gate trigger and pulser
      EN_GATE => en_gate,
      trg_choice => trg_choice,
      Window => window,
      Delay => delay,
      
      
      boot_enable => BOOT,
      Acq_enable => acq_enable,
      Rate_enable => rate_enable,
      multi_trg => multi_trg,
      flush_tlast => flush_tlast,
      check_flush => check_flush,
      
      --s_axis_aresetn_0 => s_axis_aresetn_0,
      ext_reset_in_0 => ext_reset_in_0,
      
      UART_WR_RX => uart_txd_out  , --UART_LB, --uart_txd_out,
      UART_WR_TX => uart_rxd_in, --UART_LB, --uart_rxd_in,
      
      M05_CLK_WR => s00_axi_aclk_out,
      M05_ARESETN_WR => rst_sys_62m5_n_out,
      
      M05_AXI_WR_awaddr  => s00_axi_awaddr,
      M05_AXI_WR_awprot => open,
      M05_AXI_WR_awvalid(0) => s00_axi_awvalid,
      M05_AXI_WR_awready(0) => s00_axi_awready,
      M05_AXI_WR_wdata => s00_axi_wdata,
      M05_AXI_WR_wstrb => open, --s00_axi_wstrb,
      M05_AXI_WR_wvalid(0)  => s00_axi_wvalid,
      M05_AXI_WR_wready(0) => s00_axi_wready,
      M05_AXI_WR_bresp => s00_axi_bresp,
      M05_AXI_WR_bvalid(0) => s00_axi_bvalid,
      M05_AXI_WR_bready(0) => s00_axi_bready,
      M05_AXI_WR_araddr => s00_axi_araddr,
      M05_AXI_WR_arprot => open,
      M05_AXI_WR_arvalid(0) => s00_axi_arvalid,
      M05_AXI_WR_arready(0) => s00_axi_arready,
      M05_AXI_WR_rdata => s00_axi_rdata,
      M05_AXI_WR_rresp => s00_axi_rresp,
      M05_AXI_WR_rvalid(0) => s00_axi_rvalid,
      M05_AXI_WR_rready(0) => s00_axi_rready,
      
      
      M_AXIS_AXIS_TO_WBS_tdata => M_AXIS_AXIS_TO_WBS_tdata,
      M_AXIS_AXIS_TO_WBS_tkeep => open, --M_AXIS_AXIS_TO_WBS_tkeep,
	  M_AXIS_AXIS_TO_WBS_tlast => M_AXIS_AXIS_TO_WBS_tlast,
	  M_AXIS_AXIS_TO_WBS_tready => M_AXIS_AXIS_TO_WBS_tready,
	  M_AXIS_AXIS_TO_WBS_tvalid => M_AXIS_AXIS_TO_WBS_tvalid,
		
		
	  S_AXIS_WBS_TO_AXIS_tdata => S_AXIS_WBS_TO_AXIS_tdata,
	  S_AXIS_WBS_TO_AXIS_tkeep => "1111", --S_AXIS_WBS_TO_AXIS_tkeep,
	  S_AXIS_WBS_TO_AXIS_tlast => S_AXIS_WBS_TO_AXIS_tlast,
	  S_AXIS_WBS_TO_AXIS_tready => S_AXIS_WBS_TO_AXIS_tready,
	  S_AXIS_WBS_TO_AXIS_tvalid => S_AXIS_WBS_TO_AXIS_tvalid,
	  
	  
	  FIFO_AXI_RSTN => s_axis_aresetn_0
               
    );

IOBUF_inst_eeprom_scl_wr : IOBUF
        port map (
            I  => eeprom_scl_out,   -- Input verso il pin
            O  => eeprom_scl_in,    -- Output dal pin
            IO => EEPROM_SCL,     -- Pin fisico
            T  => eeprom_scl_tri  -- T=1 → alta impedenza
        );   
        
IOBUF_inst_eeprom_sda_wr : IOBUF
        port map (
            I  => eeprom_sda_out,   -- Input verso il pin
            O  => eeprom_sda_in,    -- Output dal pin
            IO => EEPROM_SDATA,     -- Pin fisico
            T  => eeprom_sda_tri  -- T=1 → alta impedenza
        ); 

IOBUF_inst_sfp_scl_wr : IOBUF
        port map (
            I  => sfp_scl_out,   -- Input verso il pin
            O  => sfp_scl_in,    -- Output dal pin
            IO => SFP_WR_SCL,     -- Pin fisico
            T  => sfp_scl_tri  -- T=1 → alta impedenza
        );
        
        
IOBUF_inst_sfp_sda_wr : IOBUF
        port map (
            I  => sfp_sda_out,   -- Input verso il pin
            O  => sfp_sda_in,    -- Output dal pin
            IO => SFP_WR_SDA,     -- Pin fisico
            T  => sfp_sda_tri  -- T=1 → alta impedenza
        );



	clk_20m_vcxo  <=  CLK20_VCXO; 
				   
	clk_125m_pllref_p <= PLL125_REF_P;
	clk_125m_pllref_n <= PLL125_REF_N;   
	clk_125m_gtp_p <= GTX125_REF_P;  
	clk_125m_gtp_n <= GTX125_REF_N;   
				   
	PLLDAC_SCLK  <= plldac_sclk_out;
	PLLDAC_DIN   <= plldac_din_out;
	PLL25DAC_CS   <= pll25dac_cs_n_out; 
	PLL20DAC_CS   <= pll20dac_cs_n_out; 
				   
	SFP_TX_P    <= sfp_tx_p_out;   
	SFP_TX_N    <= sfp_tx_n_out;   
	sfp_rx_p_in    <= SFP_RX_P;
	sfp_rx_n_in    <= SFP_RX_N;
	SFP_RATE_SELECT <= sfp_rate_select_out;
	sfp_tx_fault_in <= SFP_TX_FAULT;   
	SFP_TX_DISABLE  <= sfp_tx_disable_out;
	sfp_los_in <= SFP_LOS;        
	sfp_det_in <= SFP_DET;       
    
    
	
--===================================================================================
-- AXI Ethernet 1000BASE-X shared logic (PLL0 of the WR GTPE2_COMMON, PLLE2 user clocks)
--===================================================================================
eth_reset <= not peripheral_aresetn(0);

eth_gtp_support_i: entity work.eth_gtp_support
  generic map (
    g_stable_clk_period_ns => 5)        -- CLK_OUT(0) = CLK_MAIN200
  port map (
    gtrefclk_p_i      => CLK_MGT_clk_p,
    gtrefclk_n_i      => CLK_MGT_clk_n,
    gtrefclk_o        => eth_gtref_clk,
    gtrefclk_bufg_o   => eth_gtref_clk_buf,
    indep_clk_i       => CLK_OUT(0),
    reset_i           => eth_reset,
    txoutclk_i        => eth_txoutclk,
    rxoutclk_i        => eth_rxoutclk,
    mmcm_reset_i      => eth_mmcm_reset,
    pll0_reset_core_i => eth_gt0_pll0reset,
    userclk_o         => eth_userclk,
    userclk2_o        => eth_userclk2,
    rxuserclk_o       => eth_rxuserclk,
    rxuserclk2_o      => eth_rxuserclk2,
    pll_locked_o      => eth_mmcm_locked,
    pma_reset_o       => eth_pma_reset,
    gtp_pll0_ctrl_o   => gtp_pll0_ctrl);

wrc_board_swgo_i: entity work.wrc_board_swgo

    generic map(
    g_simulation                => 0, 
    g_with_external_clock_input => 0, 
    g_aux_clks                  => 0, 
    g_fabric_iface              => "streamers",
    -- parameters configuration when g_fabric_iface = "streamers" (otherwise ignored)
--    g_streamers_op_mode        : t_streamers_op_mode  := TX_AND_RX;
--    g_tx_streamer_params       : t_tx_streamer_params := c_tx_streamer_params_defaut;
--    g_rx_streamer_params       : t_rx_streamer_params := c_rx_streamer_params_defaut;
    -- memory initialisation file for embedded CPU
    g_dpram_initf               => "wrc_last.bram",  
    -- identification (id and ver) of the layout of words in the generic diag interface
    g_diag_id                   => 0,
    g_diag_ver                   => 0,
    
    -- size the generic diag interface
    g_diag_ro_vector_width       => 0,
    g_diag_rw_vector_width       => 0
    )
    
  port map(

    areset_n_i          => '1', --peripheral_aresetn(0),
	areset_edge_n_i		=> '1',
    clk_20m_vcxo_i      => clk_20m_vcxo,
    clk_125m_pllref_p_i => clk_125m_pllref_p,
    clk_125m_pllref_n_i => clk_125m_pllref_n,
    clk_125m_gtp_n_i    => clk_125m_gtp_n,
    clk_125m_gtp_p_i    => clk_125m_gtp_p,
    clk_10m_ext_i       => '0',
    pps_ext_i           => '0',  
    clk_sys_62m5_o      => clk_sys_62m5_out,
    clk_ref_125m_o      => clk_ref_125m_out,
    rst_sys_62m5_n_o    => rst_sys_62m5_n_out,
    rst_ref_125m_n_o    => rst_ref_125m_n_out, 

    plldac_sclk_o       => plldac_sclk_out,
    plldac_din_o        => plldac_din_out,
    pll25dac_cs_n_o     => PLL25DAC_CS,
    pll20dac_cs_n_o     => PLL20DAC_CS,

    sfp_tx_p_o         => sfp_tx_p_out,
    sfp_tx_n_o         => sfp_tx_n_out,
    sfp_rx_p_i         => sfp_rx_p_in,
    sfp_rx_n_i         => sfp_rx_n_in,
    gtp_pll0_ctrl_i    => gtp_pll0_ctrl,
    gtp_common_o       => gtp_common,
    sfp_det_i          => sfp_det_in, 
    sfp_sda_i          => sfp_sda_in, 
    sfp_sda_o          => sfp_sda_out, 
    sfp_sda_t          => sfp_sda_tri, 
    sfp_scl_i          => sfp_scl_in, 
    sfp_scl_o          => sfp_scl_out, 
    sfp_scl_t          => sfp_scl_tri, 
    sfp_rate_select_o  => sfp_rate_select_out,
    sfp_tx_fault_i     => sfp_tx_fault_in,
    sfp_tx_disable_o   => sfp_tx_disable_out,
    sfp_los_i          => sfp_los_in,

    eeprom_sda_i => eeprom_sda_in, --?
    eeprom_sda_o => eeprom_sda_out, --?
    eeprom_sda_t => eeprom_sda_tri, --?
    eeprom_scl_i => eeprom_scl_in, --?
    eeprom_scl_o => eeprom_scl_out, --?
    eeprom_scl_t => eeprom_scl_tri, --?
    
    flash_sclk_o =>	SPI_SCLK	,
    flash_ncs_o  =>	SPI_CS	,
    flash_mosi_o =>	SPI_MOSI  	,
    flash_miso_i => SPI_MISO   	,
    
    

    
    
    wrs_tx_data_i  => wrs_tx_data_i,
    wrs_tx_valid_i => wrs_tx_valid_i,
    wrs_tx_dreq_o  => wrs_tx_dreq_o,
    wrs_tx_last_i  => wrs_tx_last_i,                                       
    wrs_tx_flush_i => wrs_tx_flush_i,
    
    wrs_rx_first_o => wrs_rx_first_o,
    wrs_rx_last_o  => wrs_rx_last_o,
    wrs_rx_data_o  => wrs_rx_data_o,
    wrs_rx_valid_o => wrs_rx_valid_o,
    wrs_rx_dreq_i  => wrs_rx_dreq_i,                                     




    uart_rxd_i => uart_rxd_in, --UART_DBG_TX, --uart_rxd_in, 
    uart_txd_o => uart_txd_out, --UART_DBG_RX, --uart_txd_out, 

    s00_axi_aclk_o  => s00_axi_aclk_out,
    s00_axi_aresetn => peripheral_aresetn(0), --unico segnale messo direttamente
    s00_axi_awaddr  => s00_axi_awaddr,
    s00_axi_awvalid => s00_axi_awvalid,
    s00_axi_awready => s00_axi_awready,
    s00_axi_wdata   => s00_axi_wdata,
    s00_axi_wstrb   => s00_axi_wstrb,
    s00_axi_wvalid  => s00_axi_wvalid,
    s00_axi_wready  => s00_axi_wready,
    s00_axi_bresp   => s00_axi_bresp,
    s00_axi_bvalid  => s00_axi_bvalid,
    s00_axi_bready  => s00_axi_bready,
    s00_axi_araddr  => s00_axi_araddr,
    s00_axi_arvalid => s00_axi_arvalid,
    s00_axi_arready => s00_axi_arready,
    s00_axi_rdata   => s00_axi_rdata,
    s00_axi_rresp   => s00_axi_rresp,
    s00_axi_rvalid  => s00_axi_rvalid,
    s00_axi_rready  => s00_axi_rready,
    s00_axi_rlast   => s00_axi_rlast,
    axi_int_o       => axi_int_o, --dopo interrupt al concat



    aux_diag_i => aux_diag_in,  
    aux_diag_o => aux_diag_out, 

    tm_dac_value_o       => tm_dac_value_out,
    tm_dac_wr_o          => tm_dac_wr_out,
    tm_clk_aux_lock_en_i => tm_clk_aux_lock_en_in,
    tm_clk_aux_locked_o  => tm_clk_aux_locked_out, 

    ---------------------------------------------------------------------------
    -- External Tx Timestamping I/F 
    ---------------------------------------------------------------------------
    tstamps_stb_o       => tstamps_stb_out,
    tstamps_tsval_o     => tstamps_tsval_out,
    tstamps_port_id_o   => tstamps_port_id_out,
    tstamps_frame_id_o  => tstamps_frame_id_out,
    tstamps_incorrect_o => tstamps_incorrect_out,
    tstamps_ack_i       => tstamps_ack_in,

    -----------------------------------------
    -- Timestamp helper signals, used for Absolute Calibration
    -----------------------------------------
    abscal_txts_o       => abscal_txts_out,
    abscal_rxts_o       => abscal_rxts_out,

    ---------------------------------------------------------------------------
    -- Pause Frame Control
    ---------------------------------------------------------------------------
    fc_tx_pause_req_i   => fc_tx_pause_req_in,
    fc_tx_pause_delay_i => fc_tx_pause_delay_in,
    fc_tx_pause_ready_o => fc_tx_pause_ready_out,

    ---------------------------------------------------------------------------
    -- Timecode I/F  
    ---------------------------------------------------------------------------
    tm_link_up_o    => tm_link_up_out,
    tm_time_valid_o => tm_time_valid_out,
    tm_tai_o        => tm_tai_out,
    tm_cycles_o     => tm_cycles_out,

    ---------------------------------------------------------------------------
    -- Buttons, LEDs and PPS output
    ---------------------------------------------------------------------------
    led_act_o  => led_act_out,
    led_link_o => led_link_out,
    -- 1PPS output
    pps_p_o    => pps_p_out,
    pps_led_o  => pps_led_out,
    -- Link ok indication
    link_ok_o  => link_ok_out 
    ); 



inst_wbs_to_axis: entity work.wbstreamers_axis_bridge
	
	port map(
		
		aclk          => s00_axi_aclk_out,
		aresetn       => rst_sys_62m5_n_out,
		
		axi_tvalid    => S_AXIS_WBS_TO_AXIS_tvalid,
		axi_tdata	  => S_AXIS_WBS_TO_AXIS_tdata,
		axi_tlast     => S_AXIS_WBS_TO_AXIS_tlast,
		axi_tready    => S_AXIS_WBS_TO_AXIS_tready,
		
		wrs_rx_data_i  => wrs_rx_data_o,
		wrs_rx_valid_i => wrs_rx_valid_o,
		wrs_rx_first_i => wrs_rx_first_o,
		wrs_rx_last_i  => wrs_rx_last_o,
		wrs_rx_dreq_o  => wrs_rx_dreq_i
	
	
	);
	
	
	
inst_axis_to_wbs: entity work.axis_wbstreamers_bridge

	port map(
	
		aclk        => s00_axi_aclk_out,
		aresetn     => rst_sys_62m5_n_out,
		
		axi_tvalid  => M_AXIS_AXIS_TO_WBS_tvalid,
		axi_tdata   => M_AXIS_AXIS_TO_WBS_tdata,
		axi_tlast   => M_AXIS_AXIS_TO_WBS_tlast,
		axi_tready  => M_AXIS_AXIS_TO_WBS_tready,
		
		wrs_tx_data_o  => wrs_tx_data_i,
		wrs_tx_valid_o => wrs_tx_valid_i,                                        
		wrs_tx_dreq_i  => wrs_tx_dreq_o,
		wrs_tx_last_o  => wrs_tx_last_i,
		wrs_tx_flush_o => wrs_tx_flush_i
	
	
	);
    
--    spi_flash_emulator_inst : entity work.spi_flash_emulator
--	port map (
--		clk      => CLK_OUT(0),     -- clock FPGA
--		rst      => '0',     -- reset
	
--		spi_cs_n => flash_cs_n,  -- chip select dalla WR core
--		spi_sck  => flash_sck,   -- SPI clock
--		spi_mosi => flash_mosi,  -- master out slave in
--		spi_miso => flash_miso   -- master in slave out
--);

--	eeprom_emulator_inst: entity work.eeprom_emulator
	
--	port map(
--		clk_sys => CLK_OUT(0),
--  		RST => '0',
  		
--  		eeprom_scl_t => eeprom_scl_tri,  -- Dal core
--        eeprom_scl_i => open,           -- Non usato
--        eeprom_sda_t => eeprom_sda_tri,  -- Dal core
--        eeprom_sda_i => eeprom_sda_in,  -- Al core
--        eeprom_scl_o => '0',            -- Forzato a 0
--        eeprom_sda_o => '0'             -- Forzato a 0 
	
--	);
    
    
    
    XCLK_25 <= CLK_25MHZ;

    
    Dead_Time(15 downto 0) <= FREQ_METER(19);

    RX_IN_ps <= '1' when (RX_IN or not PWR_EN_0(6 downto 0))=(X"F" & "111") else '0';
    
    
    OBUFGDS_inst : OBUFDS
   port map (
      I 	=> TRG_OUT_GEN,  -- Clock buffer output
      O 	=> REF_CLK_P,  -- Diff_p clock buffer input
      OB => REF_CLK_N -- Diff_n clock buffer input
   );
  
    ---RX_IN_ps <= RX_IN(0);
    
    --RX_IN(0) <= FCLK_CLK_0;
    --TX_OUT <= FCLK_CLK_0;
    
--    sync : entity work.synchronizer
--        port map(
        
--            clk => CLK_OUT(0),
--            rst_in => check_flush,
--            rst_out => check_flush_sync
        
--        );
    
    inst_TRG_EXT : entity work.Trigger_EXT
        port map(
        
            Reset => reset,
            CLK => CLK_OUT(0),
            Trigger_IN => trigger_signal, --EXT_TRG, --EXT_TRG, --trg_in_ext, (il primo è trigger single-ended, il secondo è quello differenziale)
            EN_Ext_TRG => en_gate(0),
            Delay => delay,
            Window => window,
            TRG_Out => trg_out_ext
 
        );
        
        
--      inst_rst_extended : entity work.Trigger_EXT
--        port map(
        
--            Reset => reset,
--            CLK => CLK_OUT(0),
--            Trigger_IN => en_gate(3), 
--            EN_Ext_TRG => en_gate(0),
--            Delay => rst_delay,
--            Window => rst_length,
--            TRG_Out => rst_out_ext
 
--        );
        
        
        inst_gen_flush_tlast : entity work.Trigger_EXT
        port map(
        
            Reset => reset,
            CLK => CLK_OUT(0),
            Trigger_IN => flush_tlast, 
            EN_Ext_TRG => en_gate(0),
            Delay => std_logic_vector(to_unsigned(0, Delay'length)),
            Window => std_logic_vector(to_unsigned(1, Window'length)),
            TRG_Out => flush_fifo_extended
 
        );
        
        
        inst_gen_in_trg_extended : entity work.Trigger_EXT
        port map(
        
            Reset => reset,
            CLK => CLK_OUT(0),
            Trigger_IN => TRG_OUT_GEN, 
            EN_Ext_TRG => en_gate(0),
            Delay => delay,
            Window => window,
            TRG_Out => GEN_IN_TRG_EXT
 
        );
    
    OUT_TRG <= trg_out_ext; --Nuovo
    trg_out_ext_star <= trg_out_ext or (not en_gate(1)); --Nuovo
    trg_out_ext_pulser <= trg_out_ext or (not en_gate(2)); --Nuovo

    
    
    inst_MULTYCHANNEL : entity work.raccolta_canali
    Port MAP (	CLK_OUT 		=> CLK_OUT,
				RESET 		=> reset,
				COUNTER200M => COUNTER200M,
	-- PPS x Canale tempo 1sec			
				PPS 			=> PPS,
				COUNTA_sec 	=> COUNTA_sec,	
	-- Dal RunC ecc.			
				massimo 		=> massimo,
				RITARDO 		=> set_ritardo,
				ch_disable 	=> acq_enable,
				rate_enable 	=> rate_enable,
				calibrazione => calibrazione,
				RC_EvSecEn	=> RC_EvSecEn,
				eventi_freq => FREQ_METER,--open,
				eventi_freq_gate => FREQ_METER_GATE,
				eventi_freq_trg => FREQ_ABS_TRG,
				eventi_freq_trg_pps => FREQ_METER_TRG,	
	-- TO TRG CHANNEL
				ext_trg => trigger_signal,
	-- TO AUTO TRG CHANNEL
				auto_trg => TRG_OUT_GEN,
				num_ch_triggered => num_ch_triggered,
	-- Al CANALE			
				Pulser 		=> PULSER_Out,
				time_p 		=> OUT_TIME_P,
				time_n 		=> OUT_TIME_N,
				miso 			=> ADC_SDATA,
				sclk 			=> ADC_SCL,
				chip_select => CHIP_SELECT_sig,-- CHIP_SELECT,
				gate => trg_out_ext,
				gate_star => trg_out_ext_star,
				gate_pulser => trg_out_ext_pulser,
				gen_trg => gen_in_trg,
				trg_choice_ch => trg_choice,
				
-- To FIFO							
				Fifo_HFull	=> Fifo_HFull_int,
				wr_enable 	=> wr_en_fifo,
				data_out 	=> DATA_event,
				
--FROM CHANNEL

				flag_event_out => FLAG_EV,
				trg_time       => trigger);
	
	
	
	reset_trg_out <= reset when trg_mux = '0' else '1';
	
	TRG_OUT : entity work.trigger_out_generation
	
	generic map(
	   numero_canali => 8
	)
	
	port map (
	
	   clk => CLK_OUT(0),
	   multiplicity => multi_trg,
	   rst => reset_trg_out,
	   trigger_time_ch => trigger,
	   trg_out => TRG_OUT_GEN,
	   num_ch_triggered => num_ch_triggered
	   
	);
	
	
	

	
	
	gen_in_trg <= GEN_IN_TRG_EXT or (not en_gate(1));

    din_to_AXI_le <= din_to_AXI(15 downto 0) & din_to_AXI(31 downto 16);    --conversion to little endian for AXI DMA
    
    
   STARTUPE2_inst : STARTUPE2
   generic map (
      PROG_USR => "FALSE",  -- Activate program event security feature. Requires encrypted bitstreams.
      SIM_CCLK_FREQ => 0.0  -- Set the Configuration Clock Frequency(ns) for simulation.
   )
   port map (
      CFGCLK => open,       -- 1-bit output: Configuration main clock output
      CFGMCLK => open,     -- 1-bit output: Configuration internal oscillator clock output
      EOS => EOS_Reset,             -- 1-bit output: Active high output signal indicating the End Of Startup.
      PREQ => open,           -- 1-bit output: PROGRAM request to fabric output
      CLK => '0',             -- 1-bit input: User start-up clock input
      GSR => '0',             -- 1-bit input: Global Set/Reset input (GSR cannot be used for the port name)
      GTS => '0',             -- 1-bit input: Global 3-state input (GTS cannot be used for the port name)
      KEYCLEARB => '1', -- 1-bit input: Clear AES Decrypter Key input from Battery-Backed RAM (BBRAM)
      PACK => '0',           -- 1-bit input: PROGRAM acknowledge input
      USRCCLKO => '0',   -- 1-bit input: User CCLK input
                              -- For Zynq-7000 devices, this input must be tied to GND
      USRCCLKTS => '1', -- 1-bit input: User CCLK 3-state enable input
                              -- For Zynq-7000 devices, this input must be tied to VCC
      USRDONEO => '1',   -- 1-bit input: User DONE pin output control
      USRDONETS => '1'  -- 1-bit input: User DONE 3-state enable output
   );

    
     RESET_or <= not EOS_Reset;--'0'; --RESET_after_prog;
     ext_reset_in_0 <= EOS_Reset;
     

	Inst_RESET_MODULE: entity work.RESET_MODULE 
	PORT MAP(
		reset_in 		=> RESET_or,--reset_in,--
		reset_out 		=> reset,--
		locked_fasi 	=> LOCKED_fasi,--
		CLK_IN_USB 		=> '0',--
		clk_failed 		=> clk_failed,--
		clk_is_not_wrk => '0'
	);
	
--   IBUFGDS_inst : IBUFGDS
--   generic map (
--      IBUF_LOW_PWR => TRUE) -- Low power (TRUE) vs. performance (FALSE) setting for referenced I/O standards")
--   port map (
--      O 	=> CLK_IN_Cavo,  -- Clock buffer output
--      I 	=> REF_CLK_P,  -- Diff_p clock buffer input
--      IB => REF_CLK_N -- Diff_n clock buffer input
--   );
   
   Inst_CLK_SAFE: entity work.CLK_SAFE  
	PORT MAP(
		Ref_CLK1 				=> CLK_IN_Cavo,
		Ref_CLK2 				=> '0',
		XCLK 					=> XCLK_25, --FCLK_25, --CLK_25MHZ, --Situazione che va riveduta. Di default usa XCLK
		FCLK25M 				=> FCLK_25,
		RESET 					=> RESET_or,
		RunC_CLK_est_int		=> Rc_CLK_est_int,
		RunC_CLK_Automat		=> CLK_SEL_out, -- 1= Quarzo interno 0= Automatico
		RunC_Ref_CLK_OK 		=> RunC_CLK_OK ,
		Runc_Ref_CLK_Perso 	    => Runc_CLK_Lost,
		Runc_Ref_CLK_ritrov 	=> Runc_CLK_Found,
		Runc_ClkSafe_Rflag 	    => Runc_CLK_ResFlg,
		Clock_register          => CLK_Register_int,
		Clock_register_out      => Clock_register_out_int,
		Letto_CLK_res_flag      => Letto_CLK_res_flag_0,
		Mast_CLK25MHz 			=> Mast_CLK25MHz --  CLK a 25MHz MASTER 
	);
------------------------------------------
     CLK_Register_RC  <=   clk_failed & reset & LOCKED_fasi & CLK_Register_int;  -- registro RC di clock
	
	
	multiphase_clock : clk_wiz_1
       port map ( 
      -- Clock out ports  
       clk_out1 => CLK_OUT(0),
       clk_out2 => CLK_OUT(1),
       clk_out3 => CLK_OUT(2),
       clk_out4 => CLK_OUT(3),
       clk_out5 => CLK_OUT(4),
       clk_out6 => CLK_OUT(5),
       clk_out7 => CLK_OUT(6),
      -- Status and control signals                
       reset => RESET_or,
       locked => LOCKED_fasi,
       -- Clock in ports
       CLK_IN1 => Mast_CLK25MHz
     ); 
     
    ODDR_inst : ODDR
   generic map(
      DDR_CLK_EDGE => "OPPOSITE_EDGE", -- "OPPOSITE_EDGE" or "SAME_EDGE" 
      INIT => '0',   -- Initial value for Q port ('1' or '0')
      SRTYPE => "SYNC") -- Reset Type ("ASYNC" or "SYNC")
   port map (
      --Q => CLK_25_OUT,   -- 1-bit DDR output
      C => CLK_OUT(0),    -- 1-bit clock input
      CE => '1',  -- 1-bit clock enable input
      D1 => '1',  -- 1-bit data input (positive edge)
      D2 => '0',  -- 1-bit data input (negative edge)
      R => '0',    -- 1-bit reset input
      S => '0'     -- 1-bit set input
   );
   
   
   reset_sync : process(CLK_OUT(0), en_gate(3))
	begin
		if en_gate(3) = '1' then
			rc_reset_pipe_i <= (others => '1');
	
		elsif rising_edge(CLK_OUT(0)) then
			rc_reset_pipe_i(0) <= '0';
			rc_reset_pipe_i(1) <= rc_reset_pipe_i(0);
		end if;
	end process;
   
   reset_rc <= rc_reset_pipe_i(1);
   --reset_fifo <= rst_out_ext; --reset;--AXI_Reset; --or rst_out_ext;
   --s_axis_aresetn_0 <= peripheral_aresetn(0) and (not rst_out_ext) ;
    --rst_tlast <= peripheral_aresetn(0) and (not rst_out_ext) ;
    
   rst_fifo32 <= reset_rc or (not peripheral_aresetn(0)) or reset;
   s_axis_aresetn_0 <= peripheral_aresetn(0) and (not reset_rc) and (not reset);
   --wr_en_fifo_tlast <= wr_en_fifo or flush_tlast;
   
  
   
      FIFO_DATA_32bit : fifo_generator_0
      PORT MAP (
        clk => CLK_OUT(0),
        rst => rst_fifo32, --reset_fifo ,--peripheral_aresetn(0),
        din => DATA_128bit_sync, --DATA_128bit,--DATA_event_32bits,
        wr_en => wr_en_fifo_tlast, --wr_en_fifo,--FIFO_32_WR_EN_int,
        rd_en => RD_EN_FIFO,--AXI_STR_RXD_0_tready,
        dout => din_to_AXI,
        full => open,
        valid => valid,
        empty => FIFO_Empty_32,
        wr_data_count => wr_data_count(13 downto 0),
        prog_full => Fifo_HFull_int --FIFO_32_HF
      );
      
      RD_EN_FIFO <= AXI_STR_RXD_0_tready and FIFO_nEmpty_32 and valid;
      AXI_Reset <= not peripheral_aresetn(0);
      FIFO_nEmpty_32 <= not FIFO_Empty_32;

    
    GEN_WR_EN : process (CLK_OUT(0), rst_fifo32, wr_en_fifo, flush_tlast, tlast_cnt, check_flush)
    begin
      if (rst_fifo32 = '1') then
    --if (peripheral_aresetn(0) = '0') then
        wr_en_fifo_tlast <= '0';
        check_flush <= '0';
        DATA_128bit_sync <= (others => '0');
    elsif rising_edge(CLK_OUT(0)) then
        DATA_128bit_sync <= DATA_128bit;
        if (flush_tlast = '1' and check_flush = '0') then
            wr_en_fifo_tlast <=  wr_en_fifo or flush_tlast;
            if (tlast_cnt = PKT_SIZE-1) then
                wr_en_fifo_tlast <= wr_en_fifo;
                check_flush <= '1';
        
            end if;
       elsif (flush_tlast = '0' and check_flush = '1') then
           wr_en_fifo_tlast <= wr_en_fifo;
           check_flush <= '0'; 
       else
            wr_en_fifo_tlast <= wr_en_fifo;
        end if;
    end if;
    
    
    end process;
    
      
    GEN_COUNTER : process (CLK_OUT(0),  rst_fifo32, peripheral_aresetn)
    begin
          if (rst_fifo32 = '1') then
        --if  (peripheral_aresetn(0) = '0') then --tentativo modifica per reset
            tlast_cnt	<= 0;									   -- Clear counter
            AXI_STR_RXD_0_tlast_int <= '0';
            --RD_EN_FIFO <= '0';
        elsif rising_edge(CLK_OUT(0)) then
             --read only if both valid and ready
             
             
            
            if (AXI_STR_RXD_0_tready = '1' and FIFO_nEmpty_32 = '1') then
                  -- Set tlast every word number PKT_SIZE-1, ie every PKT_SIZE DWORD written into the fifo
                    
                
                if (tlast_cnt = PKT_SIZE-2) then
                    AXI_STR_RXD_0_tlast_int	  <= '1';
                else
                    AXI_STR_RXD_0_tlast_int     <= '0';									-- 
                end if;
                -- Increment tlast counter when tready is '1'
                if (tlast_cnt = PKT_SIZE-1) then
                    tlast_cnt <= 0;
                else
                      tlast_cnt <= tlast_cnt + 1;
--                    if wr_en_fifo = '1' then
--                        tlast_cnt <= tlast_cnt + 4;
--                    else
--                        tlast_cnt <= tlast_cnt;
--                    end if;

                end if; 
            --AXI_STR_RXD_0_tlast_int <= '1';
            end if;
        end if;
    
    end process;
    
    --NEW DATA FORMAT 96 bit
	DATA_event_96bits <= "11" & '0' & DATA_event(68 downto 64) & DATA_event(95 downto 80) & DATA_event(62 downto 55) & '0' & DATA_event(54 downto 48) & DATA_event(46 downto 34) & DATA_event(26 downto 16) & "10" & "000" & DATA_event(33 downto 32) & DATA_event(29 downto 27) & DATA_event(13 downto 0) & CRC_8bit;
	CRC_8bit <= DATA_event_96bits(95 downto 88) XOR DATA_event_96bits(87 downto 80) XOR DATA_event_96bits(79 downto 72) XOR DATA_event_96bits(71 downto 64) XOR DATA_event_96bits(63 downto 56) XOR DATA_event_96bits(55 downto 48) XOR DATA_event_96bits(47 downto 40) XOR DATA_event_96bits(39 downto 32) XOR DATA_event_96bits(31 downto 24) XOR DATA_event_96bits(23 downto 16) XOR DATA_event_96bits(15 downto 8);
	
	DATA_128bit <= TESTA & DATA_event_96bits & CODA;
	
	
		--===================================================================================
-- 						PPS generator
--===================================================================================

	Inst_pps_module2: entity work.pps_module2  
	PORT MAP(
		CLK_25MHZ 	=> Mast_CLK25MHz,
		CLK_200MHZ 	=> CLK_OUT(0),
		CLK_200MHZ_1 => CLK_OUT(6),
		RESET 		=> RESET,
		PPS_OUT 		=> PPS,
		RunC_TAG_OK => RC_TAG_OK, -- B0 = Tag0, B1 = TagRes
		RunC_Res_FLG => Res_TagFlg,
		Runc_Val_Tag0 => Runc_Val_Tag0,       --latenza 3, quindi valore pi� 3
		CONTA 		=> COUNTER200M,
		COUNTA_sec 	=> COUNTA_sec,
		UnixTime_ARM => UnixTime_ARM,
		FLAG_WR_Unix_Time => FLAG_WR_Unix_Time
	);
	
	PPS_contati <= COUNTA_sec;
	
	--===========================================
--			PULSER
--===========================================
	Inst_Pulser: entity work.Pulser 
	PORT MAP(
		CLK48M 		=> Mast_CLK25MHz,--CLK_OUT(0),
		RESET 		=> RESET,
		Periodo_ms 	=> RC_Puls_1ms,
		PULSER_OUT 	=> PULSER_Out
	);				
			

    ADC_CS <= (CHIP_SELECT_sig(6 downto 0) or BOOT) and CHIP_SELECT_ENABLE(6 downto 0);
    
    --output assignements
    PWR_EN      <=      PWR_EN_0; --Dubbio
    
    IBUFDS_inst : IBUFDS
        generic map (
            DIFF_TERM => FALSE, -- Differential Termination 
            IBUF_LOW_PWR => TRUE, -- Low power (TRUE) vs. performance (FALSE) setting for referenced I/O standards
            IOSTANDARD => "DEFAULT")
        port map (
            O => trg_in_ext_int,--morte, --trg_in_ext,  -- Buffer output
            I => EXT_TRG_P,  -- Diff_p buffer input (connect directly to top-level port)
            IB => EXT_TRG_N -- Diff_n buffer input (connect directly to top-level port)
   );
   
  
    --OBUFGDS_inst : OBUFDS
   --port map (
      --I 	=> CLK_IN_Cavo,  -- Clock buffer output
      --O 	=> EXT_TRG_P,  -- Diff_p clock buffer input
     -- OB => EXT_TRG_N -- Diff_n clock buffer input
  -- );
	
    BUFG_inst : BUFG
    port map (
      O => FCLK125_int, -- 1-bit output: Clock output
      I => FCLK125  -- 1-bit input: Clock input
   );
   
--   contatore: process(FCLK125_int)
--    begin
--    if (rising_edge(FCLK125_int)) then
--        counter_prova <= counter_prova + 1;
--    end if;
--    end process;
    
   --CLK_25MHZ <=  FCLK_25;
  -- CLK_1 <= FCLK_CLK_1;
         
 


end Behavioral;
