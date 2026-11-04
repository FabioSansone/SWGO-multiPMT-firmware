----------------------------------------------------------------------------------
-- Company: INFN NA
-- Engineer: AB SER
-- 
-- Create Date: 22.09.2023 18:27:05
-- Design Name: 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library unisim;
use unisim.vcomponents.all;
use IEEE.NUMERIC_STD.ALL;
use IEEE.std_logic_unsigned.all;


entity SPI_ADC_MS is
	Generic (
		FREQ_DIV: in STD_LOGIC_VECTOR(7 downto 0) := "00100111" --39 for 2.5MHz SCLK [--00000011 (3 starting value)]
	);
    Port ( CLK      : in STD_LOGIC;
           RESET    : in STD_LOGIC;
           
           START    : in STD_LOGIC;
          -- SPI 
           SCLK     : out STD_LOGIC;
           SDI   : in STD_LOGIC;
           CS       : out STD_LOGIC;
           
         -- OUT
           DATA  : out STD_LOGIC_VECTOR (13 downto 0);
           D_Valid  : out STD_LOGIC;
           BUSY     : out STD_LOGIC);
end SPI_ADC_MS;

architecture Behavioral of SPI_ADC_MS is

type state_type is (Attesa, TACQ, CK0, CK1, Fine);
signal STATO : state_type;


signal Start_r          : std_logic;
signal Start_rr         : std_logic;
signal int_SCLK         : std_logic;
signal int_CS         : std_logic;
signal Go               : std_logic;
signal end_Conv         : std_logic;
signal Conta            : std_logic_vector (4 downto 0);

signal Conta_acq    :   integer range 0 to 50;
signal Conta_SCLK   :   integer range 0 to  255; 
signal Shift_Data    : std_logic_vector (13 downto 0);

signal freq_div_int: integer range 0 to 255;

attribute keep : string;
attribute keep of STATO : signal is "true";
attribute keep of int_CS : signal is "true";
attribute keep of int_SCLK : signal is "true";

begin

MMAIN : process (Reset,CLK)
begin
	if (Reset = '1') then
	    Conta_acq <= 0;
        Shift_Data <= (others=>'0');
        int_SCLK <= '0';
        int_CS <= '0'; --Cambio
        D_Valid <= '0';
        BUSY <= '0';
        Conta <= (others => '0');
        DATA <= (others => '0');
        STATO <= Attesa;
        Conta_SCLK <= 0;
        
	elsif rising_edge(CLK) then
        Start_r     <= START;
        Start_rr    <= Start_r;
       
       -- MS
      case STATO is
            -- Red in all directions
        when Attesa =>
            --assegnazione valori segnali
            Conta_acq <= 0;
            Shift_Data <= (others=>'0');
            int_SCLK <= '0';
            int_CS <= '0'; --Cambio
            D_Valid <= '0';
            BUSY <= '0';
            freq_div_int <= to_integer(unsigned(FREQ_DIV));
            Conta_SCLK <= 0;
            --DATA <= (others => '0');
            Conta <= (others => '0');
            --insert logic here
           if Start_r = '1' and Start_rr = '0' then
                STATO <= TACQ;
           else
                STATO <= Attesa;
           end if;
           
        when TACQ =>
            if Conta_acq = 46 then      -- end of acquisition time 46*5 = 230 ns 
                STATO <= CK0;
            else
                STATO <= TACQ;
            end if;
            Shift_Data <= (others=>'0');
            Conta_acq <= Conta_acq +1;
            int_CS <= '1';
            int_SCLK <= '0';
            D_Valid <= '0';
            BUSY <= '1';
            
        when CK0 =>
            --assegnazione valori segnali
            if Conta = 15 then
                STATO <= Fine;
            else
                if Conta_SCLK = freq_div_int then
                    STATO <= CK1;
                    Conta_SCLK <= 0;
                    Conta <= Conta +1;
                    Shift_Data <= Shift_Data(12 downto 0) & SDI;
                else
                    STATO <= CK0;
                    Conta_SCLK <= Conta_SCLK +1;
                end if;
            end if;    
            
            --insert logic here
            int_CS <= '0';
            int_SCLK <= '0';
            
            
        when CK1 =>
            --assegnazione valori segnali
            if Conta_SCLK = freq_div_int  then
                STATO <= CK0;
                Conta_SCLK <= 0;
            else
                STATO <= CK1;
                Conta_SCLK <= Conta_SCLK +1;
            end if;
            
            
            
            
            --insert logic here
            int_CS <= '0';
            int_SCLK <= '1';
            
        when Fine =>
           --assegnazione valori segnali
            STATO <= Attesa;
            int_CS <= '0';
            int_SCLK <= '0'; 
            
            D_Valid <= '1';
            DATA <= Shift_Data;
            BUSY <= '0';
            --insert logic here
        
        when others => -- FINE
           --assegnazione valori segnali
            STATO <= Attesa;
            int_CS <= '0';
            int_SCLK <= '0';
            
            D_Valid <= '0';
            --BUSY <= '0';
            --insert logic here
            
            
      end case;
       
       
                        
        
	end if;
end process;

SCLK <= int_SCLK;
CS <= int_CS;

end Behavioral;

