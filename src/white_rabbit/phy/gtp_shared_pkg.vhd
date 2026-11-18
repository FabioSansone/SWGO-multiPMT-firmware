-------------------------------------------------------------------------------
-- gtp_shared_pkg
--
-- The xc7z015 has a single GTP quad (bank 112) with ONE GTPE2_COMMON.
-- The White Rabbit PHY owns that GTPE2_COMMON and uses PLL1 (MGTREFCLK0,
-- U9/V9) for its channel. PLL0 is made available to other GTP users (the
-- AXI Ethernet 1000BASE-X core on channel 2, MGTREFCLK1 U5/V5).
--
-- These records carry the PLL0 control signals into the WR PHY hierarchy
-- and the shared GTPE2_COMMON outputs back out of it.
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

package gtp_shared_pkg is

  type t_gtp_pll0_ctrl is record
    refclk1         : std_logic;  -- MGTREFCLK1 from IBUFDS_GTE2 (125 MHz)
    pll0_pd         : std_logic;  -- PLL0 power down
    pll0_reset      : std_logic;  -- PLL0 reset
    pll0_lockdetclk : std_logic;  -- free running clock for lock detection
  end record;

  -- Default: PLL0 powered down (original WR-only behaviour)
  constant c_gtp_pll0_ctrl_default : t_gtp_pll0_ctrl := (
    refclk1         => '0',
    pll0_pd         => '1',
    pll0_reset      => '0',
    pll0_lockdetclk => '0');

  type t_gtp_common_out is record
    pll0_outclk     : std_logic;
    pll0_outrefclk  : std_logic;
    pll1_outclk     : std_logic;
    pll1_outrefclk  : std_logic;
    pll0_lock       : std_logic;
    pll0_refclklost : std_logic;
  end record;

end package gtp_shared_pkg;
