library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_wbstreamers_axis_bridge is
end tb_wbstreamers_axis_bridge;

architecture sim of tb_wbstreamers_axis_bridge is

  --------------------------------------------------------------------------
  -- DUT signals
  --------------------------------------------------------------------------
  signal aclk           : std_logic := '0';
  signal aresetn        : std_logic := '0';

  signal axi_tvalid     : std_logic;
  signal axi_tdata      : std_logic_vector(31 downto 0);
  signal axi_tlast      : std_logic;
  signal axi_tready     : std_logic := '0';

  signal wrs_rx_data_i  : std_logic_vector(31 downto 0) := (others => '0');
  signal wrs_rx_valid_i : std_logic := '0';
  signal wrs_rx_first_i : std_logic := '0';
  signal wrs_rx_last_i  : std_logic := '0';
  signal wrs_rx_dreq_o  : std_logic;

  constant CLK_PERIOD : time := 8 ns;

  --------------------------------------------------------------------------
  -- Utility
  --------------------------------------------------------------------------
  function slv_to_hex_string(slv : std_logic_vector) return string is
    constant hexchars : string := "0123456789ABCDEF";
    variable result   : string(1 to slv'length / 4);
    variable nibble   : std_logic_vector(3 downto 0);
  begin
    for i in 0 to (slv'length / 4) - 1 loop
      nibble := slv(slv'length - 1 - i*4 downto slv'length - 4 - i*4);
      result(i + 1) := hexchars(to_integer(unsigned(nibble)) + 1);
    end loop;
    return result;
  end function;

begin

  --------------------------------------------------------------------------
  -- DUT
  --------------------------------------------------------------------------
  dut : entity work.wbstreamers_axis_bridge
    port map (
      aclk           => aclk,
      aresetn        => aresetn,
      axi_tvalid     => axi_tvalid,
      axi_tdata      => axi_tdata,
      axi_tlast      => axi_tlast,
      axi_tready     => axi_tready,
      wrs_rx_data_i  => wrs_rx_data_i,
      wrs_rx_valid_i => wrs_rx_valid_i,
      wrs_rx_first_i => wrs_rx_first_i,
      wrs_rx_last_i  => wrs_rx_last_i,
      wrs_rx_dreq_o  => wrs_rx_dreq_o
    );

  --------------------------------------------------------------------------
  -- Clock
  --------------------------------------------------------------------------
  clk_proc : process
  begin
    while true loop
      aclk <= '0';
      wait for CLK_PERIOD / 2;
      aclk <= '1';
      wait for CLK_PERIOD / 2;
    end loop;
  end process;

  --------------------------------------------------------------------------
  -- Reset
  --------------------------------------------------------------------------
  rst_proc : process
  begin
    aresetn <= '0';
    wait for 5 * CLK_PERIOD;
    wait until rising_edge(aclk);
    aresetn <= '1';
    wait;
  end process;

  --------------------------------------------------------------------------
  -- WB streamer stimulus
  -- Important: data is accepted by DUT only if wrs_rx_dreq_o was high in the
  -- previous cycle (due to internal delayed dreq logic).
  --------------------------------------------------------------------------
  wb_stim_proc : process

    procedure send_wb_word(
      constant data_in  : std_logic_vector(31 downto 0);
      constant first_in : std_logic;
      constant last_in  : std_logic
    ) is
    begin
      -- aspetto che il bridge dica che potrà accettare una word nel ciclo dopo
      loop
        wait until rising_edge(aclk);
        exit when wrs_rx_dreq_o = '1';
      end loop;

      -- nel ciclo successivo presento la word valida
      wait until rising_edge(aclk);
      wrs_rx_data_i  <= data_in;
      wrs_rx_valid_i <= '1';
      wrs_rx_first_i <= first_in;
      wrs_rx_last_i  <= last_in;

      -- impulso di 1 ciclo
      wait until rising_edge(aclk);
      wrs_rx_data_i  <= (others => '0');
      wrs_rx_valid_i <= '0';
      wrs_rx_first_i <= '0';
      wrs_rx_last_i  <= '0';
    end procedure;

  begin
    wrs_rx_data_i  <= (others => '0');
    wrs_rx_valid_i <= '0';
    wrs_rx_first_i <= '0';
    wrs_rx_last_i  <= '0';

    wait until aresetn = '1';
    wait until rising_edge(aclk);
    wait until rising_edge(aclk);

    ------------------------------------------------------------------------
    -- TEST 1: single-word frame
    ------------------------------------------------------------------------
    report "TEST 1: single-word WB frame" severity note;
    send_wb_word(x"11111111", '1', '1');

    wait for 8 * CLK_PERIOD;

    ------------------------------------------------------------------------
    -- TEST 2: 3-word frame, AXI always ready
    ------------------------------------------------------------------------
    report "TEST 2: three-word WB frame, AXI always ready" severity note;
    send_wb_word(x"AAAA0001", '1', '0');
    send_wb_word(x"AAAA0002", '0', '0');
    send_wb_word(x"AAAA0003", '0', '1');

    wait for 10 * CLK_PERIOD;

    ------------------------------------------------------------------------
    -- TEST 3: AXI backpressure during outgoing transfer
    ------------------------------------------------------------------------
    report "TEST 3: AXI backpressure" severity note;
    send_wb_word(x"BBBB0001", '1', '0');
    send_wb_word(x"BBBB0002", '0', '0');
    send_wb_word(x"BBBB0003", '0', '1');

    wait for 10 * CLK_PERIOD;

    ------------------------------------------------------------------------
    -- TEST 4: two back-to-back frames
    ------------------------------------------------------------------------
    report "TEST 4: two back-to-back frames" severity note;
    send_wb_word(x"CCCC0001", '1', '0');
    send_wb_word(x"CCCC0002", '0', '1');

    send_wb_word(x"DDDD0001", '1', '0');
    send_wb_word(x"DDDD0002", '0', '0');
    send_wb_word(x"DDDD0003", '0', '1');

    wait for 12 * CLK_PERIOD;

    ------------------------------------------------------------------------
    -- TEST 5: more words to exercise FIFO filling
    ------------------------------------------------------------------------
    report "TEST 5: longer burst" severity note;
    send_wb_word(x"00000001", '1', '0');
    send_wb_word(x"00000002", '0', '0');
    send_wb_word(x"00000003", '0', '0');
    send_wb_word(x"00000004", '0', '0');
    send_wb_word(x"00000005", '0', '0');
    send_wb_word(x"00000006", '0', '1');

    wait for 30 * CLK_PERIOD;

    report "TB completed" severity note;
    wait;
  end process;

  --------------------------------------------------------------------------
  -- AXI ready generation
  --------------------------------------------------------------------------
  axi_ready_proc : process
  begin
    axi_tready <= '0';

    wait until aresetn = '1';

    ------------------------------------------------------------------------
    -- phase 1: always ready
    ------------------------------------------------------------------------
    wait until rising_edge(aclk);
    axi_tready <= '1';
    wait for 30 * CLK_PERIOD;

    ------------------------------------------------------------------------
    -- phase 2: periodic stalls
    ------------------------------------------------------------------------
    while now < 2200 ns loop
      wait until rising_edge(aclk);
      axi_tready <= '1';

      wait until rising_edge(aclk);
      axi_tready <= '1';

      wait until rising_edge(aclk);
      axi_tready <= '0';

      wait until rising_edge(aclk);
      axi_tready <= '0';
    end loop;

    axi_tready <= '1';
    wait;
  end process;

  --------------------------------------------------------------------------
  -- Monitors
  --------------------------------------------------------------------------
  wb_monitor_proc : process(aclk)
  begin
    if rising_edge(aclk) then
      if aresetn = '1' then
        if wrs_rx_valid_i = '1' then
          report "WB INPUT   data=0x"
                 & slv_to_hex_string(wrs_rx_data_i)
                 & " first="
                 & std_logic'image(wrs_rx_first_i)
                 & " last="
                 & std_logic'image(wrs_rx_last_i)
                 & " dreq="
                 & std_logic'image(wrs_rx_dreq_o)
                 severity note;
        end if;
      end if;
    end if;
  end process;

  dreq_monitor_proc : process(aclk)
  begin
    if rising_edge(aclk) then
      if aresetn = '1' then
        if wrs_rx_dreq_o = '1' then
          report "WB DREQ asserted" severity note;
        end if;
      end if;
    end if;
  end process;

  axi_monitor_proc : process(aclk)
  begin
    if rising_edge(aclk) then
      if aresetn = '1' then
        if axi_tvalid = '1' then
          report "AXI OUT    data=0x"
                 & slv_to_hex_string(axi_tdata)
                 & " last="
                 & std_logic'image(axi_tlast)
                 & " ready="
                 & std_logic'image(axi_tready)
                 severity note;
        end if;

        if axi_tvalid = '1' and axi_tready = '1' then
          report "AXI HS     data=0x"
                 & slv_to_hex_string(axi_tdata)
                 & " last="
                 & std_logic'image(axi_tlast)
                 severity note;
        end if;
      end if;
    end if;
  end process;

  --------------------------------------------------------------------------
  -- Checkers
  --------------------------------------------------------------------------

  -- Checker 1:
  -- When AXI valid is high and ready is low, data and last must remain stable.
  axi_hold_checker_proc : process(aclk)
    variable prev_valid : std_logic := '0';
    variable prev_ready : std_logic := '0';
    variable prev_data  : std_logic_vector(31 downto 0) := (others => '0');
    variable prev_last  : std_logic := '0';
  begin
    if rising_edge(aclk) then
      if aresetn = '0' then
        prev_valid := '0';
        prev_ready := '0';
        prev_data  := (others => '0');
        prev_last  := '0';
      else
        if (prev_valid = '1' and prev_ready = '0') then
          assert axi_tvalid = '1'
            report "ERROR: AXI valid dropped while ready was low"
            severity error;

          assert axi_tdata = prev_data
            report "ERROR: AXI data changed while valid=1 and ready=0"
            severity error;

          assert axi_tlast = prev_last
            report "ERROR: AXI last changed while valid=1 and ready=0"
            severity error;
        end if;

        prev_valid := axi_tvalid;
        prev_ready := axi_tready;
        prev_data  := axi_tdata;
        prev_last  := axi_tlast;
      end if;
    end if;
  end process;

  -- Checker 2:
  -- last should only be meaningful when valid is high
  axi_last_checker_proc : process(aclk)
  begin
    if rising_edge(aclk) then
      if aresetn = '1' then
        if axi_tlast = '1' then
          assert axi_tvalid = '1'
            report "ERROR: AXI last high while valid low"
            severity error;
        end if;
      end if;
    end if;
  end process;

end sim;