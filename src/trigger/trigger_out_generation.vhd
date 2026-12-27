----------------------------------------------------------------------------------
-- Auto-trigger of the multiPMT: coincidence between the PMT channels.
--
-- Each hit stays valid for a window of N cycles. When the oldest valid hit reaches the end
-- of its window, the group is that hit and all those that arrived after it:
--   condition true : one trigger, save_ch tells which channels are in the group
--   condition false: only the oldest hit is dropped, the others go on
-- so the coincidence is found wherever it falls, and a long pulse gives one hit only.
--
-- condition(8 downto 7)   condition(6 downto 0)
--   00  majority          as many ones as the channels required (at least)
--   01  exact             the selected channels and no other
--   10  atleast           the selected channels, others are accepted
-- exact: any other channel vetoes, even if busy, from N cycles before the first hit of the
-- group to N cycles after it.
--
-- trg_out, save_ch and num_ch_triggered are valid together for one cycle, N + 5 cycles after
-- the clock edge that samples the first hit.
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity trigger_out_generation is
  generic (
    N_CH          : integer := 7;
    window_cycles : integer := 6                                    -- window when window_sel = 0 (30 ns)
  );
  port (
    clk              : in  std_logic;                               -- 200 MHz
    rst              : in  std_logic;
    hit_in           : in  std_logic_vector(N_CH-1 downto 0);       -- comparators, asynchronous
    ch_ready         : in  std_logic_vector(N_CH-1 downto 0);       -- channel enabled and free: its hit can be saved
    condition        : in  std_logic_vector(N_CH+1 downto 0);       -- RC reg31 bits 8..0
    window_sel       : in  std_logic_vector(6 downto 0) := (others => '0');  -- RC reg15 bits 15..9, 5 ns cycles
    trg_out          : out std_logic;
    save_ch          : out std_logic_vector(N_CH-1 downto 0);
    num_ch_triggered : out std_logic_vector(3 downto 0)
  );
end trigger_out_generation;

architecture Behavioral of trigger_out_generation is

  subtype channels_t is std_logic_vector(N_CH-1 downto 0);
  constant NONE : channels_t := (others => '0');

  function count_ones(v : std_logic_vector) return integer is
    variable n : integer range 0 to v'length := 0;
  begin
    for i in v'range loop
      if v(i) = '1' then
        n := n + 1;
      end if;
    end loop;
    return n;
  end function;

  -- Synchroniser and edge detector. Reset to 1: a line already high is not a hit.
  signal hit_meta, hit_sync, hit_prev : channels_t := (others => '1');
  attribute ASYNC_REG : string;
  attribute ASYNC_REG of hit_meta : signal is "TRUE";
  attribute ASYNC_REG of hit_sync : signal is "TRUE";
  signal ready_1, ready_2 : channels_t := NONE;                     -- ch_ready before the hit makes it busy
  signal edge_any         : channels_t := NONE;                     -- hits of all the channels, only for the veto
  signal edge_ok          : channels_t := NONE;                     -- hits that can be saved

  -- Settings, registered
  signal window   : unsigned(6 downto 0) := to_unsigned(window_cycles, 7);
  signal selected : channels_t := NONE;
  signal n_req    : integer range 0 to N_CH := 0;
  signal exact    : std_logic := '0';
  signal atleast  : std_logic := '0';

  -- Valid hits and time left in their window
  type window_cnt_t is array (0 to N_CH-1) of unsigned(6 downto 0);
  signal valid  : channels_t := NONE;
  signal left_c : window_cnt_t := (others => (others => '0'));

  -- Channels seen from N cycles before the first hit of the group to N after it (exact)
  type seen_cnt_t is array (0 to N_CH-1) of unsigned(7 downto 0);
  signal seen_c : seen_cnt_t := (others => (others => '0'));
  signal veto   : std_logic := '0';

  -- Group under evaluation
  signal expired : channels_t := NONE;
  signal group_c : channels_t := NONE;
  signal group_n : integer range 0 to N_CH := 0;
  signal cond_ok : std_logic := '0';

begin

  settings : process(clk)
  begin
    if rising_edge(clk) then
      if unsigned(window_sel) = 0 then
        window <= to_unsigned(window_cycles, window'length);
      else
        window <= unsigned(window_sel);
      end if;
      selected <= condition(N_CH-1 downto 0);
      n_req    <= count_ones(condition(N_CH-1 downto 0));
      exact    <= condition(N_CH);
      atleast  <= condition(N_CH+1) and not condition(N_CH);
    end if;
  end process;

  hits : process(clk, rst)
  begin
    if rst = '1' then
      hit_meta <= (others => '1');
      hit_sync <= (others => '1');
      hit_prev <= (others => '1');
      ready_1  <= NONE;
      ready_2  <= NONE;
      edge_any <= NONE;
      edge_ok  <= NONE;
    elsif rising_edge(clk) then
      hit_meta <= hit_in;
      hit_sync <= hit_meta;
      hit_prev <= hit_sync;
      ready_1  <= ch_ready;
      ready_2  <= ready_1;
      edge_any <= hit_sync and not hit_prev;
      edge_ok  <= hit_sync and not hit_prev and ready_2;
    end if;
  end process;

  coincidence : process(clk, rst)
    variable fire   : boolean;
    variable alive  : channels_t;
    variable others_seen : std_logic;
    variable n      : integer range 0 to N_CH;
  begin
    if rst = '1' then
      valid            <= NONE;
      left_c           <= (others => (others => '0'));
      seen_c           <= (others => (others => '0'));
      veto             <= '0';
      expired          <= NONE;
      group_c          <= NONE;
      group_n          <= 0;
      cond_ok          <= '0';
      trg_out          <= '0';
      save_ch          <= NONE;
      num_ch_triggered <= (others => '0');

    elsif rising_edge(clk) then

      -- 3. Decision on the group registered in the previous cycle
      fire := expired /= NONE and cond_ok = '1' and veto = '0';

      trg_out          <= '0';
      save_ch          <= NONE;
      num_ch_triggered <= (others => '0');
      if fire then
        trg_out          <= '1';
        save_ch          <= group_c;
        num_ch_triggered <= std_logic_vector(to_unsigned(group_n, 4));
      end if;

      -- 2. Group of the valid hits and its condition, without the hits dropped in this cycle
      alive := valid and not expired;
      n     := count_ones(alive);
      group_c <= alive;
      group_n <= n;

      cond_ok <= '0';
      if n_req /= 0 then
        if exact = '1' then
          if alive = selected then
            cond_ok <= '1';
          end if;
        elsif atleast = '1' then
          if (alive and selected) = selected then
            cond_ok <= '1';
          end if;
        elsif n >= n_req then
          cond_ok <= '1';
        end if;
      end if;

      others_seen := '0';
      for i in 0 to N_CH-1 loop
        if selected(i) = '0' and seen_c(i) /= 0 then
          others_seen := '1';
        end if;
      end loop;
      veto <= others_seen and exact;

      -- 1. Windows of the hits
      for i in 0 to N_CH-1 loop
        expired(i) <= '0';
        if valid(i) = '1' and expired(i) = '0' then
          if left_c(i) = 0 then
            expired(i) <= '1';
          else
            left_c(i) <= left_c(i) - 1;
          end if;
        end if;

        if expired(i) = '1' then
          valid(i) <= '0';
        end if;

        if edge_ok(i) = '1' and valid(i) = '0' then
          valid(i)  <= '1';
          left_c(i) <= window;
        end if;

        if edge_any(i) = '1' then
          seen_c(i) <= window & '1';
        elsif seen_c(i) /= 0 then
          seen_c(i) <= seen_c(i) - 1;
        end if;
      end loop;

      -- The channels of a trigger are used once
      if fire then
        expired <= NONE;
        cond_ok <= '0';
        for i in 0 to N_CH-1 loop
          if group_c(i) = '1' then
            valid(i) <= '0';
          end if;
        end loop;
      end if;

    end if;
  end process;

end Behavioral;
