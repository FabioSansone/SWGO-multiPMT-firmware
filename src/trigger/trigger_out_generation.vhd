----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04.04.2025 15:39:13
-- Design Name: 
-- Module Name: trigger_out_generation - Behavioral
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

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity trigger_out_generation is

    generic(
    
        numero_canali : integer := 8;
        window_cycles : integer := 6    -- finestra di default, usata quando window_sel = 0
    );
    
  port (
  
    clk: in std_logic;
    rst : in std_logic;
    trigger_time_ch : in std_logic_vector(numero_canali-2 downto 0);
    multiplicity : in std_logic_vector(numero_canali-1 downto 0);   
    -- Finestra di coincidenza in cicli da 5 ns (RC reg15 bit 15..9); 0 = window_cycles.
    window_sel : in std_logic_vector(6 downto 0) := (others => '0');
    trg_out : out std_logic;
    num_ch_triggered: out std_logic_vector(3 downto 0)
 
  
   );
end trigger_out_generation;

architecture Behavioral of trigger_out_generation is

--function count_trigger_ch(trigger_time_ch : std_logic_vector) return integer is 
--    variable count : integer := 0;
--    begin
        
--        for i in trigger_time_ch'range loop       
--            case trigger_time_ch(i) is
--                when '1' => 
--                    count := count+1;
--                when others =>
--                    count := count+0;
--            end case;                 
--        end loop;
        
--        return count; 

--end count_trigger_ch;


--function count_multi_rc(multiplicity : std_logic_vector) return integer is 
--    variable count : integer := 0;
--    begin
        
--        for i in multiplicity'range loop       
--            case multiplicity(i) is
--                when '1' => 
--                    count := count+1;
--                when others =>
--                    count := count+0;
--            end case;       
--        end loop;
--        return count;

--end count_multi_rc;

--function count_ones(vector : std_logic_vector) return integer is 
--    variable count : integer := 0;
--    begin
--        for i in vector'range loop       
--            if vector(i) = '1' then
--                count := count + 1;
--            end if;                 
--        end loop;
--        return count; 
--    end function;

--signal channel_triggered : integer := 0;
--signal selected_multiplicity : integer := 0;
--signal trigger_time_ch_reg : std_logic_vector(numero_canali-2 downto 0);
--signal multiplicity_reg : std_logic_vector(numero_canali-2 downto 0);

--signal count_active : integer := 0;
--signal threshold_int : integer;

signal trigger_mask : std_logic_vector(numero_canali-2 downto 0) := (others => '0');
signal window_cnt   : integer range 0 to 127 := 0;
signal window_len   : integer range 1 to 127 := window_cycles;  -- finestra richiesta
signal window_len_r : integer range 1 to 127 := window_cycles;  -- finestra della coincidenza in corso
signal window_active : std_logic := '0';

begin


-- Finestra richiesta dal registro, registrata (0 = default del generic)
window_reg: process(clk)
begin
	if rising_edge(clk) then
		if unsigned(window_sel) = 0 then
			window_len <= window_cycles;
		else
			window_len <= to_integer(unsigned(window_sel));
		end if;
	end if;
end process window_reg;


main: process(clk, rst)
    variable count_multi : integer;
    variable count_trigger : integer;
    variable trigger_eval : std_logic_vector(numero_canali-2 downto 0);
	begin
		if rst = '1' then 
			    trg_out <= '0';
				num_ch_triggered <= (others => '0');
				trigger_mask <= (others => '0');
				window_cnt <= 0;
				window_active <= '0';
				
		elsif rising_edge(clk) then
			count_multi := 0;
			count_trigger := 0;
			trigger_eval := trigger_mask;
			
			trg_out <= '0';
			num_ch_triggered <= (others => '0');
			
	
			
			if (window_active = '0') then
				if trigger_time_ch /= (trigger_time_ch'range => '0') then
					trigger_mask <= trigger_time_ch;
					window_active <= '1';
					window_cnt <= 1;
					window_len_r <= window_len;   -- la finestra non cambia a coincidenza aperta
				end if;
			
			else
				trigger_eval := trigger_mask or trigger_time_ch;
				trigger_mask <= trigger_eval;
				
				if (window_cnt >= window_len_r) then
					window_active <= '0';
					window_cnt <= 0;
					trigger_mask <= (others => '0');
					
							
					for i in 0 to numero_canali-2 loop  -- Da 0 a 6 (7 bit)
						if multiplicity(i) = '1' then
							count_multi := count_multi + 1;
						end if;
					end loop;
					
					for i in 0 to numero_canali-2 loop  -- Da 0 a 6 (7 bit)
						if trigger_eval(i) = '1' then
							count_trigger := count_trigger + 1;
						end if;
					end loop;
					
					if (multiplicity(7) = '0') then
						if (count_trigger > 0 and count_multi > 0 ) and 
						   (count_trigger >= count_multi) then-- and 
						   --(multiplicity = trigger_time_ch) then
							trg_out <= '1';
							num_ch_triggered <= std_logic_vector(to_unsigned(count_trigger, 4));
						else
							trg_out <= '0';
							num_ch_triggered <= (others => '0');
						end if;
					elsif (multiplicity(7) = '1') then
						if (count_trigger > 0 and count_multi > 0) and 
						   (trigger_eval = multiplicity(6 downto 0)) then --and
						   --(trigger_time_ch = multiplicity(6 downto 0)) then-- and 
						   --(multiplicity = trigger_time_ch) then
							trg_out <= '1';
							num_ch_triggered <= std_logic_vector(to_unsigned(count_trigger, 4));
						else
							trg_out <= '0';
							num_ch_triggered <= (others => '0');
						end if;   
				   end if;
				
				else
					window_cnt <= window_cnt + 1;
			
			
			end if;
		end if;
	end if;
end process main;




















--sync : process(clk)
--begin
    
--    if (rst = '1') then
--            trigger_time_ch_reg <= (others => '0');
--            multiplicity_reg    <= (others => '0');
--            trg_out         <= '0';
--    elsif rising_edge(clk) then
--            trigger_time_ch_reg <= trigger_time_ch;
--            multiplicity_reg    <= multiplicity;
--            trg_out        <= trg_out_reg;
--    end if;

--end process sync;

--trigger_process: process(trigger_time_ch_reg, multiplicity_reg)

--variable channel_triggered    : integer;
--variable selected_multiplicity : integer;
--begin
    
   
--    channel_triggered := count_ones(trigger_time_ch_reg);
--    selected_multiplicity := count_ones(multiplicity_reg);
    
--    if (channel_triggered > 1 and channel_triggered = selected_multiplicity and trigger_time_ch_reg = multiplicity_reg) then
--        trg_out_reg <= '1';
--    else
--        trg_out_reg <= '0';
--    end if;



--end process trigger_process;



--main_trg_out : process(clk)

--begin

--    if rising_edge(clk) then
--        threshold_int <= to_integer(unsigned(threshold));
    
--        if (rst = '1') then
        
--            trg_out <= '0';
--            count_active <= 0;
        
--        else
--            count_active <= 0;
--            for i in 0 to numero_canali-1 loop
            
--                if trigger_time_ch(i) = '1' then
--                        count_active <= count_active + 1;
--                end if;
            
--            end loop;
            
            
--            if count_active >= threshold_int then
--               trg_out <= '1';
--            else
--               trg_out <= '0';
--            end if;
            
        
--        end if;
    
--    end if;


--end process main_trg_out;


--trg_out <= trigger_time_ch(6) and trigger_time_ch(0) and trigger_time_ch(2) and trigger_time_ch(4);


end Behavioral;
