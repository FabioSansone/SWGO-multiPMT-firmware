----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 25.01.2025 13:54:29
-- Design Name: 
-- Module Name: Trigger_EXT_new - Behavioral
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

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Trigger_EXT is
  port ( 
  
    Reset : in std_logic;
    CLK : in std_logic;
    Trigger_IN : in std_logic;
    EN_Ext_TRG : in std_logic;
    Window : in std_logic_vector(31 downto 0);
    Delay : in std_logic_vector(31 downto 0);
    TRG_Out : out std_logic
  
  );
end Trigger_EXT;

architecture Behavioral of Trigger_EXT is

-- Latch Signals
signal Reset_Latch : std_logic;
signal TRG_Latch : std_logic;

--FSM Signals
type stato is (IDLE_S, DELAY_S, WINDOW_S);
signal state : stato := IDLE_S;
signal next_state : stato;
signal TRG_r : std_logic;
signal TRG_rr : std_logic;

--Window Signals
signal Counter_windows : std_logic_vector(31 downto 0) := (others => '0');
--signal Enable_Counter_w : std_logic;
--signal end_delay : std_logic;
--signal trg_window : std_logic;

--Delay Signals
signal Counter_delays : std_logic_vector(31 downto 0) := (others => '0');
--signal Enable_Counter_d : std_logic ;
--signal end_window : std_logic;
signal start : std_logic;

--signal counter : std_logic_vector(31 downto 0) := (others => '0');


begin

proc_trigger : process(Reset, Reset_Latch, Trigger_IN)
begin

    if Reset_Latch = '1' or Reset = '1' then
        TRG_Latch <= '0';
    elsif rising_edge(Trigger_IN) then
        TRG_Latch <= '1';
    end if;

end process proc_trigger;



proc_state : process(CLK, Reset)
begin

    if Reset = '1' then
        -- Reset FSM
        state <= IDLE_S;
        TRG_r <= '0';
        TRG_rr <= '0';
        --counter <= (others => '0');        
        -- Reset counters
        Counter_delays <= (others => '0');
        Counter_windows <= (others => '0');
        start <= '0';
        --Enable_Counter_d <= '0';
        --Enable_Counter_w <= '0';
        
    elsif rising_edge(CLK) then
        -- Latch trigger signal
        TRG_r <= TRG_Latch;
        TRG_rr <= TRG_r;
        
        
        if TRG_r = '1' and TRG_rr = '0' then
            start <= '1';
        else
            start <= '0';
        end if;
        -- Aggiorna lo stato
        state <= next_state;
        
        if state = DELAY_S then
            Counter_delays <= Counter_delays + 1;
        else
            Counter_delays <= (others => '0');      
        end if;
        
        if state = WINDOW_S then
            Counter_windows <= Counter_windows + 1;
        else
            Counter_windows <= (others => '0');      
        end if;
        
        
       
        
        -- Gestione contatori
--        if Enable_Counter_d = '1' then
--            if Counter_delays < Delay then
--                Counter_delays <= Counter_delays + 1;
--            else
--                Counter_delays <= (others => '0');
--                 Enable_Counter_d <= '0';
--            end if;
--        end if;

--        if Enable_Counter_w = '1' then
--            if Counter_windows < Window then
--                Counter_windows <= Counter_windows + 1;
--            else
--                Counter_windows <= (others => '0');
--                Enable_Counter_w <= '0';
--            end if;
--        end if;
    end if;



end process proc_state;

proc_next_state : process(state, Counter_delays, Counter_windows, start)
begin

    next_state <= state;
--    Enable_Counter_d <= '0';
--    Enable_Counter_w <= '0';
--    Reset_Latch <= '0';
--    TRG_Out <= '0';
    
    
    case(state) is
        when IDLE_S =>
              Reset_Latch <= '0';
--            Enable_Counter_w <= '0';
--            Enable_Counter_d <= '0';
--            Reset_Latch <= '0';
--            TRG_Out <= '0';

            if (start = '1' ) then
--                Enable_Counter_d <= '1';
                  next_state <= DELAY_S;
            else
                next_state <= IDLE_S;
            end if;

     
        when DELAY_S =>
                
              Reset_Latch <= '0';
              if (Counter_delays = Delay) then
                next_state <= WINDOW_S;
             else
                next_state <= DELAY_S;
             end if;
             
             
            
--            if Counter_delays < Delay then             
--                Enable_Counter_w <= '0';
--                Enable_Counter_d <= '1';
--                TRG_Out <= '0';
--            else
--                next_state <= WINDOW_S;
--                Enable_Counter_w <= '1';
--                Enable_Counter_d <= '0';
--                TRG_Out <= '0';
--            end if;
            
            

                    
        when WINDOW_S =>   
        
            Reset_Latch <= '1';
            if (Counter_windows = Window) then
                next_state <= IDLE_S;
            else
                next_state <= WINDOW_S;
            end if;
            
   
            
            
           
--            if Counter_windows < Window then
--                Reset_Latch <= '0';               
--                TRG_Out <= '1';
--            else
--                next_state <= IDLE_S;
--                Enable_Counter_w <= '0';
--                TRG_Out <= '0';
--                Reset_Latch <= '1';
--            end if;
            
       
       when others =>
            -- Stato non definito, torniamo a IDLE_S
            next_state <= IDLE_S;
--            Enable_Counter_w <= '0';
--            Enable_Counter_d <= '0';
            Reset_Latch <= '1';
--            TRG_Out <= '0';
             
            
    
    end case;


            


end process proc_next_state;

TRG_OUT <= '1' when state = WINDOW_S else '0';


end Behavioral;