----------------------------------------------------------------------------------
-- WR_time_snapshot
--
-- At every PPS of White Rabbit saves the local time of the board (the one written in
-- the events) together with the TAI second that starts there. The values are read in
-- RunControl registers 44..47. The PPS of the board (pps_module2) and the rates latched
-- on it are not involved.
--
-- wr_pps rises on the clk_ref (62.5 MHz) cycle with tm_cycles = 0 and the new tm_tai. The
-- WR core drives it only when the node is synchronised, so without WR pps_count stops
-- and the last snapshot is kept.
--
-- local_cnt is always 2 counts (10 ns) above the value that counter200M had when wr_pps rose:
-- synchroniser delay, constant.
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity WR_time_snapshot is
  port (
    clk          : in  std_logic;                      -- 200 MHz, clock of the local counter
    rst_n        : in  std_logic;
    -- White Rabbit, asynchronous to clk
    wr_pps       : in  std_logic;
    wr_link_up   : in  std_logic;
    wr_valid     : in  std_logic;
    wr_tai       : in  std_logic_vector(39 downto 0);
    -- Local time of the board
    counter200M  : in  std_logic_vector(27 downto 0);
    counter_sec  : in  std_logic_vector(31 downto 0);
    -- Live, not latched
    link_up      : out std_logic;
    time_valid   : out std_logic;
    -- Snapshot at the WR PPS
    pps_count    : out std_logic_vector(15 downto 0);
    tai          : out std_logic_vector(39 downto 0);
    local_cnt    : out std_logic_vector(27 downto 0);
    local_sec    : out std_logic_vector(31 downto 0)
  );
end WR_time_snapshot;

architecture Behavioral of WR_time_snapshot is

  signal pps_s, link_s, valid_s : std_logic_vector(1 downto 0) := (others => '0');
  attribute ASYNC_REG : string;
  attribute ASYNC_REG of pps_s   : signal is "TRUE";
  attribute ASYNC_REG of link_s  : signal is "TRUE";
  attribute ASYNC_REG of valid_s : signal is "TRUE";

  signal pps_d   : std_logic := '0';
  signal step    : unsigned(3 downto 0) := (others => '0');  -- 0: waiting for the PPS
  signal count_i : unsigned(15 downto 0) := (others => '0');

begin

  link_up    <= link_s(1);
  time_valid <= valid_s(1);
  pps_count  <= std_logic_vector(count_i);

  process(clk)
  begin
    if rising_edge(clk) then
      pps_s   <= pps_s(0) & wr_pps;
      link_s  <= link_s(0) & wr_link_up;
      valid_s <= valid_s(0) & wr_valid;
      pps_d   <= pps_s(1);

      if rst_n = '0' then
        step      <= (others => '0');
        count_i   <= (others => '0');
        tai       <= (others => '0');
        local_cnt <= (others => '0');
        local_sec <= (others => '0');
      elsif step = 0 then
        if pps_s(1) = '1' and pps_d = '0' then
          local_cnt <= counter200M;
          step      <= to_unsigned(1, step'length);
        end if;
      else
        step <= step + 1;
        -- counter_sec increments one cycle after counter200M goes back to 0
        if step = 1 then
          local_sec <= counter_sec;
        end if;
        -- wr_tai changes with the PPS and then is stable for one second: sampled 40 ns
        -- later, no synchroniser needed. pps_count changes last: snapshot complete.
        if step = 8 then
          tai     <= wr_tai;
          count_i <= count_i + 1;
          step    <= (others => '0');
        end if;
      end if;
    end if;
  end process;

end Behavioral;
