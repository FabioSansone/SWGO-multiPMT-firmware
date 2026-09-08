----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 03/29/2026 11:32:18 AM
-- Design Name: 
-- Module Name: wbstreamers_axis_bridge - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description:
-- WB Streamers RX -> AXI4-Stream bridge
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.genram_pkg.all;

entity wbstreamers_axis_bridge is
  Port ( 
    aclk          : in  std_logic;
    aresetn       : in  std_logic;
    
    axi_tvalid    : out std_logic;
    axi_tdata     : out std_logic_vector(31 downto 0);
    axi_tlast     : out std_logic;
    axi_tready    : in  std_logic;
    
    wrs_rx_data_i  : in  std_logic_vector(31 downto 0);
    wrs_rx_valid_i : in  std_logic;
    wrs_rx_first_i : in  std_logic;
    wrs_rx_last_i  : in  std_logic;
    wrs_rx_dreq_o  : out std_logic
  );
end wbstreamers_axis_bridge;

architecture Behavioral of wbstreamers_axis_bridge is

  constant BUF_SIZE : integer := 32;

  signal wrs_rx_dreq_int   : std_logic;
  signal wrs_rx_dreq_int_r : std_logic;

  signal fifo_din          : std_logic_vector(32 downto 0);
  signal fifo_dout         : std_logic_vector(32 downto 0);
  signal fifo_we           : std_logic;
  signal fifo_rd           : std_logic;
  signal fifo_empty        : std_logic;
  signal fifo_full         : std_logic;
  signal fifo_almost_empty : std_logic;
  signal fifo_almost_full  : std_logic;
  signal fifo_count        : std_logic_vector(f_log2_size(BUF_SIZE)-1 downto 0);

  signal axi_tvalid_int    : std_logic;
  signal axi_tdata_int     : std_logic_vector(31 downto 0);
  signal axi_tlast_int     : std_logic;

  component inferred_sync_fifo is
    generic (
      g_data_width : natural;
      g_size       : natural;
      g_show_ahead : boolean := false;
      
      g_with_empty        : boolean := true;
      g_with_full         : boolean := true;
      g_with_almost_empty : boolean := false;
      g_with_almost_full  : boolean := false;
      g_with_count        : boolean := false;
      
      g_almost_empty_threshold : integer := 0;
      g_almost_full_threshold  : integer := 0;
      
      g_register_flag_outputs : boolean := true
    );
    port (
      rst_n_i : in std_logic := '1';
      clk_i   : in std_logic;
      d_i     : in std_logic_vector(g_data_width-1 downto 0);
      we_i    : in std_logic;
      q_o     : out std_logic_vector(g_data_width-1 downto 0);
      rd_i    : in  std_logic;
      empty_o        : out std_logic;
      full_o         : out std_logic;
      almost_empty_o : out std_logic;
      almost_full_o  : out std_logic;
      count_o        : out std_logic_vector(f_log2_size(g_size)-1 downto 0)
    );
  end component;

begin


  wb_queue : inferred_sync_fifo
    generic map (
      g_data_width              => 33,
      g_size                    => BUF_SIZE,
      g_show_ahead              => true,
      g_with_empty              => true,
      g_with_full               => true,
      g_with_almost_empty       => false,
      g_with_almost_full        => true,
      g_with_count              => false,
      g_almost_full_threshold   => (BUF_SIZE * 8) / 10,
      g_register_flag_outputs   => true
    )
    port map (
      rst_n_i         => aresetn,
      clk_i           => aclk,
      d_i             => fifo_din,
      we_i            => fifo_we,
      q_o             => fifo_dout,
      rd_i            => fifo_rd,
      empty_o         => fifo_empty,
      full_o          => fifo_full,
      almost_empty_o  => fifo_almost_empty,
      almost_full_o   => fifo_almost_full,
      count_o         => fifo_count
    );

  ------------------------------------------------------------------------------
  -- WB STREAMERS RX SIDE
  -- dreq high means: bridge can accept a word in the following cycle
  ------------------------------------------------------------------------------
  dreq_delay_proc : process(aclk, aresetn)
  begin
    if (aresetn = '0') then
      wrs_rx_dreq_int_r <= '0';
    elsif rising_edge(aclk) then
      wrs_rx_dreq_int_r <= wrs_rx_dreq_int;
    end if;
  end process;

  wrs_rx_dreq_int <= not fifo_almost_full;
  wrs_rx_dreq_o   <= wrs_rx_dreq_int;

  fifo_din <= wrs_rx_last_i & wrs_rx_data_i;
  fifo_we  <= wrs_rx_valid_i and wrs_rx_dreq_int_r;

  ------------------------------------------------------------------------------
  -- AXI SIDE
  ------------------------------------------------------------------------------
  axi_proc : process(aresetn, aclk)
    variable consume_axi : boolean;
    variable load_new    : boolean;
  begin
    if (aresetn = '0') then
      axi_tdata_int  <= (others => '0');
      axi_tlast_int  <= '0';
      axi_tvalid_int <= '0';
      fifo_rd        <= '0';

    elsif rising_edge(aclk) then
      fifo_rd <= '0';

      consume_axi := (axi_tvalid_int = '1' and axi_tready = '1');
      load_new    := false;


      if (axi_tvalid_int = '0') then
        if (fifo_empty = '0') then
          load_new := true;
        end if;
      elsif consume_axi then
        if (fifo_empty = '0') then
          load_new := true;
        end if;
      end if;

      if load_new then
        axi_tdata_int  <= fifo_dout(31 downto 0);
        axi_tlast_int  <= fifo_dout(32);
        axi_tvalid_int <= '1';
        fifo_rd        <= '1';
      elsif consume_axi then
        axi_tvalid_int <= '0';
        axi_tlast_int  <= '0';
      end if;
    end if;
  end process;


  axi_tvalid <= axi_tvalid_int;
  axi_tdata  <= axi_tdata_int;
  axi_tlast  <= axi_tlast_int;

end Behavioral;