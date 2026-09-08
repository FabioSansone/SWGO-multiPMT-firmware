----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 28.02.2026 19:03:21
-- Design Name: 
-- Module Name: TOP - Behavioral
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
library UNISIM;
use UNISIM.VComponents.all;

entity eeprom_emulator is

	generic(
	
		ADDR: std_logic_vector(2 downto 0) := "110"
	
	);
	
  	port (
  		clk_sys: in std_logic;
        RST: in std_logic;
        
        -- Segnali dal core WR (dopo il wrapper)
        eeprom_scl_t: in std_logic;    -- Comando SCL (0 o 1)
        eeprom_scl_i: out std_logic;   -- Lettura SCL (sempre '1'? non usato)
        
        eeprom_sda_t: in std_logic;    -- Comando SDA (0 o 1)
        eeprom_sda_i: out std_logic;   -- Lettura SDA (dato da mandare al core)
        
        eeprom_scl_o: in std_logic;    -- NON USATO (sempre '0')
        eeprom_sda_o: in std_logic     -- NON USATO (sempre '0')   
  
    
   );
end eeprom_emulator;

architecture Behavioral of eeprom_emulator is

signal SCL: std_logic;
signal SDA: std_logic;

type eeprom_state is (IDLE, GET_ADDRESS, SEND_ACK, GET_WORD_ADDR, WRITE_DATA, READ_DATA );
signal state: eeprom_state:= IDLE;

constant MEM_SIZE_BYTES : integer := 256;
type mem_array is array(0 to MEM_SIZE_BYTES-1) of std_logic_vector(7 downto 0);
-- memory array con SDBFS inizializzato
-- dimensione: 256 byte (puoi allargarla se vuoi)
signal memory: mem_array := (
    -- 0x00: SDBFS magic + header
    0 => x"53", -- 'S'
    1 => x"44", -- 'D'
    2 => x"42", -- 'B'
    3 => x"46", -- 'F' 
    4 => x"01", -- version / padding
    5 => x"00", -- padding
    6 => x"00", -- padding
    7 => x"00", -- padding

    -- 0x08: directory entry SFP1
    8  => x"00", 9 => x"00", 10 => x"00", 11 => x"20", -- addr_first = 0x20
    12 => x"00",13 => x"00",14 => x"00",15 => x"3F", -- addr_last = 0x3F

    -- 0x10: directory entry SFP2
    16 => x"00",17 => x"00",18 => x"00",19 => x"40", -- addr_first = 0x40
    20 => x"00",21 => x"00",22 => x"00",23 => x"5F", -- addr_last = 0x5F

    -- 0x18: SFP1 data (part number 16 byte)
    24 => x"41", 25 => x"58", 26 => x"47", 27 => x"45", -- 'AXGE'
    28 => x"2D", 29 => x"31", 30 => x"32", 31 => x"35", -- '-125'
    32 => x"34", 33 => x"2D", 34 => x"30", 35 => x"35", -- '4-05'
    36 => x"33", 37 => x"31", 38 => x"00", 39 => x"00", -- '31' + padding

    -- 0x40: SFP2 data (part number 16 byte)
    64 => x"46", 65 => x"54", 66 => x"4C", 67 => x"46", -- 'FTLF'
    68 => x"38", 69 => x"35", 70 => x"31", 71 => x"39", -- '8519'
    72 => x"50", 73 => x"33", 74 => x"42", 75 => x"4E", -- 'P3BN'
    76 => x"4C", 77 => x"00", 78 => x"00", 79 => x"00", -- 'L' + padding

    -- 0x50-0x5F: alpha, deltaTx, deltaRx SFP1 + SFP2 (esempio valori WR)
    80 => x"04", 81 => x"63", 82 => x"5F", 83 => x"A0", -- alpha SFP1
    84 => x"00", 85 => x"00", 86 => x"B5", 87 => x"47", -- deltaTx SFP1
    88 => x"00", 89 => x"02", 90 => x"8F", 91 => x"A3", -- deltaRx SFP1

    92 => x"04", 93 => x"10", 94 => x"8F", 95 => x"40", -- alpha SFP2
    96 => x"00", 97 => x"00", 98 => x"B8", 99 => x"60", -- deltaTx SFP2
    100=> x"00",101=> x"02",102=> x"9C",103=> x"D8", -- deltaRx SFP2

    -- padding fino a 256 byte
    
    others => x"00"
);

signal sda_prev : std_logic;
signal scl_prev : std_logic;

signal data_in: std_logic;
signal data_out: std_logic := '1';
signal data_tri: std_logic := '1';	

signal start_flag: std_logic := '0';
signal stop_flag: std_logic := '0';

signal start_flag_ack: std_logic := '0';
signal stop_flag_ack: std_logic := '0';

signal write_pending: std_logic := '0';
signal read_pending: std_logic := '0';

signal end_write: std_logic := '0';

signal read_mode: std_logic := '0';
signal addr_received: std_logic := '0';
signal master_ack: std_logic := '0';

signal repeat_start: std_logic := '0';
signal first_start: std_logic := '0';

signal bit_counter: integer range 0 to 8;

signal info_reg: std_logic_vector(7 downto 0);

signal word_addr: integer range 0 to 255;  -- Indirizzo di memoria (0-255)
signal temp_addr: std_logic_vector(7 downto 0);  -- Per accumulare i bit dell'indirizzo
signal write_buf: std_logic_vector(7 downto 0);





begin

SCL <= eeprom_scl_t;  -- Il core comanda direttamente SCL

data_in <= eeprom_sda_t;  -- Il dato che il core sta trasmettendo
eeprom_sda_i <= data_out when data_tri = '0' else 'H';  -- Quando parli tu

process(clk_sys)
begin
    if rising_edge(clk_sys) then

        sda_prev <= data_in;
        scl_prev <= SCL;

        -- START
        if scl_prev = '1' and SCL = '1' then
            if sda_prev = '1' and data_in = '0' then
                start_flag <= '1';
            end if;
        end if;

        -- STOP
        if SCL = '1' then
            if sda_prev = '0' and data_in = '1' then
                stop_flag <= '1';
            end if;
        end if;

        -- FSM resetta
        if state /= IDLE then
            start_flag <= '0';
        end if;

        if state = IDLE then
            stop_flag <= '0';
        end if;

    end if;
end process;
    
ack_write_proc: process(SCL)
begin
    if (falling_edge(SCL)) then
        case state is
            when SEND_ACK =>
                data_out <= '0';
                data_tri <= '0';
            when READ_DATA =>
                if bit_counter < 8 then
                    data_out <= memory(word_addr)(7 - bit_counter);
                    data_tri <= '0';
                else
                    data_tri <= '1';
                end if;
            when others =>
                data_tri <= '1';
                data_out <= '1';
        end case;
    end if;
end process;

ack_read_proc: process(SCL)
begin
    if (rising_edge(SCL)) then
        -- Default: resetta master_ack
        master_ack <= '0';
        
        if state = READ_DATA and bit_counter = 8 then
            if data_in = '0' then
                master_ack <= '1';   -- Master vuole altro byte
            else
                master_ack <= '0';  -- Master NACK, fermati
            end if;
        end if;
    end if;
end process;

main: process(RST, SCL)
begin
    if (RST='1') then
        state <= IDLE;
        bit_counter <= 0;
        info_reg <= (others => '0');
        word_addr <= 0;
        temp_addr <= (others => '0');
        write_buf <= (others => '0');
        write_pending <= '0';
        read_pending <= '0';
        end_write <= '0';
        read_mode <= '0';
        addr_received <= '0';
        repeat_start <= '0';
        start_flag_ack <= '0';
        stop_flag_ack <= '0';
        master_ack <= '0';
        
    elsif (rising_edge(SCL)) then
        
        -- Default: resetta gli ACK
        start_flag_ack <= '0';
        stop_flag_ack <= '0';
        
        -- Gestione STOP (priorità alta)
        if stop_flag = '1' then
            state <= IDLE;
            info_reg <= (others => '0');
            word_addr <= 0;
            temp_addr <= (others => '0');
            write_buf <= (others => '0');
            bit_counter <= 0;
            write_pending <= '0';
            read_pending <= '0';
            end_write <= '0';
            read_mode <= '0';
            addr_received <= '0';
            repeat_start <= '0';
            stop_flag_ack <= '1';  -- ACK per stop_flag
        else
            -- Macchina a stati normale
            case state is 
                when IDLE =>
                    if start_flag = '1' then
                        state <= GET_ADDRESS;
                        bit_counter <= 1;                      -- primo bit già ricevuto in questo fronte
                        info_reg <= "0000000" & data_in;       -- memorizza il primo bit in LSB
                        if addr_received='1' then
                            repeat_start <= '1';
                        end if;
                        start_flag_ack <= '1';                 -- consuma start_flag
                    end if;
                    
                when GET_ADDRESS =>
                    info_reg <= info_reg(6 downto 0) & data_in;  -- shift in
                    bit_counter <= bit_counter + 1;
                
                    if bit_counter = 8 then  -- abbiamo accumulato 8 bit (0..7)
                        -- Confrontiamo i primi 7 bit con l'indirizzo EEPROM
                            if info_reg(7 downto 1) = "1010110" then  -- indirizzo 7 bit
                                -- Ultimo bit = RW
                                if info_reg(0) = '1' then
                                    read_mode <= '1';  -- read
                                else
                                    read_mode <= '0';  -- write
                                end if;
                                state <= SEND_ACK;  -- passa all'ACK
                            else
                                state <= IDLE;  -- indirizzo non corrispondente -> ignora
                            end if;
                            bit_counter <= 0;  -- reset per prossimo byte
                    end if;
                
                when SEND_ACK =>
--                    if bit_counter = 0 then
--                        bit_counter <= 1;
--                    else
                        if write_pending='1' then
                            state <= WRITE_DATA;
                            write_pending <= '0';
                        elsif repeat_start='1' then
                            state <= READ_DATA;
                            read_pending <= '0';
                            bit_counter <= 0;
                        elsif end_write='1' then
                            state <= IDLE;
                            end_write <= '0';
                        elsif addr_received='1' then
                            if read_mode='1' then
                                if repeat_start='1' then
                                    state <= READ_DATA;
                                    bit_counter <= 0;
                                else
                                    state <= IDLE;
                                    repeat_start <= '1';
                                end if;
                            else
                                write_buf(0) <= data_in; 
                                state <= WRITE_DATA;
                                bit_counter <= 1;
                            end if;
                            addr_received <= '0';
                        else
                            temp_addr(0) <= data_in;          
                            bit_counter <= 1;
                            state <= GET_WORD_ADDR;
--                            bit_counter <= 0;
                        end if;
--                    end if;
                
                when GET_WORD_ADDR =>
                    temp_addr <= temp_addr(6 downto 0) & data_in;
                    bit_counter <= bit_counter + 1;
                    if (bit_counter = 8) then
                        word_addr <= to_integer(unsigned(temp_addr));
                        addr_received <= '1'; 
                        bit_counter <= 0;
                        temp_addr <= (others => '0');
                        state <= SEND_ACK;
                    end if;
                
                when WRITE_DATA =>
                    write_buf <= write_buf(6 downto 0) & data_in;
                    bit_counter <= bit_counter + 1;
                    
                    if (bit_counter = 8) then
                        memory(word_addr) <= write_buf;
--                        write_buf <= (others => '0');
                        end_write <= '1';  
                        state <= SEND_ACK; 
                        bit_counter <= 0;
                    end if;
                    
                when READ_DATA =>
                    bit_counter <= bit_counter + 1;
                    if bit_counter = 8 then
                        bit_counter <= 0;
                        word_addr <= word_addr + 1;
                        
                        -- master_ack è già stato settato da ack_read_proc
                        -- Lo usiamo solo per decisione, non lo modifichiamo
                        if master_ack='1' then
                            -- Master vuole continuare: rimani in READ_DATA
                            -- master_ack verrà resettato da ack_read_proc
                        else
                            -- Master NACK: fine lettura
                            state <= IDLE;
                            repeat_start <= '0';
                        end if;
                    end if;
                    
                when others =>
                    state <= IDLE;
                    bit_counter <= 0;
            end case;
        end if;
    end if;
end process;

end Behavioral;