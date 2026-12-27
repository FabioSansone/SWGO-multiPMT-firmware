----------------------------------------------------------------------------------
-- Company:     INFN Naples
-- Engineer:    Luigi Lavitola
-- 
-- Create Date: 24.03.2021 12:24:41
-- Design Name: 
-- Module Name: RunControl_AXI - Behavioral
-- Project Name:    MAIN_ACQ_ZYNQ
-- Target Devices: Zc7z014sclg484-2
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
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;


-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity RunControl_AXI is
generic (
		-- Users to add parameters here
		-- Firmware identification, set by Hog at synthesis through the generics of TOP
		FW_VERSION	: std_logic_vector(31 downto 0)	:= (others => '0');
		FW_SHA		: std_logic_vector(31 downto 0)	:= (others => '0');
		FW_DATE		: std_logic_vector(31 downto 0)	:= (others => '0');

		-- User parameters ends
		-- Do not modify the parameters beyond this line

		-- Width of S_AXI data bus
		C_S_AXI_DATA_WIDTH	: integer	:= 32;
		-- Width of S_AXI address bus
		C_S_AXI_ADDR_WIDTH	: integer	:= 8
	);
	port (
		-- Users to add ports here
		RESET_IN            :     in  std_logic;   
		CS_ENABLE           :   out     std_logic_vector(6 downto 0);
        PWR_EN              :   out     std_logic_vector(6 downto 0);
        OVC_CH              :   in     std_logic_vector(6 downto 0);
        CALIBRAZIONE	    :   out  	STD_LOGIC;
	    CLK_SEL_out	        :  out  	STD_LOGIC;
	    Rc_CLK_est_int      :  out		STD_LOGIC;
	    CLK_failed	        :   in  	STD_LOGIC;
		PSDONE			    :    in  	STD_LOGIC;
	    locked			    :     in  	STD_LOGIC;
	    ENERGY_MAX	        :   out  	STD_LOGIC_VECTOR (10 downto 0); --RITARDO ENERGIA
		RITARDO 		    :   out  	STD_LOGIC_VECTOR (7 downto 0); --RITARDO TIME
        PPS_contati 	    :       IN  	STD_LOGIC_VECTOR (31 downto 0); 
        COUNTER200M 	    :       IN  	STD_LOGIC_VECTOR (27 downto 0); 
        UnixTime_ARM 	    :       OUT 	STD_LOGIC_VECTOR (31 downto 0); 
        FLAG_WR_Unix_Time   :   OUT  STD_LOGIC;
        Clock_register      :   in STD_LOGIC_VECTOR(14 downto 0);
        Clock_register_out  :   out STD_LOGIC_VECTOR(3 downto 0);
        RunC_CLK_OK 	    :      in  	STD_LOGIC;
		Runc_CLK_Lost       :      in  	STD_LOGIC; 
		Runc_CLK_Found      :     in  	STD_LOGIC;
		Runc_CLK_ResFlg     :     out STD_LOGIC;
		Letto_CLK_res_flag  :     in  STD_LOGIC;    
		Res_TagFlg	        :      out 	STD_LOGIC;  -- Resetta i flag Tag
		RC_Tag_OK		    :      IN  	STD_LOGIC_VECTOR (2 downto 0); --b0=Tag0OK, b1= TagResOK -- b2 = unic time aligned 
		RC_Puls_1ms	        :     OUT  	STD_LOGIC_VECTOR (13 downto 0); --PULSER
		RC_EvSecEn	        :      out 	STD_LOGIC; -- Abilita l'evento secondi
		Fifo_HF		        :        in		STD_LOGIC;
		Runc_Val_Tag0       :     out 	   STD_LOGIC_VECTOR (15 downto 0); -- Valore Contatore tempo @200Mhz al TAG0
		Dead_Time           :     in       STD_LOGIC_VECTOR (31 downto 0);
		FREQ_EVENTI_0	    :       in      std_logic_vector(15 downto 0);
		FREQ_EVENTI_1	    :       in      std_logic_vector(15 downto 0);
		FREQ_EVENTI_2	    :       in      std_logic_vector(15 downto 0);
		FREQ_EVENTI_3	    :       in      std_logic_vector(15 downto 0);
		FREQ_EVENTI_4	    :       in      std_logic_vector(15 downto 0);
		FREQ_EVENTI_5	    :       in      std_logic_vector(15 downto 0);
		FREQ_EVENTI_6	    :       in      std_logic_vector(15 downto 0);
		FREQ_EVENTI_7	    :       in      std_logic_vector(15 downto 0);
		FREQ_EVENTI_8	    :       in      std_logic_vector(15 downto 0);
		FREQ_EVENTI_9	    :       in      std_logic_vector(15 downto 0);
		FREQ_EVENTI_10	    :       in      std_logic_vector(15 downto 0);
		FREQ_EVENTI_11	    :       in      std_logic_vector(15 downto 0);
		FREQ_EVENTI_12	    :       in      std_logic_vector(15 downto 0);
		FREQ_EVENTI_13	    :       in      std_logic_vector(15 downto 0);
		FREQ_EVENTI_14	    :       in      std_logic_vector(15 downto 0);
		FREQ_EVENTI_15	    :       in      std_logic_vector(15 downto 0);
		FREQ_EVENTI_16	    :       in      std_logic_vector(15 downto 0);
		FREQ_EVENTI_17	    :       in      std_logic_vector(15 downto 0);
		FREQ_EVENTI_18	    :       in      std_logic_vector(15 downto 0);
		FREQ_EVENTI_0_gate	    :       in      std_logic_vector(15 downto 0);
		FREQ_EVENTI_1_gate	    :       in      std_logic_vector(15 downto 0);
		FREQ_EVENTI_2_gate	    :       in      std_logic_vector(15 downto 0);
		FREQ_EVENTI_3_gate	    :       in      std_logic_vector(15 downto 0);
		FREQ_EVENTI_4_gate	    :       in      std_logic_vector(15 downto 0);
		FREQ_EVENTI_5_gate	    :       in      std_logic_vector(15 downto 0);
		FREQ_EVENTI_6_gate	    :       in      std_logic_vector(15 downto 0);
		FREQ_TRG            :       in      std_logic_vector(15 downto 0);
		FREQ_PPS_TRG            :       in      std_logic_vector(15 downto 0);
		FIFO_DATA_COUNT     :       in      std_logic_vector(14 downto 0);    
		EN_GATE             :       out      std_logic_vector(3 downto 0);  --Nuovo
		trg_choice          :       out     std_logic;
		trg_mux				:		out 	std_logic;
		trg_edge_mux		:		out		std_logic;
		Window              :       out     std_logic_vector(31 downto 0); --Nuovo
		Delay               :       out     std_logic_vector(31 downto 0); --Nuovo
		boot_enable         :       out     std_logic_vector(6 downto 0);  --Nuovo
		Acq_enable          :       out     std_logic_vector(8 downto 0); --Nuovo
		Rate_enable			:		out 	std_logic_vector(8 downto 0);
		multi_trg           :       out     std_logic_vector(8 downto 0); -- auto-trigger condition (reg31)
		coinc_window        :       out     std_logic_vector(6 downto 0); -- finestra di coincidenza (cicli da 5 ns, 0 = default)
		flush_tlast         :       out     std_logic;                    --Nuovo
		check_flush         :       in      std_logic;
		sfp_los             :       in      std_logic_vector(1 downto 0); -- RX_LOS: (0) cage 1, (1) cage 2
		-- White Rabbit time, registers 44..47 (already synchronous to S_AXI_ACLK)
		wr_link_up          :       in      std_logic;
		wr_time_valid       :       in      std_logic;
		wr_pps_count        :       in      std_logic_vector(15 downto 0);
		wr_tai              :       in      std_logic_vector(39 downto 0);
		wr_local_cnt        :       in      std_logic_vector(27 downto 0);
		wr_local_sec        :       in      std_logic_vector(31 downto 0);
		-- User ports ends
		
		
		-- Do not modify the ports beyond this line

		-- Global Clock Signal
		S_AXI_ACLK	: in std_logic;
		-- Global Reset Signal. This Signal is Active LOW
		S_AXI_ARESETN	: in std_logic;
		-- Write address (issued by master, accepted by Slave)
		S_AXI_AWADDR	: in std_logic_vector(C_S_AXI_ADDR_WIDTH-1 downto 0);
		-- Write channel Protection type. This signal indicates the
    		-- privilege and security level of the transaction, and whether
    		-- the transaction is a data access or an instruction access.
		S_AXI_AWPROT	: in std_logic_vector(2 downto 0);
		-- Write address valid. This signal indicates that the master signaling
    		-- valid write address and control information.
		S_AXI_AWVALID	: in std_logic;
		-- Write address ready. This signal indicates that the slave is ready
    		-- to accept an address and associated control signals.
		S_AXI_AWREADY	: out std_logic;
		-- Write data (issued by master, acceped by Slave) 
		S_AXI_WDATA	: in std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
		-- Write strobes. This signal indicates which byte lanes hold
    		-- valid data. There is one write strobe bit for each eight
    		-- bits of the write data bus.    
		S_AXI_WSTRB	: in std_logic_vector((C_S_AXI_DATA_WIDTH/8)-1 downto 0);
		-- Write valid. This signal indicates that valid write
    		-- data and strobes are available.
		S_AXI_WVALID	: in std_logic;
		-- Write ready. This signal indicates that the slave
    		-- can accept the write data.
		S_AXI_WREADY	: out std_logic;
		-- Write response. This signal indicates the status
    		-- of the write transaction.
		S_AXI_BRESP	: out std_logic_vector(1 downto 0);
		-- Write response valid. This signal indicates that the channel
    		-- is signaling a valid write response.
		S_AXI_BVALID	: out std_logic;
		-- Response ready. This signal indicates that the master
    		-- can accept a write response.
		S_AXI_BREADY	: in std_logic;
		-- Read address (issued by master, acceped by Slave)
		S_AXI_ARADDR	: in std_logic_vector(C_S_AXI_ADDR_WIDTH-1 downto 0);
		-- Protection type. This signal indicates the privilege
    		-- and security level of the transaction, and whether the
    		-- transaction is a data access or an instruction access.
		S_AXI_ARPROT	: in std_logic_vector(2 downto 0);
		-- Read address valid. This signal indicates that the channel
    		-- is signaling valid read address and control information.
		S_AXI_ARVALID	: in std_logic;
		-- Read address ready. This signal indicates that the slave is
    		-- ready to accept an address and associated control signals.
		S_AXI_ARREADY	: out std_logic;
		-- Read data (issued by slave)
		S_AXI_RDATA	: out std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
		-- Read response. This signal indicates the status of the
    		-- read transfer.
		S_AXI_RRESP	: out std_logic_vector(1 downto 0);
		-- Read valid. This signal indicates that the channel is
    		-- signaling the required read data.
		S_AXI_RVALID	: out std_logic;
		-- Read ready. This signal indicates that the master can
    		-- accept the read data and response information.
		S_AXI_RREADY	: in std_logic
	);
end RunControl_AXI;

architecture Behavioral of RunControl_AXI is
    
    COMPONENT blk_mem_gen_0 
  PORT (
    clka : IN STD_LOGIC;
    wea : IN STD_LOGIC_VECTOR(0 DOWNTO 0);
    addra : IN STD_LOGIC_VECTOR(0 DOWNTO 0);
    dina : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
    douta : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
  );
END COMPONENT;
    
    	-- AXI4LITE signals
	signal axi_awaddr	: std_logic_vector(C_S_AXI_ADDR_WIDTH-1 downto 0);
	signal axi_awready	: std_logic;
	signal axi_wready	: std_logic;
	signal axi_bresp	: std_logic_vector(1 downto 0);
	signal axi_bvalid	: std_logic;
	signal axi_araddr	: std_logic_vector(C_S_AXI_ADDR_WIDTH-1 downto 0);
	signal axi_arready	: std_logic;
	signal axi_rdata	: std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal axi_rresp	: std_logic_vector(1 downto 0);
	signal axi_rvalid	: std_logic;

	-- Example-specific design signals
	-- local parameter for addressing 32 bit / 64 bit C_S_AXI_DATA_WIDTH
	-- ADDR_LSB is used for addressing 32/64 bit registers/memories
	-- ADDR_LSB = 2 for 32 bits (n downto 2)
	-- ADDR_LSB = 3 for 64 bits (n downto 3)
	constant ADDR_LSB  : integer := (C_S_AXI_DATA_WIDTH/32)+ 1;
	constant OPT_MEM_ADDR_BITS : integer := 5;
	------------------------------------------------
	---- Signals for user logic register space example
	--------------------------------------------------
    signal slv_reg0	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
    signal slv_reg1	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
    signal slv_reg2	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg3	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg4	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg5	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg6	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg7	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg8	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg9	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg10	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg11	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg12	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg13	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg14	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	-- REGISTER 15 (offset 0x3C): enables, system management and control.
	-- Every writable bit resets to 0. Change single bits with a read-modify-write.
	--
	--  Bit    Acc  Signal        Meaning
	--  0      RW   EN_GATE(0)    Free: no longer used (goes to EN_Ext_TRG of Trigger_EXT, which ignores it).
	--  1      RW   EN_GATE(1)    Trigger gate. 0: gate always open, every channel event is accepted (self trigger).
	--                            1: only events inside the trigger window (reg16 Window, reg18 Delay).
	--  2      RW   EN_GATE(2)    Pulser gate. 0: pulser always passes. 1: only inside the external trigger window.
	--  3      RW   EN_GATE(3)    Acquisition reset. 1: keeps the 32-bit event FIFO and the AXI-Stream in reset.
	--                            It is a level, not a pulse: write 1 and then 0.
	--  4      RW   trg_choice    Trigger used by the gate of bit 1. 0: external. 1: auto-trigger (reg31 multiplicity).
	--  5      RW   flush_tlast   1: fills the FIFO up to the end of the current packet (TLAST).
	--                            Keep it at 1 until bit 6 reads 1, then write 0.
	--  6      RO   check_flush   1: flush completed. Goes back to 0 after bit 5 is cleared.
	--  7      RW   trg_mux       External trigger input. 0: differential (EXT_TRG_P/N). 1: single-ended (EXT_TRG).
	--                            1 also keeps the auto-trigger generator in reset: with bit 4 = 1 it must be 0.
	--  8      RW   trg_edge_mux  1: inverts the external trigger, after the selection of bit 7 (both inputs).
	--                            Differential: P and N swapped. Single-ended: active-low pulses.
	--  15..9  RW   coinc_window  Coincidence window of the auto-trigger in 5 ns cycles, 1..127 (5..635 ns).
	--                            0: default of trigger_out_generation (6 cycles, 30 ns).
	--  16     RO   sfp_los(0)    RX_LOS of SFP cage 1 (Ethernet PHY). 1: no optical signal.
	--  17     RO   sfp_los(1)    RX_LOS of SFP cage 2. 1: no optical signal.
	--  31..18 --   free          Read as 0, writes ignored.
	signal slv_reg15	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	-- RX_LOS is asynchronous to S_AXI_ACLK: two flip-flops
	signal sfp_los_meta	:std_logic_vector(1 downto 0) := (others => '1');
	signal sfp_los_sync	:std_logic_vector(1 downto 0) := (others => '1');
	attribute ASYNC_REG : string;
	attribute ASYNC_REG of sfp_los_meta : signal is "TRUE";
	attribute ASYNC_REG of sfp_los_sync : signal is "TRUE";
	signal slv_reg16	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg17	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg18	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg19	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg20	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg21	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg22	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg23	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg24	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg25	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg26	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg27	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg28	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg29	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg30	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	-- REGISTER 31 (offset 0x7C): condition of the auto-trigger (trigger_out_generation.vhd). Reset value 0x0F.
	--  8..7  00 majority: at least as many channels as the ones in bits 6..0
	--        01 exact:    the channels of bits 6..0 and no other
	--        10 atleast:  the channels of bits 6..0, others are accepted
	--  6..0  majority: number of channels, written as ones (4 = 0001111). exact, atleast: channel mask.
	signal slv_reg31	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg32	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg33	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg34	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg35	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg36	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg37	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg38	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg39	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal slv_reg40	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	-- slv_reg41..43, offsets 0xA4..0xAC: firmware identification, read only (writes ignored).
	--  41  FW_VERSION  31..24 major, 23..16 minor, 15..0 patch        0x01020003 = 1.2.3
	--  42  FW_SHA      last commit that changed the project, 7 hex digits
	--  43  FW_DATE     date of that commit, read in hex as DDMMYYYY   0x23122026 = 23/12/2026
	-- Version 0 with SHA /= 0: built with uncommitted changes on top of that commit.
	-- All 0: firmware older than these registers, or not built with Hog.
	--
	-- slv_reg44..47, offsets 0xB0..0xBC: White Rabbit time, read only. Snapshot taken at each PPS
	-- of White Rabbit (WR_time_snapshot.vhd), not at the PPS of the board used for the rates.
	--  44  31..16 number of WR PPS received (wraps), 15..8 TAI seconds bits 39..32, 7..2 zero,
	--      1 WR time valid (live), 0 WR link up (live)
	--  45  TAI seconds bits 31..0, second that starts at that PPS (UTC = TAI - 37 s)
	--  46  27..0 COUNTER200M (reg 7) at that PPS, 5 ns steps
	--  47  seconds of the board (reg 4) at that PPS
	-- To read a coherent set: 44, 45, 46, 47, 44 again; repeat if bits 31..16 changed.
	
	signal PEN_int	    :  STD_LOGIC_VECTOR (31 downto 0);
    signal Res_clk_reg_letto_int    :   std_logic;
    
    signal Flag_WR_UnixTime :   std_logic;
    
    signal COSTANTE : STD_LOGIC_VECTOR(1 downto 0);
    
	signal slv_reg_rden	: std_logic;
	signal slv_reg_wren	: std_logic;
	signal reg_data_out	:std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
	signal byte_index	: integer;
	signal aw_en	: std_logic;
	
	signal Res_TagFlg_int	: std_logic;


begin
	-- I/O Connections assignments

	S_AXI_AWREADY	<= axi_awready;
	S_AXI_WREADY	<= axi_wready;
	S_AXI_BRESP	<= axi_bresp;
	S_AXI_BVALID	<= axi_bvalid;
	S_AXI_ARREADY	<= axi_arready;
	S_AXI_RDATA	<= axi_rdata;
	S_AXI_RRESP	<= axi_rresp;
	S_AXI_RVALID	<= axi_rvalid;
	-- Implement axi_awready generation
	-- axi_awready is asserted for one S_AXI_ACLK clock cycle when both
	-- S_AXI_AWVALID and S_AXI_WVALID are asserted. axi_awready is
	-- de-asserted when reset is low.

	process (S_AXI_ACLK)
	begin
	  if rising_edge(S_AXI_ACLK) then 
	    if S_AXI_ARESETN = '0' then
	      axi_awready <= '0';
	      aw_en <= '1';
	    else
	      if (axi_awready = '0' and S_AXI_AWVALID = '1' and S_AXI_WVALID = '1' and aw_en = '1') then
	        -- slave is ready to accept write address when
	        -- there is a valid write address and write data
	        -- on the write address and data bus. This design 
	        -- expects no outstanding transactions. 
	           axi_awready <= '1';
	           aw_en <= '0';
	        elsif (S_AXI_BREADY = '1' and axi_bvalid = '1') then
	           aw_en <= '1';
	           axi_awready <= '0';
	      else
	        axi_awready <= '0';
	      end if;
	    end if;
	  end if;
	end process;

	-- Implement axi_awaddr latching
	-- This process is used to latch the address when both 
	-- S_AXI_AWVALID and S_AXI_WVALID are valid. 

	process (S_AXI_ACLK)
	begin
	  if rising_edge(S_AXI_ACLK) then 
	    if S_AXI_ARESETN = '0' then
	      axi_awaddr <= (others => '0');
	    else
	      if (axi_awready = '0' and S_AXI_AWVALID = '1' and S_AXI_WVALID = '1' and aw_en = '1') then
	        -- Write Address latching
	        axi_awaddr <= S_AXI_AWADDR;
	      end if;
	    end if;
	  end if;                   
	end process; 

	-- Implement axi_wready generation
	-- axi_wready is asserted for one S_AXI_ACLK clock cycle when both
	-- S_AXI_AWVALID and S_AXI_WVALID are asserted. axi_wready is 
	-- de-asserted when reset is low. 
    --
    
	process (S_AXI_ACLK)
	begin
	  if rising_edge(S_AXI_ACLK) then 
	    if S_AXI_ARESETN = '0' then
	      axi_wready <= '0';
	    else
	      if (axi_wready = '0' and S_AXI_WVALID = '1' and S_AXI_AWVALID = '1' and aw_en = '1') then
	          -- slave is ready to accept write data when 
	          -- there is a valid write address and write data
	          -- on the write address and data bus. This design 
	          -- expects no outstanding transactions.           
	          axi_wready <= '1';
	      else
	        axi_wready <= '0';
	      end if;
	    end if;
	  end if;
	end process; 

	-- Implement memory mapped register select and write logic generation
	-- The write data is accepted and written to memory mapped registers when
	-- axi_awready, S_AXI_WVALID, axi_wready and S_AXI_WVALID are asserted. Write strobes are used to
	-- select byte enables of slave registers while writing.
	-- These registers are cleared when reset (active low) is applied.
	-- Slave register write enable is asserted when valid address and data are available
	-- and the slave is ready to accept the write address and write data.
	slv_reg_wren <= axi_wready and S_AXI_WVALID and axi_awready and S_AXI_AWVALID ;


    -- insert mux for write and read registers
    process (S_AXI_ACLK)
	variable loc_addr :std_logic_vector(OPT_MEM_ADDR_BITS downto 0); 
	begin
	  if rising_edge(S_AXI_ACLK) then 
	    if S_AXI_ARESETN = '0' then
	      slv_reg0 <= (others => '0');         
	      slv_reg1 <= (others => '0');         
	      --slv_reg2 <= (others => '0');
	      slv_reg3(10 downto 9) <= "10";       
	      slv_reg3(7 downto 6) <= "10";
	      --slv_reg4 <= (others => '0');
	      slv_reg5 <= (others => '0');        
	      slv_reg6 <= (others => '0');
	      --slv_reg7 <= (others => '0');
	      slv_reg8 <=  X"00000002";  
	      slv_reg9 <= (others => '0');
	      slv_reg10 <= X"000000" & "00011000";  
	      slv_reg11 <= x"000000f0";             
	      slv_reg12 <= (others => '0');
	      
	      --slv_reg14 <= (others => '0');
	      slv_reg15(5 downto 0) <= (others => '0');
	      --BIT 6 E BIT 17..16 SONO DI LETTURA 
	      slv_reg15(15 downto 7) <= (others => '0');
	      slv_reg16 <= (others => '0');
	      slv_reg17 <= (others => '0');
	      slv_reg18 <= (others => '0');
	      slv_reg19 <= (others => '0');
	      slv_reg31 <= (others => '0');
	      slv_reg31(7 downto 0) <= "00001111";
	      slv_reg39 <= (others => '0');
	   
	      
      else
	      loc_addr := axi_awaddr(ADDR_LSB + OPT_MEM_ADDR_BITS downto ADDR_LSB);
	      if (slv_reg_wren = '1') then
	        case loc_addr is
	          when b"000000" =>
	              slv_reg0 <= S_AXI_WDATA;
	          when b"000001" =>
	              slv_reg1 <= S_AXI_WDATA;
--	          when b"000010" =>
--	              slv_reg2 <= S_AXI_WDATA;
	          when b"000011" =>
	              slv_reg3(10 downto 9) <= S_AXI_WDATA(10 downto 9); 
	              slv_reg3(7 downto 6) <= S_AXI_WDATA(7 downto 6);    
	          --when b"000100" =>
	            --  slv_reg4 <= S_AXI_WDATA;
	          when b"000101" =>
	              slv_reg5 <= S_AXI_WDATA;  
	              Flag_WR_UnixTime <= '1';  
	          when b"000110" =>
	              slv_reg6 <= S_AXI_WDATA;    
--	          when b"000111" =>
--	              slv_reg7 <= S_AXI_WDATA;    
	          when b"001000" =>
	              slv_reg8 <= S_AXI_WDATA;    
	          when b"001001" =>
	              slv_reg9 <= S_AXI_WDATA;    
	          when b"001010" =>
	              slv_reg10 <= S_AXI_WDATA;  --ENERGY_MAX
	          when b"001011" =>
	              slv_reg11 <= S_AXI_WDATA;  
	          when b"001100" =>
	              slv_reg12 <= S_AXI_WDATA;
	          
--	          when b"001110" =>
--	              slv_reg14 <= S_AXI_WDATA;
	          when b"001111" =>
	              slv_reg15(5 downto 0) <= S_AXI_WDATA(5 downto 0);
	              slv_reg15(15 downto 7) <= S_AXI_WDATA(15 downto 7);
	          when b"010000" =>
	              slv_reg16 <= S_AXI_WDATA;  
	          when b"010001" =>
	              slv_reg17(6 downto 0) <= S_AXI_WDATA(6 downto 0);   
	          when b"010010" =>
	               slv_reg18 <= S_AXI_WDATA; 
	          when b"010011" =>
	               slv_reg19(8 downto 0) <= S_AXI_WDATA(8 downto 0); 
	          when b"011111" =>
	               slv_reg31(8 downto 0) <= S_AXI_WDATA(8 downto 0); 
	          when b"100111" => 
				   slv_reg39(8 downto 0) <= S_AXI_WDATA(8 downto 0); 
              when others =>
                NULL;
	          	        end case;
	      end if;
	    end if;
	    
	    
	  end if;                   
	end process; 
	
	
		-- Implement write response logic generation
	-- The write response and response valid signals are asserted by the slave 
	-- when axi_wready, S_AXI_WVALID, axi_wready and S_AXI_WVALID are asserted.  
	-- This marks the acceptance of address and indicates the status of 
	-- write transaction.

	process (S_AXI_ACLK)
	begin
	  if rising_edge(S_AXI_ACLK) then 
	    if S_AXI_ARESETN = '0' then
	      axi_bvalid  <= '0';
	      axi_bresp   <= "00"; --need to work more on the responses
	    else
	      if (axi_awready = '1' and S_AXI_AWVALID = '1' and axi_wready = '1' and S_AXI_WVALID = '1' and axi_bvalid = '0'  ) then
	        axi_bvalid <= '1';
	        axi_bresp  <= "00"; 
	      elsif (S_AXI_BREADY = '1' and axi_bvalid = '1') then   --check if bready is asserted while bvalid is high)
	        axi_bvalid <= '0';                                 -- (there is a possibility that bready is always asserted high)
	      end if;
	    end if;
	  end if;                   
	end process; 
	
		-- Implement axi_arready generation
	-- axi_arready is asserted for one S_AXI_ACLK clock cycle when
	-- S_AXI_ARVALID is asserted. axi_awready is 
	-- de-asserted when reset (active low) is asserted. 
	-- The read address is also latched when S_AXI_ARVALID is 
	-- asserted. axi_araddr is reset to zero on reset assertion.

	process (S_AXI_ACLK)
	begin
	  if rising_edge(S_AXI_ACLK) then 
	    if S_AXI_ARESETN = '0' then
	      axi_arready <= '0';
	      axi_araddr  <= (others => '1');
	    else
	      if (axi_arready = '0' and S_AXI_ARVALID = '1') then
	        -- indicates that the slave has accepted the valid read address
	        axi_arready <= '1';
	        -- Read Address latching 
	        axi_araddr  <= S_AXI_ARADDR;           
	      else
	        axi_arready <= '0';
	      end if;
	    end if;
	  end if;                   
	end process; 
	
	-- Implement axi_arvalid generation
	-- axi_rvalid is asserted for one S_AXI_ACLK clock cycle when both 
	-- S_AXI_ARVALID and axi_arready are asserted. The slave registers 
	-- data are available on the axi_rdata bus at this instance. The 
	-- assertion of axi_rvalid marks the validity of read data on the 
	-- bus and axi_rresp indicates the status of read transaction.axi_rvalid 
	-- is deasserted on reset (active low). axi_rresp and axi_rdata are 
	-- cleared to zero on reset (active low).  
	process (S_AXI_ACLK)
	begin
	  if rising_edge(S_AXI_ACLK) then
	    if S_AXI_ARESETN = '0' then
	      axi_rvalid <= '0';
	      axi_rresp  <= "00";
	    else
	      if (axi_arready = '1' and S_AXI_ARVALID = '1' and axi_rvalid = '0') then
	        -- Valid read data is available at the read data bus
	        axi_rvalid <= '1';
	        axi_rresp  <= "00"; -- 'OKAY' response
	      elsif (axi_rvalid = '1' and S_AXI_RREADY = '1') then
	        -- Read data is accepted by the master
	        axi_rvalid <= '0';
	      end if;            
	    end if;
	  end if;
	end process;

	-- Implement memory mapped register select and read logic generation
	-- Slave register read enable is asserted when valid address is available
	-- and the slave is ready to accept the read address.
	slv_reg_rden <= axi_arready and S_AXI_ARVALID and (not axi_rvalid) ;

	process (axi_araddr, S_AXI_ARESETN, slv_reg_rden, slv_reg0,slv_reg1, slv_reg2, slv_reg3)
	variable loc_addr :std_logic_vector(OPT_MEM_ADDR_BITS downto 0);
	begin
	    -- Address decoding for reading registers
	    loc_addr := axi_araddr(ADDR_LSB + OPT_MEM_ADDR_BITS downto ADDR_LSB);
	    case loc_addr is
	           when b"000000" =>
	               reg_data_out <= slv_reg0;          
	           when b"000001" =>
	               reg_data_out <= slv_reg1;          
	           when b"000010" =>
	               reg_data_out <= slv_reg2;          
	          when b"000011" =>
	               reg_data_out <= slv_reg3;          
	              
	          when b"000100" =>
	               reg_data_out <= slv_reg4;          
	          when b"000101" =>
	               reg_data_out <= slv_reg5;          
	          when b"000110" =>
	               reg_data_out <= slv_reg6;          
	          when b"000111" =>
	               reg_data_out <= slv_reg7;
	          when b"001000" =>
	               reg_data_out <= slv_reg8;
	          when b"001001" =>
	               reg_data_out <= slv_reg9;
	          when b"001010" =>
	               reg_data_out <= slv_reg10;      
	          when b"001011" =>
	               reg_data_out <= slv_reg11;      
	          when b"001100" =>
	               reg_data_out <= slv_reg12;      
	          when b"001101" =>
	               reg_data_out <= slv_reg13;      
	          when b"001110" =>
	               reg_data_out <= slv_reg14;      
	          when b"001111" =>
	               reg_data_out <= slv_reg15;
	          when b"010000" =>
	               reg_data_out <= slv_reg16;
	          when b"010001" =>
	               reg_data_out <= slv_reg17;
              when b"010010" =>
	               reg_data_out <= slv_reg18;
	          when b"010011" =>
	               reg_data_out <= slv_reg19;
	    
	          when b"010100" =>
	               reg_data_out <= slv_reg20;
              when b"010101" =>
	               reg_data_out <= slv_reg21;
	          when b"010110" =>
	               reg_data_out <= slv_reg22;
	          when b"010111" =>
	               reg_data_out <= slv_reg23;
	          when b"011000" =>
	               reg_data_out <= slv_reg24;
	          when b"011001" =>
	               reg_data_out <= slv_reg25;
              when b"011010" =>
	               reg_data_out <= slv_reg26;
	          when b"011011" =>
	               reg_data_out <= slv_reg27;
	          when b"011100" =>
	               reg_data_out <= slv_reg28;
	          when b"011101" =>
	               reg_data_out <= slv_reg29;
	          when b"011110" =>
	               reg_data_out <= slv_reg30;
              when b"011111" =>
	               reg_data_out <= slv_reg31;
	          when b"100000" =>
	               reg_data_out <= slv_reg32;
	          when b"100001" =>
	               reg_data_out <= slv_reg33;
	          when b"100010" =>
	               reg_data_out <= slv_reg34;
	          when b"100011" =>
	               reg_data_out <= slv_reg35;
	          when b"100100" =>
	               reg_data_out <= slv_reg36;
	          when b"100101" =>
	               reg_data_out <= slv_reg37;
	          when b"100110" =>
	               reg_data_out <= slv_reg38;
	       
	          when b"100111" =>
	               reg_data_out <= slv_reg39;
	          when b"101000" =>
	               reg_data_out <= slv_reg40;
	          when b"101001" =>
	               reg_data_out <= FW_VERSION;
	          when b"101010" =>
	               reg_data_out <= FW_SHA;
	          when b"101011" =>
	               reg_data_out <= FW_DATE;
	          when b"101100" =>
	               reg_data_out <= wr_pps_count & wr_tai(39 downto 32) & "000000" & wr_time_valid & wr_link_up;
	          when b"101101" =>
	               reg_data_out <= wr_tai(31 downto 0);
	          when b"101110" =>
	               reg_data_out <= x"0" & wr_local_cnt;
	          when b"101111" =>
	               reg_data_out <= wr_local_sec;
	          
	      when others =>
	        reg_data_out  <= (others => '0');
	    end case;
	end process; 
    
    
    	-- Output register or memory read data
	process( S_AXI_ACLK ) is
	variable loc_addr :std_logic_vector(OPT_MEM_ADDR_BITS downto 0);
	begin
	   loc_addr := axi_araddr(ADDR_LSB + OPT_MEM_ADDR_BITS downto ADDR_LSB);
	  
	  if (rising_edge (S_AXI_ACLK)) then
	    if ( S_AXI_ARESETN = '0' ) then
	      axi_rdata  <= (others => '0');
	    else
	      if (slv_reg_rden = '1') then
	        -- When there is a valid read address (S_AXI_ARVALID) with 
	        -- acceptance of read address by the slave (axi_arready), 
	        -- output the read dada 
	        -- Read address mux
	          axi_rdata <= reg_data_out;     -- register read data
	      end if;  
	      

	      if  (slv_reg_rden = '1' and loc_addr = b"000011" ) then
	       --so something
	      end if;

	    end if;
	  end if;
	end process;
	
--    -- Funz Power Protection
--    process( S_AXI_ACLK ) is
--	begin
--	  if (rising_edge (S_AXI_ACLK)) then
--	    for I in 0 to 18 loop
--				if (OVC_CH(I)= '0') then
--					 PEN_int(I) <= '0';
--				end if;
--			end loop;

--	  end if;
--	end process;

--COSTANTE <= "10";
--    RAM_PWR_EN : blk_mem_gen_0
--    PORT MAP (
--        clka => S_AXI_ACLK,
--        wea => COSTANTE(1 downto 1),
--        addra => COSTANTE(0 downto 0),
--        dina => slv_reg1,
--        douta => PEN_int
--  );
	    
    process( S_AXI_ACLK ) is
	begin
	  if (rising_edge (S_AXI_ACLK)) then
--	       PWR_EN <= PEN_int(6 downto 0);
	       PWR_EN <= slv_reg1(6 downto 0);
	  end if;
	  
	end process;

      --output
    CS_ENABLE <= slv_reg0(6 downto 0);
    --PWR_EN <= slv_reg1(18 downto 0);
    
    ENERGY_MAX <= slv_reg10(10 downto 0);
    RITARDO <=  slv_reg11(7 downto 0);
    RC_Puls_1ms <=  slv_reg12(13 downto 0);
    RC_EvSecEn  <=  slv_reg6(0);
    CALIBRAZIONE  <=  slv_reg6(1);
    
    UnixTime_ARM    <= slv_reg5;
    FLAG_WR_Unix_Time <= Flag_WR_UnixTime;
    Runc_Val_Tag0 <= slv_reg8(15 downto 0);
    --input
    slv_reg2(6 downto 0) <= OVC_CH;
    --slv_reg7(0) <= Fifo_HF;
    slv_reg3(15) <= RC_Tag_OK(0);
    slv_reg3(16) <= RC_Tag_OK(2);
    slv_reg3(17) <= RC_Tag_OK(1);
    slv_reg3(14 downto 11) <= Clock_register(14 downto 11);
    slv_reg3(8) <= Clock_register(8);
    slv_reg3(5 downto 0) <= Clock_register(5 downto 0);
    Clock_register_out <= slv_reg3(10 downto 9) & slv_reg3(7 downto 6);
    
    slv_reg4 <= PPS_contati;
    slv_reg7(27 downto 0) <= COUNTER200M;
    
    slv_reg13 <=Dead_Time;  --tempo morto
    
    
    slv_reg14(14 downto 0) <=FIFO_DATA_COUNT;
    
    Res_TagFlg <= Res_TagFlg_int;
    
    --Gating signal
    EN_GATE <= slv_reg15(3 downto 0); --Nuovo
    trg_choice <= slv_reg15(4);
    flush_tlast <= slv_reg15(5);
    trg_mux <= slv_reg15(7);
    trg_edge_mux <= slv_reg15(8);
    slv_reg15(6) <= check_flush;
    slv_reg15(17 downto 16) <= sfp_los_sync;
    slv_reg15(C_S_AXI_DATA_WIDTH-1 downto 18) <= (others => '0');
    
    sfp_los_sync_proc : process (S_AXI_ACLK)
    begin
      if rising_edge(S_AXI_ACLK) then
        sfp_los_meta <= sfp_los;
        sfp_los_sync <= sfp_los_meta;
      end if;
    end process;
    
    Window <= slv_reg16;
    boot_enable <= slv_reg17(6 downto 0);
    Delay <= slv_reg18;
    Acq_enable <= slv_reg19(8 downto 0);
    Rate_enable <= slv_reg39(8 downto 0);
    
    --FREQUENCY METER FROM REG 0x14 (20) to 0x27 (38)
    
    slv_reg20(15 downto 0) <=FREQ_EVENTI_0;
    slv_reg21(15 downto 0) <=FREQ_EVENTI_1;
    slv_reg22(15 downto 0) <=FREQ_EVENTI_2;
    slv_reg23(15 downto 0) <=FREQ_EVENTI_3;
    slv_reg24(15 downto 0) <=FREQ_EVENTI_4;
    slv_reg25(15 downto 0) <=FREQ_EVENTI_5;
    slv_reg26(15 downto 0) <=FREQ_EVENTI_6;
    slv_reg27(15 downto 0) <=FREQ_EVENTI_7;
    slv_reg28(15 downto 0) <=FREQ_EVENTI_8;
    slv_reg29(15 downto 0) <=FREQ_EVENTI_9;
    slv_reg30(15 downto 0) <=FREQ_PPS_TRG;
    
    multi_trg <= slv_reg31(8 downto 0);
    coinc_window <= slv_reg15(15 downto 9);
    slv_reg32(15 downto 0) <=FREQ_EVENTI_0_gate;
    slv_reg33(15 downto 0) <=FREQ_EVENTI_1_gate;
    slv_reg34(15 downto 0) <=FREQ_EVENTI_2_gate;
    slv_reg35(15 downto 0) <=FREQ_EVENTI_3_gate;
    slv_reg36(15 downto 0) <=FREQ_EVENTI_4_gate;
    slv_reg37(15 downto 0) <=FREQ_EVENTI_5_gate;
    slv_reg38(15 downto 0) <=FREQ_EVENTI_6_gate;
    
    slv_reg40(15 downto 0) <=FREQ_TRG;

    
    end Behavioral;

