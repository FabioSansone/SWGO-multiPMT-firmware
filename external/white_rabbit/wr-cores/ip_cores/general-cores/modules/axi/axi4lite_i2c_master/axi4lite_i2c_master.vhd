-------------------------------------------------------------------------------
-- Title      : AXI4-Lite I2C Controller
-- Project    : General Cores
-------------------------------------------------------------------------------
-- File       : axi4lite_i2c_master.vhd
-- Author     : pieter  <pvantrap@cern.ch>
-- Company    : CERN
-- Standard   : VHDL'93
-------------------------------------------------------------------------------
-- Description: This IIC Controller is a combination of the gc
-- xwb_i2c_master and xwb_axi4lite_bridge. Though nowadays the term
-- 'controller' is preferred over 'master', the latter is kept for
-- filenames and entity to keep compatibility with existing files.
-------------------------------------------------------------------------------
-- Copyright (c) 2025 CERN
-------------------------------------------------------------------------------
-- GNU LESSER GENERAL PUBLIC LICENSE
-------------------------------------------------------------------------------
-- This source file is free software; you can redistribute it and/or modify it
-- under the terms of the GNU Lesser General Public License as published by the
-- Free Software Foundation; either version 2.1 of the License, or (at your
-- option) any later version. This source is distributed in the hope that it
-- will be useful, but WITHOUT ANY WARRANTY; without even the implied warranty
-- of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
-- See the GNU Lesser General Public License for more details. You should have
-- received a copy of the GNU Lesser General Public License along with this
-- source; if not, download it from http://www.gnu.org/licenses/lgpl-2.1.html
-------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity axi4lite_i2c_master is
  generic (
    C_S_AXI_DATA_WIDTH : integer := 32;
    -- 6 i2c_master_top registers thus memsize 32 bytes
    C_S_AXI_ADDR_WIDTH : integer := 5
    );
  port (
    -- AXI4-Lite bus
    -- not using records to allow easy integration in a Vivado BD
    s_axi_aclk    : in  std_logic;
    s_axi_aresetn : in  std_logic;
    s_axi_awaddr  : in  std_logic_vector(C_S_AXI_ADDR_WIDTH-1 downto 0);
    s_axi_awprot  : in  std_logic_vector(2 downto 0);
    s_axi_awvalid : in  std_logic;
    s_axi_awready : out std_logic;
    s_axi_wdata   : in  std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
    s_axi_wstrb   : in  std_logic_vector((C_S_AXI_DATA_WIDTH/8)-1 downto 0);
    s_axi_wvalid  : in  std_logic;
    s_axi_wready  : out std_logic;
    s_axi_bresp   : out std_logic_vector(1 downto 0);
    s_axi_bvalid  : out std_logic;
    s_axi_bready  : in  std_logic;
    s_axi_araddr  : in  std_logic_vector(C_S_AXI_ADDR_WIDTH-1 downto 0);
    s_axi_arprot  : in  std_logic_vector(2 downto 0);
    s_axi_arvalid : in  std_logic;
    s_axi_arready : out std_logic;
    s_axi_rdata   : out std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
    s_axi_rresp   : out std_logic_vector(1 downto 0);
    s_axi_rvalid  : out std_logic;
    s_axi_rready  : in  std_logic;
    -- i2c and misc ports
    i2c_scl_i     : in  std_logic;
    i2c_scl_o     : out std_logic;
    i2c_scl_t     : out std_logic;
    i2c_sda_i     : in  std_logic;
    i2c_sda_o     : out std_logic;
    i2c_sda_t     : out std_logic;
    irq_o         : out std_logic
    );
end axi4lite_i2c_master;

architecture behav of axi4lite_i2c_master is
  -- number of i2c interfaces, mux is not supported for now, 
  -- hence this is a constant instead of a generic
  constant g_num_interfaces    : integer := 1; 
  -- registers
  signal prer : unsigned(15 downto 0)        := (others => '1');         -- clock prescale register
  signal ctr  : std_logic_vector(7 downto 0) := (others => '0');  -- control register
  signal txr  : std_logic_vector(7 downto 0) := (others => '0');  -- transmit register
  signal rxr  : std_logic_vector(7 downto 0);                     -- receive register
  signal cr   : std_logic_vector(7 downto 0) := (others => '0');  -- command register
  signal sr   : std_logic_vector(7 downto 0);                     -- status register
  -- internal reset signal
  signal arst_n : std_logic;
  -- done signal: command completed, clear command register
  signal done : std_logic;
  -- command register signals
  signal sta, sto, rd, wr, ack, iack : std_logic;
  signal core_en : std_logic;                      -- core enable signal
  signal ien     : std_logic;                      -- interrupt enable signal
  -- status register signals
  signal irxack        : std_logic;                -- received aknowledge from slave
  signal rxack         : std_logic := '0';         -- received aknowledge from slave
  signal tip           : std_logic := '0';         -- transfer in progress
  signal irq_flag      : std_logic := '0';         -- interrupt pending flag
  signal i2c_busy      : std_logic;                -- i2c bus busy (start signal detected)
  signal al            : std_logic := '0';         -- arbitration lost
  signal i2c_al        : std_logic;                -- arbitration lost
  signal scl_in, scl_out, scl_oen : std_logic;
  signal sda_in, sda_out, sda_oen : std_logic;
  signal if_num   : std_logic_vector(4 downto 0) := (others => '0');
  signal if_busy  : std_logic := '0';
  
  signal scl_pad_i     : std_logic_vector(g_num_interfaces-1 downto 0); -- i2c clock line input
  signal scl_pad_o     : std_logic_vector(g_num_interfaces-1 downto 0); -- i2c clock line output
  signal scl_padoen_o  : std_logic_vector(g_num_interfaces-1 downto 0); -- i2c clock line output enable, active low
  signal sda_pad_i     : std_logic_vector(g_num_interfaces-1 downto 0); -- i2c data line input
  signal sda_pad_o     : std_logic_vector(g_num_interfaces-1 downto 0); -- i2c data line output
  signal sda_padoen_o  : std_logic_vector(g_num_interfaces-1 downto 0); -- i2c data line output enable, active low
  signal inta_o        : std_logic := '0';             -- interrupt request output signal
  signal axi_rst       : std_logic := '0'; 
  
  -- new signals for cheby reg module
  signal data_wr_strb     : std_logic;
  signal cmd_wr_strb      : std_logic;
  signal ohwr_mux_wr_strb : std_logic;
  
  signal cmd_cr_wr            : std_logic_vector(7 downto 0);
  signal ohwr_mux_sel_rd      : std_logic_vector(7 downto 0);
  signal ohwr_mux_sel_wr      : std_logic_vector(7 downto 0);
  signal data_wr              : std_logic_vector(7 downto 0);
  signal ohwr_mux_chns_cmd_rd : std_logic_vector(7 downto 0);
  signal prer_reg_lsb         : std_logic_vector(7 downto 0);
  signal prer_reg_msb         : std_logic_vector(7 downto 0);

  -- Vivado interface attributes for BD integration
  attribute X_INTERFACE_INFO              : string;
  attribute X_INTERFACE_INFO of i2c_scl_i : signal is "xilinx.com:interface:iic:1.0 fmc_i2c SCL_I";
  attribute X_INTERFACE_INFO of i2c_scl_o : signal is "xilinx.com:interface:iic:1.0 fmc_i2c SCL_O";
  attribute X_INTERFACE_INFO of i2c_scl_t : signal is "xilinx.com:interface:iic:1.0 fmc_i2c SCL_T";
  attribute X_INTERFACE_INFO of i2c_sda_i : signal is "xilinx.com:interface:iic:1.0 fmc_i2c SDA_I";
  attribute X_INTERFACE_INFO of i2c_sda_o : signal is "xilinx.com:interface:iic:1.0 fmc_i2c SDA_O";
  attribute X_INTERFACE_INFO of i2c_sda_t : signal is "xilinx.com:interface:iic:1.0 fmc_i2c SDA_T";
  attribute X_INTERFACE_INFO of irq_o     : signal is "xilinx.com:signal:interrupt:1.0 gc_i2c_irq INTERRUPT";

  begin
  -- generate internal reset signal
  -- tie off to '1' since we dont need async reset
  arst_n <= '1';
  
  prer <= unsigned(prer_reg_msb & prer_reg_lsb);
  -- address decoding now happens in cheby-generated reg module
  -- use the write strobe generated by cheby to update registers 
  -- that require special logic (ohwr mux reg, command reg, data reg)
  --
  -- generate registers (CR, SR see below)
  gen_regs: process(arst_n, s_axi_aclk)
  begin
      if arst_n = '0' then
          txr     <= (others => '0');
          if_busy <= '0';
          if_num  <= (others => '0');
      elsif rising_edge(s_axi_aclk) then
          if s_axi_aresetn = '0' then
              txr     <= (others => '0');
              if_busy <= '0';
              if_num  <= (others => '0');
          elsif ohwr_mux_wr_strb = '1' then 
              if_busy <= ohwr_mux_sel_wr(7);
              if if_busy = '0' then --change i/f number only if previous was released
                  if_num  <= ohwr_mux_sel_wr(4 downto 0);
              end if;
          elsif data_wr_strb = '1' then
              txr <= data_wr;     
          end if;
      end if;
  end process gen_regs;

  -- generate command register
  gen_cr: process(arst_n, s_axi_aclk)
  begin
      if arst_n = '0' then
          cr <= (others => '0');
      elsif rising_edge(s_axi_aclk) then
          if s_axi_aresetn = '0' then
              cr <= (others => '0');
          elsif cmd_wr_strb = '1' then
              if core_en = '1' then
                  -- only take new commands when i2c core enabled
                  -- pending commands are finished
                  cr <= cmd_cr_wr;
              end if;
          else
              if done = '1' or i2c_al = '1' then
                  cr(7 downto 4) <= (others => '0'); -- clear command bits when command done or arbitration lost
              end if;

              cr(2 downto 1) <= (others => '0');   -- reserved bits, always '0'
              cr(0) <= '0';                        -- clear IRQ_ACK bit
          end if;
      end if;
  end process gen_cr;

  -- decode command register
  sta  <= cr(7);
  sto  <= cr(6);
  rd   <= cr(5);
  wr   <= cr(4);
  ack  <= cr(3);
  iack <= cr(0);

  -- decode control register
  core_en <= ctr(7);
  ien     <= ctr(6);
 
  axi_rst <= not s_axi_aresetn;
  
  -- hookup byte controller block
  byte_ctrl: entity work.i2c_master_byte_ctrl
  port map (
        clk      => s_axi_aclk,
        rst      => axi_rst,
        nReset   => arst_n,
        ena      => core_en,
        clk_cnt  => prer,
        start    => sta,
        stop     => sto,
        read     => rd,
        write    => wr,
        ack_in   => ack,
        i2c_busy => i2c_busy,
        i2c_al   => i2c_al,
        din      => txr,
        cmd_ack  => done,
        ack_out  => irxack,
        dout     => rxr,
        scl_i    => scl_in,
        scl_o    => scl_out,
        scl_oen  => scl_oen,
        sda_i    => sda_in,
        sda_o    => sda_out,
        sda_oen  => sda_oen
  );

  --ohwr mux for multiple i2c interfaces
  --Multiplexing i2c lines depending on if_num
  scl_in  <=  scl_pad_i(to_integer(unsigned(if_num)));
  sda_in  <=  sda_pad_i(to_integer(unsigned(if_num)));
  GEN_I2C_OUT: for i in 0 to g_num_interfaces-1 generate
    scl_pad_o(i)    <= scl_out when i = to_integer(unsigned(if_num)) else '1';
    scl_padoen_o(i) <= scl_oen when i = to_integer(unsigned(if_num)) else '1';
    sda_pad_o(i)    <= sda_out when i = to_integer(unsigned(if_num)) else '1';
    sda_padoen_o(i) <= sda_oen when i = to_integer(unsigned(if_num)) else '1';
  end generate;

  -- status register block + interrupt request signal
  st_irq_block : block
  begin
      -- generate status register bits
      gen_sr_bits: process (arst_n, s_axi_aclk)
      begin
          if arst_n = '0' then
              al       <= '0';
              rxack    <= '0';
              tip      <= '0';
              irq_flag <= '0';
          elsif rising_edge(s_axi_aclk) then
                 if s_axi_aresetn = '0' then
                     al       <= '0';
                     rxack    <= '0';
                     tip      <= '0';
                     irq_flag <= '0';
                 else
                     al       <= i2c_al or (al and not sta);
                     rxack    <= irxack;
                     tip      <= (rd or wr);

                    -- interrupt request flag is always generated
                     irq_flag <= (done or i2c_al or irq_flag) and not iack;
                 end if;
          end if;
      end process gen_sr_bits;

      -- generate interrupt request signals
      gen_irq: process (arst_n, s_axi_aclk)
      begin
          if arst_n = '0' then
              inta_o <= '0';
          elsif rising_edge(s_axi_aclk) then
                 if s_axi_aresetn = '0' then
                     inta_o <= '0';
                 else
                     -- interrupt signal is only generated when IEN (interrupt enable bit) is set
                     inta_o <= irq_flag and ien;
                 end if;
          end if;
      end process gen_irq;

      -- drive interrupt output
      irq_o <= inta_o;

      -- assign status register bits
      sr(7)          <= rxack;
      sr(6)          <= i2c_busy;
      sr(5)          <= al;
      sr(4 downto 2) <= (others => '0'); -- reserved
      sr(1)          <= tip;
      sr(0)          <= irq_flag;
    end block;

  ohwr_mux_sel_rd     <= if_busy & "00" & if_num;
  ohwr_mux_chns_cmd_rd <= std_logic_vector(to_unsigned(g_num_interfaces, 8));

  i2c_mstr_regs_inst : entity work.i2c_mstr_regs
    port map (
      aclk                => s_axi_aclk,
      areset_n            => s_axi_aresetn,
      awvalid             => s_axi_awvalid,
      awready             => s_axi_awready,
      awaddr              => s_axi_awaddr,
      awprot              => s_axi_awprot,
      wvalid              => s_axi_wvalid,
      wready              => s_axi_wready,
      wdata               => s_axi_wdata,
      wstrb               => s_axi_wstrb,
      bvalid              => s_axi_bvalid,
      bready              => s_axi_bready,
      bresp               => s_axi_bresp,
      arvalid             => s_axi_arvalid,
      arready             => s_axi_arready,
      araddr              => s_axi_araddr,
      arprot              => s_axi_arprot,
      rvalid              => s_axi_rvalid,
      rready              => s_axi_rready,
      rdata               => s_axi_rdata,
      rresp               => s_axi_rresp,
      prer_low_prer_lsb_o => prer_reg_lsb,
      prer_high_prer_msb_o=> prer_reg_msb,
      ctr_ctr_o           => ctr,
      ----------------------------------------------------------------
      -- Split registers: separate in & out ports that are just wires
      -- this allows us to use separate logic for reads & writes
      -- allowing us to preserve the original IP design
      -- we latch the register's value using *_wr_strb
      data_byte_i         => rxr,
      data_byte_o         => data_wr,
      data_wr_o           => data_wr_strb,
      cmd_cr_i            => sr,
      cmd_cr_o            => cmd_cr_wr,
      cmd_wr_o            => cmd_wr_strb,
      ohwr_mux_sel_i      => ohwr_mux_sel_rd,
      ohwr_mux_sel_o      => ohwr_mux_sel_wr,
      ohwr_mux_wr_o       => ohwr_mux_wr_strb,
      ----------------------------------------------------------------
      ohwr_mux_chns_max_i => ohwr_mux_chns_cmd_rd
    );

  -- connect the top level i2c ports - no mux support for now (DIOT ref design)
  scl_pad_i(0) <= i2c_scl_i;
  i2c_scl_o    <= scl_pad_o(0);
  i2c_scl_t    <= scl_padoen_o(0);
  sda_pad_i(0) <= i2c_sda_i;
  i2c_sda_o    <= sda_pad_o(0);
  i2c_sda_t    <= sda_padoen_o(0);

end architecture behav;
