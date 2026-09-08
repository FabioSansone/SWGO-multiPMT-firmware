----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 12.02.2025 16:14:21
-- Design Name: 
-- Module Name: synchronizer - Behavioral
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
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity synchronizer is
  port (
  
        clk: in std_logic;
        rst_in : in std_logic;
        rst_out : out std_logic
 
  
   );
end synchronizer;

architecture Behavioral of synchronizer is

signal rst_out_0 : std_logic;
signal rst_out_1 : std_logic;


begin


first_FF : process(clk)
begin

    if rising_edge(clk) then
        rst_out_0 <= rst_in;
    end if;


end process first_FF;


second_FF : process(clk)
begin

    if rising_edge(clk) then
        rst_out_1 <= rst_out_0;
    end if;


end process second_FF;

rst_out <= rst_out_1;

end Behavioral;
