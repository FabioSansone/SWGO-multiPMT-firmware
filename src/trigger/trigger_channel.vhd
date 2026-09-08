----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 01/08/2026 09:15:26 AM
-- Design Name: 
-- Module Name: trigger_channel - Behavioral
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
use IEEE.STD_LOGIC_unsigned.ALL;
use IEEE.STD_LOGIC_arith.ALL;
use IEEE.std_logic_unsigned.all;
library UNISIM;
use UNISIM.VComponents.all;  

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity trigger_channel is

    generic (
        add : STD_LOGIC_vector(4 downto 0) := "00000"
    );
  port ( 
  
           CLK_OUT 			: in  STD_LOGIC_vector(6 downto 0);
           channel_event 	: out  STD_LOGIC_vector(78 downto 0); --Cambio
           flag_event 		: out  STD_LOGIC;
		   flag_clean 		: in  STD_LOGIC;
           RESET 				: in  STD_LOGIC;
		   set_ritardo 		: in STD_LOGIC_VECTOR (7 downto 0):=x"f0";
		   time_p 			: in STD_LOGIC;
		   time_n 			: in STD_LOGIC;
           corse 				: in  STD_LOGIC_vector(27 downto 0);
           Time_16bit 				: in  STD_LOGIC_vector(15 downto 0);
		   pps					: in STD_LOGIC;
           eventi_contati 	: out  STD_LOGIC_vector(15 downto 0);
		   Pulser				: in  STD_LOGIC;
           ch_enable 		: in  STD_LOGIC:='0';
           rate_enable		: in STD_LOGIC:='0';
           
           num_ch_triggered	: in std_logic_vector(3 downto 0)
           
  
  );
end trigger_channel;

architecture Behavioral of trigger_channel is

--===================================================================================
-- 						COSTANTI & SEGNALI
--===================================================================================
signal time_t : std_logic :='0';
signal timeandtime_ready : std_logic :='0';
signal time_ready : std_logic :='0';
signal DATO_ENERGIA : std_logic_vector(13 downto 0) ;	
signal DATO_TEMPO : std_logic_vector(59 downto 0) ;
signal valid_time : std_logic ;
signal Trg_INr 	: std_logic ;
signal Trg_INr_gate 	: std_logic ;
signal Time_o_Pulser 	: std_logic ;
signal eventi_letti : std_logic_vector(15 downto 0) ;
signal Durata_H_TRG : std_logic_vector(7 downto 0) ;
signal CH_Disable  :   std_logic;
signal RESET_EN : std_logic;

signal flag_event_r : std_logic;
signal flag_event_copy : std_logic;

--signal valid_gate_r: std_logic;
--signal valid_gate_rr: std_logic;

attribute keep : string;
attribute keep of time_t : signal is "true";
attribute keep of Time_o_Pulser : signal is "true";

signal num_ch_triggered_int: std_logic_vector(13 downto 0) := (others => '0');

signal channel_active : std_logic;



-----fsm--------
type stato is (aspetta, valida);
signal state, next_state : stato;
----------------
begin


--===================================================================================
-- 						Buffer differenziale
--===================================================================================
--   IBUFDS_IBUFDISABLE_inst_trg : IBUFDS_IBUFDISABLE
--   generic map (
--      DIFF_TERM => "TRUE", -- Differential Termination 
--      IBUF_LOW_PWR => "FALSE", -- Low power (TRUE) vs. performance (FALSE) setting for referenced I/O standards
--      --IOSTANDARD => "DIFF_HSTL_II_18", -- Specify the input I/O standard
--      USE_IBUFDISABLE => "FALSE") -- Set to "TRUE" to enable IBUFDISABLE feature
--   port map (
--      O => time_t,  -- Buffer output
--      I => time_p,  -- Diff_p buffer input (connect directly to top-level port)
--      IB => time_n, -- Diff_n buffer input (connect directly to top-level port)
--      IBUFDISABLE => '0'--CH_Disable -- Buffer disable input, high=disable
--   );

channel_active <= ch_enable or rate_enable;
RESET_EN <= RESET or CH_Disable;--(not ch_enable); -- provare

process(CLK_OUT(0), RESET_EN)
begin
    if (RESET_EN = '1') then
        num_ch_triggered_int <= (others => '0');

    elsif rising_edge(CLK_OUT(0)) then

        if state = aspetta then

            if num_ch_triggered = "1111" then
                num_ch_triggered_int <= "11111111111111";

            elsif num_ch_triggered /= "0000" then
                num_ch_triggered_int <= "0000000000" & num_ch_triggered;

            end if;

        end if;

    end if;
end process;

--===================================================================================
-- 						Energia
--===================================================================================
Time_o_Pulser <= (time_p)  when (rate_enable = '1' or ch_enable = '1') else '0';-- Nuovo -- when (ch_enable = '1') else '0';   --provare
--Time_o_Pulser <= ((time_t and gate_star)  or (Pulser and gate_pulser));-- Nuovo -- when (ch_enable = '1') else '0';   --provare
--Time_o_Pulser <= (time_t or Pulser) and  ch_enable;
timeandtime_ready<= Time_o_Pulser and time_ready;


process( CLK_OUT(0) ) is
	begin
	  if (rising_edge (CLK_OUT(0))) then
	       CH_Disable <= not channel_active;
	  end if;
	end process;



--===================================================================================
-- 						Tempo
--===================================================================================

Inst_blocco_time : entity work.blocco_time
--GENERIC MAP(
--	posizione_x=>posizione_x,
--	posizione_y=>posizione_y)
 PORT MAP(
	 time_sig => Time_o_Pulser,--time_t,
	 CLK_OUT => CLK_OUT,
	 reset => RESET_EN,
	 time_ready => time_ready,
	 set_ritardo=>set_ritardo,
	 corse_in => corse,
	 Time_16bit => Time_16bit,
	 time_out => DATO_TEMPO,
	 out_valid => valid_time
);

--===================================================================================
-- 						Generazione evento
--===================================================================================

comb : process(state,valid_time,flag_clean)
begin
	case state is
		when aspetta =>
				if (valid_time = '1' and ch_enable = '1') then
					next_state <= valida;
				else
					next_state <= aspetta;
				end if;
	
						
		when valida =>
				if (flag_clean = '1') then
					next_state <= aspetta;
				else 
					next_state <= valida;
				end if;
	end case;			
end process;

ck : process(CLK_OUT(0),RESET_EN)
begin
	if(RESET_EN='1')then
		state<=aspetta;
		flag_event<='0';
		flag_event_copy <= '0';
		channel_event(57 downto 0)<=(others => '0'); --Cambio
		channel_event(78 downto 63)<=(others => '0'); --Cambio
	elsif(rising_edge(CLK_OUT(0)))then	
		if(state=aspetta)then
		flag_event<='0';
		flag_event_copy <= '0';
			if(valid_time='1')then
				channel_event(57 downto 14)<=DATO_TEMPO(43 downto 0); --Cambio
				channel_event(78 downto 63)<=DATO_TEMPO(59 downto 44); --Cambio
				channel_event(13 downto 0)<=num_ch_triggered_int; --Valore di default all'energia del trigger
			end if;

			
		elsif(state=valida)then
			flag_event<='1';
			flag_event_copy <= '1';	
		end if;
			state<=next_state;
	end if;
end process;	

--===================================================================================
-- 						Contatore eventi
--===================================================================================

contatore_eventi : process(CLK_OUT(0),RESET_EN)
begin
	if(RESET_EN='1')then
		eventi_letti(15 downto 0)<=x"0000";
		eventi_contati<=X"0000";
		Durata_H_TRG <= ( others => '0');
		Trg_INr <='0';
	elsif(rising_edge(CLK_OUT(0)))then
	       Trg_INr <= Time_o_Pulser;--time_t or Pulser;
		
		if(pps='1')then
			eventi_contati<=eventi_letti;
			eventi_letti<=x"0000";
		elsif ((valid_time='1') and (rate_enable = '1') and (eventi_letti < X"FFFE")) then
			eventi_letti<=eventi_letti+1;
		elsif Durata_H_TRG = 255 then -- Se sempre alto
		    eventi_letti<=x"FFFF";
		end if;	
-- Comparatore Sempre alto pone a FFFF
		if Trg_INr = '0' then
					Durata_H_TRG <=( others => '0');
		elsif  Durata_H_TRG < 255 then 
					Durata_H_TRG <= Durata_H_TRG + 1;
		end if;			
		
	end if;
end process;





--===================================================================================
-- 						Indirizzo del canale
--===================================================================================
channel_event(62 downto 58)<=add; --Cambio


end Behavioral;
