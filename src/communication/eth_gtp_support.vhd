-------------------------------------------------------------------------------
-- eth_gtp_support
--
-- External "shared logic" for the AXI Ethernet 1000BASE-X core configured
-- with SupportLevel = 0 (shared logic in example design) on a GTP channel.
--
-- It is the VHDL equivalent of the *_support / *_clocking / *_resets /
-- *_common_reset / *_gt_common files that Vivado generates inside the core
-- when SupportLevel = 1, with two differences required by this board:
--
--  * NO GTPE2_COMMON here: the xc7z015 has only one, owned by the White
--    Rabbit PHY. PLL0 of that common block is driven through gtp_pll0_ctrl_o
--    (refclk = MGTREFCLK1, power-down/reset railing, lock detect clock) and
--    its outputs come back through the BD ports of the core.
--
--  * PLLE2_BASE instead of MMCME2_ADV for userclk/userclk2: all 3 MMCMs of
--    the device are already used (clk_wiz_1 + 2 in the WR platform), while
--    the PLLE2s are free. Same frequencies as the generated MMCM:
--      txoutclk 62.5 MHz -> VCO 1000 MHz -> userclk2 125 MHz, userclk 62.5 MHz
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library unisim;
use unisim.vcomponents.all;

use work.gtp_shared_pkg.all;

entity eth_gtp_support is
  generic (
    -- period of indep_clk_i in ns (CLK_MAIN200 = 200 MHz -> 5 ns)
    g_stable_clk_period_ns : integer := 5
  );
  port (
    -- MGTREFCLK1 (U5/V5), 125 MHz
    gtrefclk_p_i      : in  std_logic;
    gtrefclk_n_i      : in  std_logic;
    gtrefclk_o        : out std_logic;   -- -> core gtref_clk
    gtrefclk_bufg_o   : out std_logic;   -- -> core gtref_clk_buf (GT DRP clock)

    -- free running clock (same as core ref_clk) and asynchronous reset
    indep_clk_i       : in  std_logic;
    reset_i           : in  std_logic;

    -- from the core
    txoutclk_i        : in  std_logic;
    rxoutclk_i        : in  std_logic;
    mmcm_reset_i      : in  std_logic;   -- core mmcm_reset_out
    pll0_reset_core_i : in  std_logic;   -- core gt0_pll0reset_out

    -- to the core
    userclk_o         : out std_logic;   -- 62.5 MHz
    userclk2_o        : out std_logic;   -- 125 MHz
    rxuserclk_o       : out std_logic;
    rxuserclk2_o      : out std_logic;
    pll_locked_o      : out std_logic;   -- core mmcm_locked
    pma_reset_o       : out std_logic;   -- core pma_reset

    -- to the shared GTPE2_COMMON (inside the WR PHY)
    gtp_pll0_ctrl_o   : out t_gtp_pll0_ctrl
  );
end entity eth_gtp_support;

architecture rtl of eth_gtp_support is

  signal gtrefclk      : std_logic;
  signal gtrefclk_bufg : std_logic;

  signal txoutclk_bufg : std_logic;
  signal clkfb         : std_logic;
  signal clkout0       : std_logic;
  signal clkout1       : std_logic;
  signal rxoutclk_bufg : std_logic;

  -- pma reset stretcher (core *_resets.v)
  signal pma_reset_pipe : std_logic_vector(3 downto 0) := (others => '1');
  attribute ASYNC_REG : string;
  attribute ASYNC_REG of pma_reset_pipe : signal is "TRUE";
  signal pma_reset      : std_logic;

  -- GT common reset after configuration (core *_common_reset.v, AR43482)
  constant c_wait_cycles  : integer := 500 / g_stable_clk_period_ns;
  constant c_wait_max     : integer := c_wait_cycles + 10;
  signal init_wait_count  : unsigned(7 downto 0) := (others => '0');
  signal init_wait_done   : std_logic := '0';
  signal common_reset     : std_logic := '0';
  signal common_reset_asserted : std_logic := '0';
  signal cr_state         : std_logic := '0';  -- '0' INIT, '1' ASSERT

  -- PLL0 power-down / reset railing (core *_gt_common.v):
  --   PD high for the first 96 refclk cycles, RESET high for cycles 120..127
  signal railing_cnt   : unsigned(7 downto 0) := (others => '0');
  signal railing_pd    : std_logic := '1';
  signal railing_reset : std_logic := '0';

begin

  -----------------------------------------------------------------------------
  -- GT reference clock
  -----------------------------------------------------------------------------
  U_IBUFDS_GTE2 : IBUFDS_GTE2
    port map (
      O     => gtrefclk,
      ODIV2 => open,
      CEB   => '0',
      I     => gtrefclk_p_i,
      IB    => gtrefclk_n_i);

  U_BUFG_GTREFCLK : BUFG
    port map (I => gtrefclk, O => gtrefclk_bufg);

  gtrefclk_o      <= gtrefclk;
  gtrefclk_bufg_o <= gtrefclk_bufg;

  -----------------------------------------------------------------------------
  -- User clocks: PLLE2 driven by TXOUTCLK (62.5 MHz)
  -----------------------------------------------------------------------------
  U_BUFG_TXOUTCLK : BUFG
    port map (I => txoutclk_i, O => txoutclk_bufg);

  U_PLLE2 : PLLE2_BASE
    generic map (
      BANDWIDTH      => "OPTIMIZED",
      CLKIN1_PERIOD  => 16.0,
      DIVCLK_DIVIDE  => 1,
      CLKFBOUT_MULT  => 16,     -- VCO = 62.5 * 16 = 1000 MHz
      CLKFBOUT_PHASE => 0.0,
      CLKOUT0_DIVIDE => 8,      -- 125 MHz  (userclk2)
      CLKOUT1_DIVIDE => 16,     -- 62.5 MHz (userclk)
      REF_JITTER1    => 0.010,
      STARTUP_WAIT   => "FALSE")
    port map (
      CLKIN1   => txoutclk_bufg,
      CLKFBIN  => clkfb,
      CLKFBOUT => clkfb,
      CLKOUT0  => clkout0,
      CLKOUT1  => clkout1,
      CLKOUT2  => open,
      CLKOUT3  => open,
      CLKOUT4  => open,
      CLKOUT5  => open,
      LOCKED   => pll_locked_o,
      PWRDWN   => '0',
      RST      => mmcm_reset_i);

  U_BUFG_USERCLK : BUFG
    port map (I => clkout1, O => userclk_o);

  U_BUFG_USERCLK2 : BUFG
    port map (I => clkout0, O => userclk2_o);

  U_BUFG_RXOUTCLK : BUFG
    port map (I => rxoutclk_i, O => rxoutclk_bufg);

  rxuserclk_o  <= rxoutclk_bufg;
  rxuserclk2_o <= rxoutclk_bufg;

  -----------------------------------------------------------------------------
  -- PMA reset
  -----------------------------------------------------------------------------
  p_pma_reset : process (indep_clk_i, reset_i)
  begin
    if reset_i = '1' then
      pma_reset_pipe <= (others => '1');
    elsif rising_edge(indep_clk_i) then
      pma_reset_pipe <= pma_reset_pipe(2 downto 0) & reset_i;
    end if;
  end process;

  pma_reset   <= pma_reset_pipe(3);
  pma_reset_o <= pma_reset;

  -----------------------------------------------------------------------------
  -- GT common reset: one pulse 500 ns after configuration / pma reset
  -----------------------------------------------------------------------------
  p_init_wait : process (indep_clk_i)
  begin
    if rising_edge(indep_clk_i) then
      if init_wait_count = to_unsigned(c_wait_max, init_wait_count'length) then
        init_wait_done <= '1';
      else
        init_wait_count <= init_wait_count + 1;
      end if;
    end if;
  end process;

  p_common_reset : process (indep_clk_i)
  begin
    if rising_edge(indep_clk_i) then
      if pma_reset = '1' then
        cr_state              <= '0';
        common_reset          <= '0';
        common_reset_asserted <= '0';
      elsif cr_state = '0' then
        if init_wait_done = '1' then
          cr_state <= '1';
        end if;
      else
        if common_reset_asserted = '0' then
          common_reset          <= '1';
          common_reset_asserted <= '1';
        else
          common_reset <= '0';
        end if;
      end if;
    end if;
  end process;

  -----------------------------------------------------------------------------
  -- PLL0 power-down / reset railing after configuration
  -----------------------------------------------------------------------------
  p_railing : process (gtrefclk_bufg)
  begin
    if rising_edge(gtrefclk_bufg) then
      if railing_cnt /= 255 then
        railing_cnt <= railing_cnt + 1;
      end if;
      if railing_cnt < 96 then
        railing_pd <= '1';
      else
        railing_pd <= '0';
      end if;
      if railing_cnt >= 120 and railing_cnt < 128 then
        railing_reset <= '1';
      else
        railing_reset <= '0';
      end if;
    end if;
  end process;

  -----------------------------------------------------------------------------
  -- Shared GTPE2_COMMON PLL0 control
  -----------------------------------------------------------------------------
  gtp_pll0_ctrl_o.refclk1         <= gtrefclk;
  gtp_pll0_ctrl_o.pll0_pd         <= railing_pd;
  gtp_pll0_ctrl_o.pll0_reset      <= pll0_reset_core_i or common_reset or railing_reset;
  gtp_pll0_ctrl_o.pll0_lockdetclk <= indep_clk_i;

end architecture rtl;
