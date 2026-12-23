library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity SRAM is
    Port (
        clk              : in STD_LOGIC;

        -- CPU Interface
        CPU_DOUT : in STD_LOGIC_VECTOR(7 downto 0);
        CPU_DIN  : out STD_LOGIC_VECTOR(7 downto 0);

        -- SDRAM Interface
        SDRAM_DIN  : out STD_LOGIC_VECTOR(7 downto 0);
        SDRAM_DOUT : in STD_LOGIC_VECTOR(7 downto 0);

        -- SRAM Interface
        SRAM_ADD         : in STD_LOGIC_VECTOR(7 downto 0);
        SRAM_WEN         : in STD_LOGIC;
        SRAM_DIN_SELECT  : in STD_LOGIC;
        SRAM_DOUT_SELECT : in STD_LOGIC;

        -- Debug Signals
        debug_SRAM_DIN  : out STD_LOGIC_VECTOR(7 downto 0);
        debug_SRAM_DOUT : out STD_LOGIC_VECTOR(7 downto 0);
        debug_SRAM_ADD  : out STD_LOGIC_VECTOR(7 downto 0);
        debug_SRAM_WEN  : out STD_LOGIC
    );
end SRAM;

architecture Behavioral of SRAM is

    type SRAM_ARRAY is array (0 to 7, 0 to 31) of STD_LOGIC_VECTOR(7 downto 0);
    signal SRAM_MEMORY : SRAM_ARRAY;

    signal sram_index_value  : integer range 0 to 7;
    signal sram_offset_value : integer range 0 to 31;

    -- Debug Output Signals
    signal w_SRAM_DIN  : STD_LOGIC_VECTOR(7 downto 0);
    signal w_SRAM_DOUT : STD_LOGIC_VECTOR(7 downto 0);

begin

    sram_index_value <= conv_integer(SRAM_ADD(7 downto 5));
    sram_offset_value <= conv_integer(SRAM_ADD(4 downto 0));

    -------------------------------------------------------------
    -- Block Management
    -------------------------------------------------------------

    BlockManagement : process(clk)
    begin
        if (clk'event and clk = '1') then

            -- Write to SRAM
            if (SRAM_WEN = '1') then

                -- CPU -> SRAM
                if (SRAM_DIN_SELECT = '0') then
                    w_SRAM_DIN <= CPU_DOUT;
                    SRAM_MEMORY(sram_index_value, sram_offset_value) <= CPU_DOUT;

                -- SDRAM -> SRAM
                elsif (SRAM_DIN_SELECT = '1') then
                    w_SRAM_DIN <= SDRAM_DOUT;
                    SRAM_MEMORY(sram_index_value, sram_offset_value) <= SDRAM_DOUT;

                else
                    w_SRAM_DIN <= (others => '0');
                end if;

                CPU_DIN <= (others => '0');
                SDRAM_DIN <= (others => '0');
                w_SRAM_DOUT <= (others => '0');

            -- Read from SRAM
            elsif (SRAM_WEN = '0') then

                -- SRAM -> SDRAM
                if (SRAM_DOUT_SELECT = '0') then
                    SDRAM_DIN <= SRAM_MEMORY(sram_index_value, sram_offset_value);
                    w_SRAM_DOUT <= SRAM_MEMORY(sram_index_value, sram_offset_value);

                    CPU_DIN <= (others => '0');

                -- SRAM -> CPU
                elsif (SRAM_DOUT_SELECT = '1') then
                    CPU_DIN <= SRAM_MEMORY(sram_index_value, sram_offset_value);
                    w_SRAM_DOUT <= SRAM_MEMORY(sram_index_value, sram_offset_value);

                    SDRAM_DIN <= (others => '0');

                else
                    CPU_DIN <= (others => '0');
                    SDRAM_DIN <= (others => '0');
                    w_SRAM_DOUT <= (others => '0');
                end if;

                w_SRAM_DIN <= (others => '0');

            else
                CPU_DIN <= (others => '0');
                SDRAM_DIN <= (others => '0');
                w_SRAM_DIN <= (others => '0');
                w_SRAM_DOUT <= (others => '0');
            end if;
        end if;
    end process;

    -------------------------------------------------------------
    -- Debug Output Connections
    -------------------------------------------------------------

    debug_SRAM_DIN <= w_SRAM_DIN;
    debug_SRAM_DOUT <= w_SRAM_DOUT;
    debug_SRAM_ADD <= SRAM_ADD;
    debug_SRAM_WEN <= SRAM_WEN;

end Behavioral;