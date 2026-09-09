library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_trigger_out_generation is
end tb_trigger_out_generation;

architecture Behavioral of tb_trigger_out_generation is

    -- Component Declaration
    component trigger_out_generation is
        generic(
            numero_canali : integer := 8
        );
        port (
            clk            : in std_logic;
            rst            : in std_logic;
            flag_event     : in std_logic_vector(numero_canali-1 downto 0);
            trigger_time_ch : in std_logic_vector(numero_canali-2 downto 0);
            multiplicity   : in std_logic_vector(numero_canali-2 downto 0);
            trg_out        : out std_logic
        );
    end component;

    -- Constants
    constant CLK_PERIOD : time := 10 ns;
    
    -- Test signals
    signal clk           : std_logic := '0';
    signal rst           : std_logic := '1';
    signal flag_event    : std_logic_vector(7 downto 0);
    signal trigger_time_ch : std_logic_vector(6 downto 0);
    signal multiplicity  : std_logic_vector(6 downto 0);
    signal trg_out       : std_logic;
    
    -- Expected results
    type test_case_t is record
        multiplicity   : std_logic_vector(6 downto 0);
        trigger_time_ch : std_logic_vector(6 downto 0);
        expected       : std_logic;
        description    : string(1 to 40);
    end record;
    
    type test_array_t is array (natural range <>) of test_case_t;
    
    constant TEST_CASES : test_array_t := (
        -- Test 1: SUCCESSO - canali 0,2,4 selezionati e triggerati
        ("1010101", "1010101", '1', "Canali 0,2,4 selezionati e triggerati   "),
        
        -- Test 2: FALLIMENTO - troppi canali triggerati
        ("1010101", "1010111", '0', "Troppi canali triggerati                "),
        
        -- Test 3: FALLIMENTO - meno canali triggerati
        ("1010101", "1010100", '0', "Meno canali triggerati                  "),
        
        -- Test 4: FALLIMENTO - canali diversi
        ("1010101", "1010011", '0', "Canali diversi                          "),
        
        -- Test 5: SUCCESSO - singolo canale (canale 3)
        ("0001000", "0001000", '1', "Singolo canale 3                        "),
        
        -- Test 6: FALLIMENTO - nessun canale selezionato
        ("0000000", "0001000", '0', "Nessun canale in multiplicity           "),
        
        -- Test 7: SUCCESSO - tutti i canali (7 canali)
        ("1111111", "1111111", '1', "Tutti i 7 canali                        "),
        
        -- Test 8: SUCCESSO - canali 1,3,5
        ("0101010", "0101010", '1', "Canali 1,3,5 selezionati e triggerati   ")
    );

begin

    -- Clock generation
    clk <= not clk after CLK_PERIOD / 2;
    
    -- Unit Under Test instantiation
    uut: trigger_out_generation
        generic map (
            numero_canali => 8
        )
        port map (
            clk => clk,
            rst => rst,
            flag_event => flag_event,
            trigger_time_ch => trigger_time_ch,
            multiplicity => multiplicity,
            trg_out => trg_out
        );
    
    -- Test process
    stimulus: process
        variable test_num : integer := 0;
        variable errors   : integer := 0;
    begin
        -- Initial reset
        rst <= '1';
        wait for CLK_PERIOD * 2;
        rst <= '0';
        wait for CLK_PERIOD;
        
        report "=== INIZIO TESTBENCH ===";
        
        -- Run all test cases
        for i in TEST_CASES'range loop
            test_num := test_num + 1;
            
            -- Apply test vectors
            multiplicity <= TEST_CASES(i).multiplicity;
            trigger_time_ch <= TEST_CASES(i).trigger_time_ch;
            flag_event <= (others => '0');  -- Not used in your design
            
            -- Wait for clock edge
            wait until rising_edge(clk);
            wait for 1 ns;  -- Small delta for output to settle
            
            -- Check result
            if trg_out /= TEST_CASES(i).expected then
                report "TEST " & integer'image(test_num) & " FALLITO: " & 
                       TEST_CASES(i).description & 
                       " - Atteso: " & std_logic'image(TEST_CASES(i).expected) & 
                       ", Ottenuto: " & std_logic'image(trg_out)
                       severity error;
                errors := errors + 1;
            else
                report "TEST " & integer'image(test_num) & " PASSATO: " & 
                       TEST_CASES(i).description
                       severity note;
            end if;
            
            -- Wait between tests
            wait for CLK_PERIOD;
        end loop;
        
        -- Summary
        report "=== FINE TESTBENCH ===";
        report "Test eseguiti: " & integer'image(test_num);
        report "Errori trovati: " & integer'image(errors);
        
        if errors = 0 then
            report "TUTTI I TEST SONO PASSATI!" severity note;
        else
            report "TEST FALLITI: " & integer'image(errors)  severity error;
        end if;
        
        -- End simulation
        wait;
    end process;
    

end Behavioral;