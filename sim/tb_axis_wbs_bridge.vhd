library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_axis_wbs_bridge is
end tb_axis_wbs_bridge;

architecture sim of tb_axis_wbs_bridge is

  --------------------------------------------------------------------------
  -- DUT signals
  --------------------------------------------------------------------------
  signal aclk           : std_logic := '0';
  signal aresetn        : std_logic := '0';

  signal axi_tvalid     : std_logic := '0';
  signal axi_tdata      : std_logic_vector(31 downto 0) := (others => '0');
  signal axi_tlast      : std_logic := '0';
  signal axi_tready     : std_logic;

  signal wrs_tx_data_o  : std_logic_vector(31 downto 0);
  signal wrs_tx_valid_o : std_logic;
  signal wrs_tx_dreq_i  : std_logic := '0';
  signal wrs_tx_last_o  : std_logic;
  signal wrs_tx_flush_o : std_logic;

  constant CLK_PERIOD : time := 8 ns;

begin

  --------------------------------------------------------------------------
  -- DUT
  --------------------------------------------------------------------------
  dut : entity work.axis_wbstreamers_bridge
    port map (
      aclk           => aclk,
      aresetn        => aresetn,
      axi_tvalid     => axi_tvalid,
      axi_tdata      => axi_tdata,
      axi_tlast      => axi_tlast,
      axi_tready     => axi_tready,
      wrs_tx_data_o  => wrs_tx_data_o,
      wrs_tx_valid_o => wrs_tx_valid_o,
      wrs_tx_dreq_i  => wrs_tx_dreq_i,
      wrs_tx_last_o  => wrs_tx_last_o,
      wrs_tx_flush_o => wrs_tx_flush_o
    );

  --------------------------------------------------------------------------
  -- Clock generation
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
  -- AXI word sender
  --------------------------------------------------------------------------
  axi_stim_proc : process

    procedure send_axi_word(
      constant data_in : std_logic_vector(31 downto 0);
      constant last_in : std_logic
    ) is
    begin
      axi_tdata  <= data_in;
      axi_tlast  <= last_in;
      axi_tvalid <= '1';

      -- attendo handshake AXI
      loop
        wait until rising_edge(aclk);
        exit when axi_tready = '1';
      end loop;

      -- handshake avvenuto in questo ciclo
      axi_tvalid <= '0';
      axi_tlast  <= '0';
      axi_tdata  <= (others => '0');

      wait until rising_edge(aclk);
    end procedure;

  begin
    axi_tvalid <= '0';
    axi_tdata  <= (others => '0');
    axi_tlast  <= '0';

    wait until aresetn = '1';
    wait until rising_edge(aclk);
    wait until rising_edge(aclk);

    report "TB: invio frame 1 (3 word)" severity note;
    send_axi_word(x"11111111", '0');
    send_axi_word(x"22222222", '0');
    send_axi_word(x"33333333", '1');

    wait for 6 * CLK_PERIOD;

    report "TB: invio frame 2 (2 word)" severity note;
    send_axi_word(x"AAAAAAAA", '0');
    send_axi_word(x"BBBBBBBB", '1');

    wait for 8 * CLK_PERIOD;

    report "TB: invio frame 3 (4 word)" severity note;
    send_axi_word(x"00000001", '0');
    send_axi_word(x"00000002", '0');
    send_axi_word(x"00000003", '0');
    send_axi_word(x"00000004", '1');

    wait for 20 * CLK_PERIOD;

    report "TB finished" severity note;
    wait;
  end process;

  --------------------------------------------------------------------------
  -- WB streamer dreq generator
  -- Chiede una word, poi lascia un ciclo basso, poi di nuovo alto.
  -- Così verifichi bene la semantica "data valid on following clock cycle".
  --------------------------------------------------------------------------
  wr_dreq_proc : process
  begin
    wrs_tx_dreq_i <= '0';

    wait until aresetn = '1';
    wait for 10 * CLK_PERIOD;

    while true loop
      -- richiesta una word
      wait until rising_edge(aclk);
      wrs_tx_dreq_i <= '1';

      -- la richiesta dura 1 ciclo
      wait until rising_edge(aclk);
      wrs_tx_dreq_i <= '0';

      -- pausa di 1 ciclo
      wait until rising_edge(aclk);
    end loop;
  end process;

  --------------------------------------------------------------------------
  -- Monitor AXI handshakes
  --------------------------------------------------------------------------
  axi_monitor_proc : process(aclk)
  begin
    if rising_edge(aclk) then
      if aresetn = '1' then
        if (axi_tvalid = '1' and axi_tready = '1') then
		  report "AXI HANDSHAKE data="
				 & integer'image(to_integer(unsigned(axi_tdata)))
				 & " last="
				 & std_logic'image(axi_tlast);
		end if;
      end if;
    end if;
  end process;

  --------------------------------------------------------------------------
  -- Monitor WR streamer requests
  --------------------------------------------------------------------------
  dreq_monitor_proc : process(aclk)
  begin
    if rising_edge(aclk) then
      if aresetn = '1' then
        if wrs_tx_dreq_i = '1' then
          report "WRS DREQ asserted" severity note;
        end if;
      end if;
    end if;
  end process;

  --------------------------------------------------------------------------
  -- Monitor WR streamer output
  --------------------------------------------------------------------------
  wr_monitor_proc : process(aclk)
  begin
    if rising_edge(aclk) then
      if aresetn = '1' then
        if (wrs_tx_valid_o = '1') then
		  report "WRS OUTPUT data="
				 & integer'image(to_integer(unsigned(wrs_tx_data_o)))
				 & " last="
				 & std_logic'image(wrs_tx_last_o)
				 & " flush="
				 & std_logic'image(wrs_tx_flush_o);
		end if;
      end if;
    end if;
  end process;

  --------------------------------------------------------------------------
  -- Optional checker: valid should not appear unless previous cycle had dreq
  --------------------------------------------------------------------------
  checker_proc : process(aclk)
    variable dreq_prev : std_logic := '0';
  begin
    if rising_edge(aclk) then
      if aresetn = '0' then
        dreq_prev := '0';
      else
        if (wrs_tx_valid_o = '1' and dreq_prev = '0') then
          report "ERROR: wrs_tx_valid_o high without dreq in previous cycle"
            severity error;
        end if;
        dreq_prev := wrs_tx_dreq_i;
      end if;
    end if;
  end process;

end sim;