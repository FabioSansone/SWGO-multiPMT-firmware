library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity spi_flash_emulator is
    port (
        clk      : in  std_logic;  -- clock FPGA
        rst      : in  std_logic;  -- reset

        spi_cs_n : in  std_logic;  -- chip select
        spi_sck  : in  std_logic;  -- SPI clock
        spi_mosi : in  std_logic;  -- master out, slave in
        spi_miso : out std_logic   -- master in, slave out
    );
end entity;

architecture rtl of spi_flash_emulator is

-- =========================
-- Flash Parameters
-- =========================
constant FLASH_SIZE : integer := 65536; -- 64 KB sintetizzabile

-- JEDEC ID M25P128
constant JEDEC_ID : std_logic_vector(23 downto 0) := x"202018";

-- SPI Commands
constant CMD_WREN  : std_logic_vector(7 downto 0) := x"06";
constant CMD_WRDI  : std_logic_vector(7 downto 0) := x"04";
constant CMD_RDID  : std_logic_vector(7 downto 0) := x"9F";
constant CMD_RDSR  : std_logic_vector(7 downto 0) := x"05";
constant CMD_READ  : std_logic_vector(7 downto 0) := x"03";
constant CMD_FAST  : std_logic_vector(7 downto 0) := x"0B";
constant CMD_PP    : std_logic_vector(7 downto 0) := x"02";
constant CMD_SE    : std_logic_vector(7 downto 0) := x"D8";
constant CMD_BE    : std_logic_vector(7 downto 0) := x"C7";
constant CMD_DP    : std_logic_vector(7 downto 0) := x"B9";
constant CMD_RES   : std_logic_vector(7 downto 0) := x"AB";

type state_type is (
    IDLE,
    CMD,
    ADDR,
    DUMMY,
    READ_DATA,
    READ_ID,
    READ_STATUS,
    PROGRAM,
    POWERDOWN
);

signal state : state_type := IDLE;

-- SPI edge detect
signal sck_d : std_logic := '0';
signal cs_d  : std_logic := '1';

-- SPI shift
signal bit_cnt  : integer range 0 to 7 := 0;
signal byte_cnt : integer := 0;

signal shift_in  : std_logic_vector(7 downto 0) := (others => '0');
signal shift_out : std_logic_vector(7 downto 0) := (others => '0');
signal miso_bit  : std_logic := '0';
signal command   : std_logic_vector(7 downto 0);

-- Address
signal address : unsigned(23 downto 0) := (others => '0');

-- Status register
signal write_enable : std_logic := '0';
signal busy         : std_logic := '0';
signal deep_power   : std_logic := '0';

-- Memory (64 KB sintetizzabile)
type mem_type is array (0 to FLASH_SIZE-1) of std_logic_vector(7 downto 0);
signal memory : mem_type := (
    -- Fake SDB minimale
    0  => x"53", 1  => x"44", 2  => x"42", 3  => x"2D", -- "SDB-"
    4  => x"01", 5  => x"00", 6  => x"00", 7  => x"00", -- version
    8  => x"00", 9  => x"00", 10 => x"00", 11 => x"00", -- bus type
    12 => x"01", 13 => x"00", 14 => x"00", 15 => x"00", -- record count
    16 => x"00", 17 => x"00", 18 => x"00", 19 => x"00", -- fake device record
    20 => x"00", 21 => x"00", 22 => x"00", 23 => x"00", -- start addr
    24 => x"00", 25 => x"01", 26 => x"00", 27 => x"00", -- end addr = 64 KB
    28 => x"12", 29 => x"34", 30 => x"56", 31 => x"78", -- vendor ID
    32 => x"87", 33 => x"65", 34 => x"43", 35 => x"21", -- device ID
    others => x"FF"
);

begin
spi_miso <= miso_bit;

-- =========================
-- SPI Slave process (bit-accurate)
-- =========================
process(clk)
    variable addr_int : integer;
begin
if rising_edge(clk) then

    sck_d <= spi_sck;
    cs_d  <= spi_cs_n;

    if rst = '1' then
        state <= IDLE;
        bit_cnt <= 0;
        byte_cnt <= 0;
        write_enable <= '0';
        busy <= '0';
        deep_power <= '0';
        shift_out <= (others => '0');
        miso_bit <= '0';
        address <= (others => '0');

    else

        -- CS rising edge resets state
        if cs_d = '0' and spi_cs_n = '1' then
            state <= IDLE;
            bit_cnt <= 0;
            byte_cnt <= 0;
        end if;

        if spi_cs_n = '0' then

            -- Rising edge SCK: sample MOSI
            if sck_d = '0' and spi_sck = '1' then
                shift_in <= shift_in(6 downto 0) & spi_mosi;
                bit_cnt <= bit_cnt + 1;

                if bit_cnt = 7 then
                    case state is
                        when IDLE =>
                            command <= shift_in(6 downto 0) & spi_mosi;
                            state <= CMD;
                            bit_cnt <= 0;

                        when CMD =>
                            command <= shift_in(6 downto 0) & spi_mosi;
                            bit_cnt <= 0;

                            if deep_power = '1' then
                                if command = CMD_RES then
                                    deep_power <= '0';
                                    state <= IDLE;
                                else
                                    state <= POWERDOWN;
                                end if;

                            elsif command = CMD_RDID then
                                state <= READ_ID;
                                byte_cnt <= 0;

                            elsif command = CMD_RDSR then
                                state <= READ_STATUS;

                            elsif command = CMD_READ or command = CMD_FAST then
                                state <= ADDR;
                                byte_cnt <= 0;

                            elsif command = CMD_PP then
                                if write_enable = '1' then
                                    state <= ADDR;
                                    byte_cnt <= 0;
                                else
                                    state <= IDLE;
                                end if;

                            elsif command = CMD_WREN then
                                write_enable <= '1';
                                state <= IDLE;

                            elsif command = CMD_WRDI then
                                write_enable <= '0';
                                state <= IDLE;

                            elsif command = CMD_SE then
                                addr_int := to_integer(address);
                                if addr_int < FLASH_SIZE then
                                    memory(addr_int) <= x"FF"; -- solo primo byte
                                end if;
                                write_enable <= '0';
                                state <= IDLE;

                            elsif command = CMD_BE then
                                state <= IDLE; -- bulk erase ignorato

                            elsif command = CMD_DP then
                                deep_power <= '1';
                                state <= POWERDOWN;

                            else
                                state <= IDLE;
                            end if;

                        when ADDR =>
                            address <= address(15 downto 0) &
                                       unsigned(shift_in(6 downto 0) & spi_mosi);
                            byte_cnt <= byte_cnt + 1;
                            bit_cnt <= 0;
                            if byte_cnt = 2 then
                                if command = CMD_READ or command = CMD_FAST then
                                    addr_int := to_integer(address);
                                    if addr_int < FLASH_SIZE then
                                        shift_out <= memory(addr_int);
                                    else
                                        shift_out <= x"FF";
                                    end if;
                                    state <= READ_DATA;
                                elsif command = CMD_PP then
                                    state <= PROGRAM;
                                end if;
                                byte_cnt <= 0;
                            end if;

                        when PROGRAM =>
                            addr_int := to_integer(address);
                            if addr_int < FLASH_SIZE then
                                memory(addr_int) <= shift_in(6 downto 0) & spi_mosi;
                                address <= address + 1;
                            end if;

                        when others =>
                            null;
                    end case;
                end if;
            end if;

            -- Falling edge SCK: shift MISO
            if sck_d = '1' and spi_sck = '0' then
                miso_bit <= shift_out(7 - bit_cnt); -- bit-accurate shift
                if bit_cnt = 7 then
                    -- carico prossimo byte
                    case state is
                        when READ_ID =>
                            case byte_cnt is
                                when 0 => shift_out <= JEDEC_ID(23 downto 16);
                                when 1 => shift_out <= JEDEC_ID(15 downto 8);
                                when 2 => shift_out <= JEDEC_ID(7 downto 0);
                                when others => shift_out <= x"FF";
                            end case;
                            byte_cnt <= byte_cnt + 1;

                        when READ_STATUS =>
                            shift_out(0) <= busy;
                            shift_out(1) <= write_enable;
                            shift_out(7 downto 2) <= (others => '0');

                        when READ_DATA =>
                            addr_int := to_integer(address) + 1;
                            if addr_int < FLASH_SIZE then
                                shift_out <= memory(addr_int);
                                address <= to_unsigned(addr_int,24);
                            else
                                shift_out <= x"FF";
                            end if;

                        when others =>
                            null;
                    end case;
                end if;
            end if;

        end if;

    end if;
end if;
end process;

end architecture;