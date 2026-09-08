----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 03/27/2026 04:09:51 PM
-- Design Name: 
-- Module Name: axis_wbstreamers_bridge - Behavioral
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
use IEEE.NUMERIC_STD.ALL;
use work.genram_pkg.all;

entity axis_wbstreamers_bridge is
Port ( 
	aclk        : in  std_logic;
	aresetn     : in  std_logic;
	
	axi_tvalid  : in  std_logic;
	axi_tdata   : in  std_logic_vector(31 downto 0);
	axi_tlast   : in  std_logic;
	axi_tready  : out std_logic;
	
	wrs_tx_data_o  : out std_logic_vector(31 downto 0);
	wrs_tx_valid_o : out std_logic;                                        
	wrs_tx_dreq_i  : in  std_logic;
	wrs_tx_last_o  : out std_logic;   
	wrs_tx_flush_o : out std_logic                                        
);
end axis_wbstreamers_bridge;

architecture Behavioral of axis_wbstreamers_bridge is

constant BUF_SIZE : integer := 32;

signal axi_tready_int    : std_logic;
signal fifo_din          : std_logic_vector(32 downto 0);
signal fifo_dout         : std_logic_vector(32 downto 0);
signal fifo_we           : std_logic;
signal fifo_rd           : std_logic;
signal fifo_empty        : std_logic;
signal fifo_full         : std_logic;
signal fifo_almost_empty : std_logic;
signal fifo_almost_full  : std_logic;
signal fifo_count        : std_logic_vector(f_log2_size(BUF_SIZE)-1 downto 0);


signal wrs_tx_data_int   : std_logic_vector(31 downto 0);
signal wrs_tx_last_int   : std_logic;
signal wrs_tx_valid_int  : std_logic;




component  inferred_sync_fifo is

generic (
	g_data_width : natural;
	g_size       : natural;
	g_show_ahead : boolean := false;
	
	-- Read-side flag selection
	g_with_empty        : boolean := true;   -- with empty flag
	g_with_full         : boolean := true;   -- with full flag
	g_with_almost_empty : boolean := false;
	g_with_almost_full  : boolean := false;
	g_with_count        : boolean := false;  -- with words counter
	
	g_almost_empty_threshold : integer := 0;  -- threshold for almost empty flag
	g_almost_full_threshold  : integer := 0;  -- threshold for almost full flag
	
	g_register_flag_outputs : boolean := true
);

port (
	rst_n_i : in std_logic := '1';
	clk_i : in std_logic;
	d_i   : in std_logic_vector(g_data_width-1 downto 0);
	we_i  : in std_logic;
	q_o  : out std_logic_vector(g_data_width-1 downto 0);
	rd_i : in  std_logic;
	empty_o        : out std_logic;
	full_o         : out std_logic;
	almost_empty_o : out std_logic;
	almost_full_o  : out std_logic;
	count_o        : out std_logic_vector(f_log2_size(g_size)-1 downto 0)
);

end component;


begin


axi_queue : inferred_sync_fifo
    generic map (
      g_data_width        => 32 + 1,
      g_size              => BUF_SIZE,
      g_show_ahead        => true,
      g_with_empty        => true,
      g_with_full         => true,
      g_with_almost_empty => false,
      g_with_almost_full  => true,
      g_with_count        => false,
      g_almost_full_threshold => (BUF_SIZE * 8) / 10,
      g_register_flag_outputs   => true
      )
    port map (
      rst_n_i 		  => aresetn,
      clk_i   	      => aclk,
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
     

------------
--AXI SIDE--
------------
fifo_din <= axi_tlast & axi_tdata;
fifo_we <= axi_tvalid and axi_tready_int;
axi_tready_int <= not fifo_almost_full;

-----------
--WB SIDE--
-----------
fifo_rd <= wrs_tx_dreq_i and (not fifo_empty);

wb_proc: process(aresetn, aclk)
begin
    if (aresetn = '0') then
        wrs_tx_data_int  <= (others => '0');
        wrs_tx_last_int  <= '0';
        wrs_tx_valid_int <= '0';
    elsif rising_edge(aclk) then
        wrs_tx_valid_int <= '0';
        wrs_tx_last_int  <= '0';

        if (wrs_tx_dreq_i = '1' and fifo_empty = '0') then
            wrs_tx_data_int  <= fifo_dout(31 downto 0);
            wrs_tx_last_int  <= fifo_dout(32);
            wrs_tx_valid_int <= '1';
        end if;
        
        
    end if;
end process;

wrs_tx_data_o  <= wrs_tx_data_int;
wrs_tx_last_o  <= wrs_tx_last_int;
wrs_tx_valid_o <= wrs_tx_valid_int;
wrs_tx_flush_o <= '0';

axi_tready <= axi_tready_int;

end Behavioral;
