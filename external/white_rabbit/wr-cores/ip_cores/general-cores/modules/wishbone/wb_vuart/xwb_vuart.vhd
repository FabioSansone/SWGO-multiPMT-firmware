--------------------------------------------------------------------------------
-- CERN BE-CO-HT
-- General cores: Simple Wishbone UART
-- https://www.ohwr.org/projects/general-cores
--------------------------------------------------------------------------------
--
-- unit name:   xwb_vuart
--
-- description: A simple virtual UART controller
--  mimic the virtual UART of the simple UART, so basically a FIFO.
-- (both can be used simultenously):
--
--------------------------------------------------------------------------------
-- Copyright CERN 2010-2019
--------------------------------------------------------------------------------
-- Copyright and related rights are licensed under the Solderpad Hardware
-- License, Version 2.0 (the "License"); you may not use this file except
-- in compliance with the License. You may obtain a copy of the License at
-- http://solderpad.org/licenses/SHL-2.0.
-- Unless required by applicable law or agreed to in writing, software,
-- hardware and materials distributed under this License is distributed on an
-- "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express
-- or implied. See the License for the specific language governing permissions
-- and limitations under the License.
--------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;

library work;
use work.genram_pkg.all;
use work.wishbone_pkg.all;

entity xwb_vuart is
  generic (
    g_FIFO_SIZE : integer := 1024);

  port (
    clk_sys_i : in std_logic;
    rst_n_i   : in std_logic;

    -- Wishbone
    host_i : in  t_wishbone_slave_in;
    host_o : out t_wishbone_slave_out;

    board_i : in  t_wishbone_slave_in;
    board_o : out t_wishbone_slave_out);
end xwb_vuart;

architecture arch of xwb_vuart is
  signal host_tdr_data, host_tdata_buf, host_rdr_data, tdr_data : std_logic_vector(7 downto 0);
  signal host_tdr_rdy, host_tdr_wr, host_rdr_rdy, host_rdr_rd : std_logic;
  signal tdr_rdy, tdr_wr, rdr_rdy, rdr_rd : std_logic;
  signal host_rdr_count : std_logic_vector(15 downto 0);
begin  -- arch

  inst_host_map: entity work.vuart_host_map
    port map (
      rst_n_i => rst_n_i,
      clk_i => clk_sys_i,
      wb_i => host_i,
      wb_o => host_o,
      host_tdr_data_i => x"00",
      host_tdr_data_o => host_tdr_data,
      host_tdr_rdy_i => host_tdr_rdy,
      host_tdr_rdy_o => open,
      host_tdr_wr_o => host_tdr_wr,
      host_rdr_data_i => host_rdr_data,
      host_rdr_rdy_i => host_rdr_rdy,
      host_rdr_count_i => host_rdr_count,
      host_rdr_rd_o => host_rdr_rd
      );

  inst_bord_map: entity work.vuart_board_map
    port map (
      rst_n_i => rst_n_i,
      clk_i => clk_sys_i,
      wb_i => board_i,
      wb_o => board_o,
      tdr_data_i => x"00",
      tdr_data_o => tdr_data,
      tdr_rdy_i => tdr_rdy,
      tdr_rdy_o => open,
      tdr_wr_o => tdr_wr,
      rdr_data_i => host_tdata_buf,
      rdr_rdy_i => rdr_rdy,
      rdr_rd_o => rdr_rd
    );
  
  process (clk_sys_i)
  begin
    if rising_edge (clk_sys_i) then
      if rst_n_i = '0' then
        rdr_rdy <= '0';
        host_tdr_rdy <= '1';
      elsif host_tdr_wr = '1' then
        rdr_rdy <= '1';
        host_tdr_rdy <= '0';
        host_tdata_buf <= host_tdr_data;
      elsif rdr_rd = '1' then
        rdr_rdy <= '0';
        host_tdr_rdy <= '1';
      end if;
    end if;
  end process;

  gen_vuart : if g_FIFO_SIZE /= 0 generate
    signal fifo_wr, fifo_rd      : std_logic;
    signal fifo_full, fifo_empty : std_logic;
    signal fifo_count : std_logic_vector(f_log2_size(g_FIFO_SIZE) - 1 downto 0);
  begin
    fifo_wr <= not fifo_full and tdr_wr;
    fifo_rd <= not fifo_empty and host_rdr_rd;

    --  FIFO for board -> host
    inst_FIFO : entity work.generic_sync_fifo
      generic map (
        g_DATA_WIDTH => 8,
        g_SIZE       => g_FIFO_SIZE,
        g_WITH_COUNT => true,
        g_SHOW_AHEAD => True)
      port map (
        rst_n_i => rst_n_i,
        clk_i   => clk_sys_i,
        d_i     => tdr_data,
        we_i    => fifo_wr,
        q_o     => host_rdr_data,
        rd_i    => fifo_rd,
        empty_o => fifo_empty,
        almost_empty_o => open,
        full_o  => fifo_full,
        almost_full_o => open,
        count_o => fifo_count);

    host_rdr_count(fifo_count'left downto 0) <= fifo_count;
    host_rdr_count(15 downto fifo_count'length) <= (others => '0');

    host_rdr_rdy <= not fifo_empty;
    tdr_rdy <= not fifo_full;
  end generate gen_vuart;

  gen_no_vuart : if g_FIFO_SIZE = 0 generate
    process (clk_sys_i)
    begin
      if rising_edge (clk_sys_i) then
        if rst_n_i = '0' then
          host_rdr_rdy <= '0';
          tdr_rdy <= '1';
          host_rdr_count <= (others => '0');
        elsif tdr_wr = '1' then
          host_rdr_data <= tdr_data;
          host_rdr_rdy <= '1';
          host_rdr_count(0) <= '1';
          rdr_rdy <= '1';
        elsif host_rdr_rd = '1' then
          host_rdr_rdy <= '0';
          host_rdr_count(0) <= '0';
        end if;
      end if;
    end process;
  end generate gen_no_vuart;

end arch;
