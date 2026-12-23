library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity CacheController is
    Port (
        clk              : in STD_LOGIC;
        rst              : in STD_LOGIC;

        -- CPU Interface
        CPU_ADD          : in STD_LOGIC_VECTOR(15 downto 0);
        CPU_WR_RD        : in STD_LOGIC;
        CPU_CS            : in STD_LOGIC;
        CPU_RDY           : out STD_LOGIC;

        -- SDRAM Interface
        SDRAM_ADD        : out STD_LOGIC_VECTOR(15 downto 0);
        SDRAM_WR_RD      : out STD_LOGIC;
        SDRAM_MSTRB      : out STD_LOGIC;

        -- SRAM Interface
        SRAM_DOUT_SELECT : out STD_LOGIC;
        SRAM_ADD         : out STD_LOGIC_VECTOR(7 downto 0);
        SRAM_WEN         : out STD_LOGIC;
        SRAM_DIN_SELECT  : out STD_LOGIC;

        -- Debug Signals
        debug_CPU_ADD            : out STD_LOGIC_VECTOR(15 downto 0);
        debug_CPU_WR_RD          : out STD_LOGIC;
        debug_CPU_CS             : out STD_LOGIC;
        debug_CPU_RDY            : out STD_LOGIC;
        debug_SDRAM_ADD          : out STD_LOGIC_VECTOR(15 downto 0);
        debug_SDRAM_WR_RD        : out STD_LOGIC;
        debug_SDRAM_MSTRB        : out STD_LOGIC;
        debug_SRAM_DOUT_SELECT   : out STD_LOGIC;
        debug_SRAM_ADD           : out STD_LOGIC_VECTOR(7 downto 0);
        debug_SRAM_WEN           : out STD_LOGIC;
        debug_SRAM_DIN_SELECT    : out STD_LOGIC;
        debug_Current_St         : out STD_LOGIC_VECTOR(2 DOWNTO 0)
    );
end CacheController;

architecture Behavioral of CacheController is

    -- Cache Directory
    type valid_array is array (0 to 7) of STD_LOGIC;
    type dirty_array is array (0 to 7) of STD_LOGIC;
    type tag_array is array (0 to 7) of STD_LOGIC_VECTOR(7 downto 0);

    signal V_arr   : valid_array := (others => '0');
    signal D_arr   : dirty_array := (others => '0');
    signal TAG_arr : tag_array;

    signal cpu_index_value : integer range 0 to 7;
    signal cpu_index       : STD_LOGIC_VECTOR(2 downto 0);

    signal cpu_tag    : STD_LOGIC_VECTOR(7 downto 0);
    signal cpu_offset : STD_LOGIC_VECTOR(4 downto 0);

    signal current_tag : STD_LOGIC_VECTOR(7 downto 0);

    -- Load Data
    signal counter_1 : STD_LOGIC_VECTOR(5 downto 0) := "000000";
    signal counter_2 : STD_LOGIC_VECTOR(1 downto 0) := "00";

    -- FSM
    signal current_st   : STD_LOGIC_VECTOR(2 downto 0) := "000";
    signal next_st      : STD_LOGIC_VECTOR(2 downto 0);
    signal comparator   : STD_LOGIC_VECTOR(2 downto 0) := "000";
    signal done_loading : STD_LOGIC;

    -- Debug Output Signals
    signal w_CPU_RDY          : STD_LOGIC;
    signal w_SDRAM_ADD        : STD_LOGIC_VECTOR(15 downto 0);
    signal w_SDRAM_WR_RD      : STD_LOGIC;
    signal w_SDRAM_MSTRB      : STD_LOGIC;
    signal w_SRAM_DOUT_SELECT : STD_LOGIC;
    signal w_SRAM_ADD         : STD_LOGIC_VECTOR(7 downto 0);
    signal w_SRAM_WEN         : STD_LOGIC;
    signal w_SRAM_DIN_SELECT  : STD_LOGIC;

begin

    cpu_index_value <= conv_integer(CPU_ADD(7 downto 5));
    cpu_index <= CPU_ADD(7 downto 5);
    cpu_tag <= CPU_ADD(15 downto 8);
    cpu_offset <= CPU_ADD(4 downto 0);

    current_tag <= TAG_arr(cpu_index_value);

    -------------------------------------------------------------
    -- Comparator
    -------------------------------------------------------------

    Comparator_Process : process(
        current_st,
        V_arr,
        D_arr,
        TAG_arr,
        cpu_index_value,
        cpu_tag,
        CPU_WR_RD
    )
    begin
        comparator <= "000";

        if (current_st = "001") then

            -- Cache hit
            if (V_arr(cpu_index_value) = '1' and
                cpu_tag = TAG_arr(cpu_index_value)) then

                if (CPU_WR_RD = '1') then
                    comparator <= "010";       -- Write Hit
                else
                    comparator <= "011";       -- Read Hit
                end if;

            -- Cache miss
            else
                if (D_arr(cpu_index_value) = '1') then
                    if (CPU_WR_RD = '1') then
                        comparator <= "110";   -- Write Miss D=1
                    else
                        comparator <= "111";   -- Read Miss D=1
                    end if;
                else
                    if (CPU_WR_RD = '1') then
                        comparator <= "100";   -- Write Miss D=0
                    else
                        comparator <= "101";   -- Read Miss D=0
                    end if;
                end if;
            end if;
        end if;
    end process;

    -------------------------------------------------------------
    -- Update Cache Directory
    -------------------------------------------------------------

    Update_Cache_Directory : process(clk, rst)
    begin
        if (rst = '1') then
            V_arr <= (others => '0');
            D_arr <= (others => '0');
            TAG_arr <= (others => (others => '0'));

        elsif (clk'event and clk = '1') then

            -- S2: Write Hit
            if (current_st = "010") then
                D_arr(cpu_index_value) <= '1';

            -- S4: Write Miss D=0
            elsif (current_st = "100" and done_loading = '1') then
                V_arr(cpu_index_value) <= '1';
                D_arr(cpu_index_value) <= '1';
                TAG_arr(cpu_index_value) <= cpu_tag;

            -- S5: Read Miss D=0
            elsif (current_st = "101" and done_loading = '1') then
                V_arr(cpu_index_value) <= '1';
                D_arr(cpu_index_value) <= '0';
                TAG_arr(cpu_index_value) <= cpu_tag;

            -- S6: Write Miss D=1
            elsif (current_st = "110" and done_loading = '1') then
                V_arr(cpu_index_value) <= '0';
                D_arr(cpu_index_value) <= '0';

            -- S7: Read Miss D=1
            elsif (current_st = "111" and done_loading = '1') then
                V_arr(cpu_index_value) <= '0';
                D_arr(cpu_index_value) <= '0';
            end if;
        end if;
    end process;

    -------------------------------------------------------------
    -- SRAM Communication
    -------------------------------------------------------------

    SRAM_Communication : process(
        current_st,
        counter_1,
        cpu_index,
        cpu_offset
    )
    begin
        w_SRAM_ADD <= (others => '0');

        -- Write Hit
        if (current_st = "010") then
            w_SRAM_ADD <= cpu_index & cpu_offset;

        -- Read Hit
        elsif (current_st = "011") then
            w_SRAM_ADD <= cpu_index & cpu_offset;

        -- Write Miss D=0
        -- SDRAM -> SRAM
        elsif (current_st = "100") then
            w_SRAM_ADD <= cpu_index & counter_1(5 downto 1);

        -- Read Miss D=0
        -- SDRAM -> SRAM
        elsif (current_st = "101") then
            w_SRAM_ADD <= cpu_index & counter_1(5 downto 1);

        -- Write Miss D=1
        -- SRAM -> SDRAM
        elsif (current_st = "110") then
            w_SRAM_ADD <= cpu_index & counter_1(5 downto 1);

        -- Read Miss D=1
        -- SRAM -> SDRAM
        elsif (current_st = "111") then
            w_SRAM_ADD <= cpu_index & counter_1(5 downto 1);
        end if;
    end process;

    -------------------------------------------------------------
    -- SDRAM Communication
    -------------------------------------------------------------

    SDRAM_Communication : process(
        current_st,
        counter_1,
        cpu_tag,
        cpu_index,
        current_tag
    )
    begin
        w_SDRAM_ADD <= (others => '0');

        -- Write/Read Miss D = 0
        if (current_st = "100" or current_st = "101") then
            w_SDRAM_ADD <= cpu_tag & cpu_index & counter_1(5 downto 1);

        -- Write/Read Miss D = 1
        elsif (current_st = "110" or current_st = "111") then
            w_SDRAM_ADD <= current_tag & cpu_index & counter_1(5 downto 1);
        end if;
    end process;

    -------------------------------------------------------------
    -- Load Data Counter
    -------------------------------------------------------------

    Load_Data_Counter : process(clk, rst)
    begin
        if (rst = '1') then
            counter_1 <= "000000";
            counter_2 <= "00";

        elsif (clk'event and clk = '1') then

            if (current_st = "100" or current_st = "101") then
                if (counter_1 = "111111") then
                    counter_1 <= "000000";
                else
                    counter_1 <= counter_1 + "000001";
                end if;

            elsif (current_st = "110" or current_st = "111") then
                if (counter_1 = "111111") then
                    counter_1 <= "000000";
                else
                    counter_1 <= counter_1 + "000001";
                end if;

            elsif (current_st = "010") then
                if (counter_2 = "01") then
                    counter_2 <= "00";
                else
                    counter_2 <= counter_2 + "01";
                end if;

            elsif (current_st = "011") then
                if (counter_2 = "01") then
                    counter_2 <= "00";
                else
                    counter_2 <= counter_2 + "01";
                end if;
            end if;
        end if;
    end process;

    -------------------------------------------------------------
    -- Load Data
    -------------------------------------------------------------

    Load_Data : process(rst, current_st, counter_1, counter_2)
    begin
        w_SRAM_WEN <= '0';
        w_SDRAM_MSTRB <= '0';

        if (rst = '1') then
            w_SRAM_WEN <= '0';
            w_SDRAM_MSTRB <= '0';

        -- SDRAM -> SRAM
        elsif (current_st = "100" or current_st = "101") then
            w_SRAM_WEN <= '0';

            if (counter_1(0) = '1') then
                w_SRAM_WEN <= '1';
            end if;

        -- SRAM -> SDRAM
        elsif (current_st = "110" or current_st = "111") then
            w_SDRAM_MSTRB <= '0';

            if (counter_1(0) = '1') then
                w_SDRAM_MSTRB <= '1';
            end if;

        -- Write Hit
        elsif (current_st = "010") then
            w_SRAM_WEN <= '0';

            if (counter_2 = "01") then
                w_SRAM_WEN <= '1';
            end if;

        -- Read Hit
        elsif (current_st = "011") then
            w_SRAM_WEN <= '0';
        end if;
    end process;

    -------------------------------------------------------------
    -- Done Loading
    -------------------------------------------------------------

    -- Counter 31 means all 32 bytes have been transferred.
    done_loading <= '1' when
        (current_st = "100" or current_st = "101" or
         current_st = "110" or current_st = "111") and
        counter_1 = "111111"
    else '1' when
        (current_st = "010" or current_st = "011") and
        counter_2 = "01"
    else '0';

    -------------------------------------------------------------
    -- Current State
    -------------------------------------------------------------

    CurrentState : process(clk, rst)
    begin
        if (rst = '1') then
            current_st <= "000";
        elsif (clk'event and clk = '1') then
            current_st <= next_st;
        end if;
    end process;

    -------------------------------------------------------------
    -- Next State
    -------------------------------------------------------------

    NextState : process(
        current_st,
        comparator,
        CPU_CS,
        done_loading
    )
    begin
        next_st <= "000";

        -- S0: IDLE
        if (current_st = "000") then
            if (CPU_CS = '1') then
                next_st <= "001";
            else
                next_st <= "000";
            end if;

        -- S1: DETERMINE HIT / MISS
        elsif (current_st = "001") then
            if (comparator = "010") then
                next_st <= "010";       -- Write Hit
            elsif (comparator = "011") then
                next_st <= "011";       -- Read Hit
            elsif (comparator = "100") then
                next_st <= "100";       -- Write Miss D=0
            elsif (comparator = "101") then
                next_st <= "101";       -- Read Miss D=0
            elsif (comparator = "110") then
                next_st <= "110";       -- Write Miss D=1
            elsif (comparator = "111") then
                next_st <= "111";       -- Read Miss D=1
            else
                next_st <= "000";
            end if;

        -- S2: WRITE HIT
        elsif (current_st = "010") then
            if (done_loading = '0') then
                next_st <= "010";
            else
                next_st <= "000";
            end if;

        -- S3: READ HIT
        elsif (current_st = "011") then
            if (done_loading = '0') then
                next_st <= "011";
            else
                next_st <= "000";
            end if;

        -- S4: WRITE MISS D=0
        -- Read 32 bytes from SDRAM.
        elsif (current_st = "100") then
            if (done_loading = '0') then
                next_st <= "100";
            else
                next_st <= "010";
            end if;

        -- S5: READ MISS D=0
        -- Read 32 bytes from SDRAM.
        elsif (current_st = "101") then
            if (done_loading = '0') then
                next_st <= "101";
            else
                next_st <= "011";
            end if;

        -- S6: WRITE MISS D=1
        -- Write 32 bytes to SDRAM.
        elsif (current_st = "110") then
            if (done_loading = '0') then
                next_st <= "110";
            else
                next_st <= "100";
            end if;

        -- S7: READ MISS D=1
        -- Write 32 bytes to SDRAM.
        elsif (current_st = "111") then
            if (done_loading = '0') then
                next_st <= "111";
            else
                next_st <= "101";
            end if;
        end if;
    end process;

    -------------------------------------------------------------
    -- State Output
    -------------------------------------------------------------

    StateOutput : process(current_st)
    begin
        w_CPU_RDY <= '0';
        w_SDRAM_WR_RD <= '0';
        w_SRAM_DOUT_SELECT <= '0';
        w_SRAM_DIN_SELECT <= '0';

        -- S0: IDLE
        if (current_st = "000") then
            w_CPU_RDY <= '1';

        -- S1: DETERMINE HIT / MISS
        elsif (current_st = "001") then
            w_CPU_RDY <= '0';

        -- S2: WRITE HIT
        -- CPU -> SRAM
        elsif (current_st = "010") then
            w_CPU_RDY <= '0';
            w_SRAM_DIN_SELECT <= '0';

        -- S3: READ HIT
        -- SRAM -> CPU
        elsif (current_st = "011") then
            w_CPU_RDY <= '0';
            w_SRAM_DOUT_SELECT <= '1';

        -- S4: WRITE MISS, D = 0
        -- SDRAM -> SRAM
        elsif (current_st = "100") then
            w_CPU_RDY <= '0';
            w_SDRAM_WR_RD <= '0';
            w_SRAM_DIN_SELECT <= '1';

        -- S5: READ MISS, D = 0
        -- SDRAM -> SRAM
        elsif (current_st = "101") then
            w_CPU_RDY <= '0';
            w_SDRAM_WR_RD <= '0';
            w_SRAM_DIN_SELECT <= '1';

        -- S6: WRITE MISS, D = 1
        -- SRAM -> SDRAM
        elsif (current_st = "110") then
            w_CPU_RDY <= '0';
            w_SDRAM_WR_RD <= '1';
            w_SRAM_DOUT_SELECT <= '0';

        -- S7: READ MISS, D = 1
        -- SRAM -> SDRAM
        elsif (current_st = "111") then
            w_CPU_RDY <= '0';
            w_SDRAM_WR_RD <= '1';
            w_SRAM_DOUT_SELECT <= '0';
        end if;
    end process;

    -------------------------------------------------------------
    -- Output connections.
    -------------------------------------------------------------

    CPU_RDY <= w_CPU_RDY;
    SDRAM_ADD <= w_SDRAM_ADD;
    SDRAM_WR_RD <= w_SDRAM_WR_RD;
    SDRAM_MSTRB <= w_SDRAM_MSTRB;
    SRAM_DOUT_SELECT <= w_SRAM_DOUT_SELECT;
    SRAM_ADD <= w_SRAM_ADD;
    SRAM_WEN <= w_SRAM_WEN;
    SRAM_DIN_SELECT <= w_SRAM_DIN_SELECT;

    -------------------------------------------------------------
    -- Debug output connections.
    -------------------------------------------------------------

    debug_CPU_ADD <= CPU_ADD;
    debug_CPU_WR_RD <= CPU_WR_RD;
    debug_CPU_CS <= CPU_CS;
    debug_Current_St <= current_st;
    debug_CPU_RDY <= w_CPU_RDY;
    debug_SDRAM_ADD <= w_SDRAM_ADD;
    debug_SDRAM_WR_RD <= w_SDRAM_WR_RD;
    debug_SDRAM_MSTRB <= w_SDRAM_MSTRB;
    debug_SRAM_DOUT_SELECT <= w_SRAM_DOUT_SELECT;
    debug_SRAM_ADD <= w_SRAM_ADD;
    debug_SRAM_WEN <= w_SRAM_WEN;
    debug_SRAM_DIN_SELECT <= w_SRAM_DIN_SELECT;

end Behavioral;