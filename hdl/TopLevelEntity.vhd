library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity TopLevelEntity is
    Port (
        clk  : in STD_LOGIC;
        rst  : in STD_LOGIC;
        trig : in STD_LOGIC;

        ---------------------------------------------------------
        -- CPU Debug Outputs
        ---------------------------------------------------------
        debug_rst     : out STD_LOGIC;
        debug_trig    : out STD_LOGIC;
        debug_RDY     : out STD_LOGIC;
        debug_DIN     : out STD_LOGIC_VECTOR(7 downto 0);
        debug_Address : out STD_LOGIC_VECTOR(15 downto 0);
        debug_wr_rd   : out STD_LOGIC;
        debug_cs      : out STD_LOGIC;
        debug_DOut    : out STD_LOGIC_VECTOR(7 downto 0);

        ---------------------------------------------------------
        -- Cache CPU Debug Outputs
        ---------------------------------------------------------
        debug_cache_cpu_add   : out STD_LOGIC_VECTOR(15 downto 0);
        debug_cache_cpu_wr_rd : out STD_LOGIC;
        debug_cache_cpu_cs    : out STD_LOGIC;
        debug_cache_cpu_rdy   : out STD_LOGIC;

        ---------------------------------------------------------
        -- Cache SDRAM Debug Outputs
        ---------------------------------------------------------
        debug_cache_sdram_add   : out STD_LOGIC_VECTOR(15 downto 0);
        debug_cache_sdram_wr_rd : out STD_LOGIC;
        debug_cache_sdram_mstrb : out STD_LOGIC;

        ---------------------------------------------------------
        -- Cache SRAM Debug Outputs
        ---------------------------------------------------------
        debug_cache_sram_dout_select : out STD_LOGIC;
        debug_cache_sram_add         : out STD_LOGIC_VECTOR(7 downto 0);
        debug_cache_sram_wen         : out STD_LOGIC;
        debug_cache_sram_din_select  : out STD_LOGIC;

        debug_cache_Current_St : out STD_LOGIC_VECTOR(2 downto 0);

        ---------------------------------------------------------
        -- SRAM Memory Debug Outputs
        ---------------------------------------------------------
        debug_SRAM_DIN  : out STD_LOGIC_VECTOR(7 downto 0);
        debug_SRAM_DOUT : out STD_LOGIC_VECTOR(7 downto 0);
        debug_SRAM_ADD  : out STD_LOGIC_VECTOR(7 downto 0);
        debug_SRAM_WEN  : out STD_LOGIC;

        ---------------------------------------------------------
        -- SDRAM Memory Debug Outputs
        ---------------------------------------------------------
        debug_SDRAM_ADD   : out STD_LOGIC_VECTOR(15 downto 0);
        debug_SDRAM_WR_RD : out STD_LOGIC;
        debug_SDRAM_MSTRB : out STD_LOGIC;
        debug_SDRAM_DIN   : out STD_LOGIC_VECTOR(7 downto 0);
        debug_SDRAM_DOUT  : out STD_LOGIC_VECTOR(7 downto 0)
    );
end TopLevelEntity;

architecture Behavioral of TopLevelEntity is

    -------------------------------------------------------------
    -- CPU Signals
    -------------------------------------------------------------
    signal w_cpu_din   : STD_LOGIC_VECTOR(7 downto 0);
    signal w_cpu_add   : STD_LOGIC_VECTOR(15 downto 0);
    signal w_cpu_wr_rd : STD_LOGIC;
    signal w_cpu_cs    : STD_LOGIC;
    signal w_cpu_rdy   : STD_LOGIC;
    signal w_cpu_dout  : STD_LOGIC_VECTOR(7 downto 0);

    -------------------------------------------------------------
    -- Cache to Memory Signals
    -------------------------------------------------------------
    signal w_SDRAM_ADD   : STD_LOGIC_VECTOR(15 downto 0);
    signal w_SDRAM_WR_RD : STD_LOGIC;
    signal w_SDRAM_MSTRB : STD_LOGIC;

    signal w_SRAM_DOUT_SELECT : STD_LOGIC;
    signal w_SRAM_ADD         : STD_LOGIC_VECTOR(7 downto 0);
    signal w_SRAM_WEN         : STD_LOGIC;
    signal w_SRAM_DIN_SELECT  : STD_LOGIC;

    -------------------------------------------------------------
    -- SRAM Data Path
    -------------------------------------------------------------
    signal w_SRAM_CPU_DIN   : STD_LOGIC_VECTOR(7 downto 0);
    signal w_SRAM_SDRAM_DIN : STD_LOGIC_VECTOR(7 downto 0);
    signal w_SDRAM_DOUT      : STD_LOGIC_VECTOR(7 downto 0);

    -------------------------------------------------------------
    -- CPU Debug Internal Signals
    -------------------------------------------------------------
    signal w_debug_rst     : STD_LOGIC;
    signal w_debug_trig    : STD_LOGIC;
    signal w_debug_rdy     : STD_LOGIC;
    signal w_debug_din     : STD_LOGIC_VECTOR(7 downto 0);
    signal w_debug_address : STD_LOGIC_VECTOR(15 downto 0);
    signal w_debug_wr_rd   : STD_LOGIC;
    signal w_debug_cs      : STD_LOGIC;
    signal w_debug_dout    : STD_LOGIC_VECTOR(7 downto 0);

    -------------------------------------------------------------
    -- Cache Debug Internal Signals
    -------------------------------------------------------------
    signal w_debug_cache_cpu_add   : STD_LOGIC_VECTOR(15 downto 0);
    signal w_debug_cache_cpu_wr_rd : STD_LOGIC;
    signal w_debug_cache_cpu_cs    : STD_LOGIC;
    signal w_debug_cache_cpu_rdy   : STD_LOGIC;

    signal w_debug_cache_sdram_add   : STD_LOGIC_VECTOR(15 downto 0);
    signal w_debug_cache_sdram_wr_rd : STD_LOGIC;
    signal w_debug_cache_sdram_mstrb : STD_LOGIC;

    signal w_debug_cache_sram_dout_select : STD_LOGIC;
    signal w_debug_cache_sram_add         : STD_LOGIC_VECTOR(7 downto 0);
    signal w_debug_cache_sram_wen         : STD_LOGIC;
    signal w_debug_cache_sram_din_select  : STD_LOGIC;

    signal w_debug_cache_Current_St : STD_LOGIC_VECTOR(2 downto 0);

    -------------------------------------------------------------
    -- Memory Debug Internal Signals
    -------------------------------------------------------------
    signal w_debug_SRAM_DIN  : STD_LOGIC_VECTOR(7 downto 0);
    signal w_debug_SRAM_DOUT : STD_LOGIC_VECTOR(7 downto 0);
    signal w_debug_SRAM_ADD  : STD_LOGIC_VECTOR(7 downto 0);
    signal w_debug_SRAM_WEN  : STD_LOGIC;

    signal w_debug_SDRAM_ADD   : STD_LOGIC_VECTOR(15 downto 0);
    signal w_debug_SDRAM_WR_RD : STD_LOGIC;
    signal w_debug_SDRAM_MSTRB : STD_LOGIC;
    signal w_debug_SDRAM_DIN   : STD_LOGIC_VECTOR(7 downto 0);
    signal w_debug_SDRAM_DOUT  : STD_LOGIC_VECTOR(7 downto 0);

    -------------------------------------------------------------
    -- Test Circuitry
    -------------------------------------------------------------

    -- ICON
    Component sysIcon
    PORT(
        CONTROL0 : INOUT STD_LOGIC_VECTOR(35 DOWNTO 0);
        CONTROL1 : INOUT STD_LOGIC_VECTOR(35 DOWNTO 0)
    );
    end Component;

    signal control0, control1 : STD_LOGIC_VECTOR(35 DOWNTO 0);

    -- ILA
    Component sysIla
    PORT(
        CONTROL : INOUT STD_LOGIC_VECTOR(35 DOWNTO 0);
        CLK     : IN STD_LOGIC;
        DATA    : IN STD_LOGIC_VECTOR(102 DOWNTO 0);
        TRIG0   : IN STD_LOGIC_VECTOR(7 DOWNTO 0)
    );
    end Component;

    signal ilaData : STD_LOGIC_VECTOR(102 DOWNTO 0);
    signal ilaTrig : STD_LOGIC_VECTOR(7 DOWNTO 0);

    -- VIO
    Component sysVio
    PORT(
        CONTROL    : INOUT STD_LOGIC_VECTOR(35 DOWNTO 0);
        ASYNC_OUT  : OUT STD_LOGIC_VECTOR(1 DOWNTO 0)
    );
    end Component;

    Signal vioOut : STD_LOGIC_VECTOR(1 DOWNTO 0);

begin

    -------------------------------------------------------------
    -- CPU
    -------------------------------------------------------------
    CPU_BLOCK : entity work.CPU_gen
        port map (
            clk           => clk,
            rst           => vioOut(0),--vioOut(0)
            trig          => vioOut(1),--vioOut(1)
            RDY           => w_cpu_rdy,
            DIN           => w_cpu_din,

            Address       => w_cpu_add,
            wr_rd         => w_cpu_wr_rd,
            cs            => w_cpu_cs,
            DOut          => w_cpu_dout,

            debug_rst     => w_debug_rst,
            debug_trig    => w_debug_trig,
            debug_RDY     => w_debug_rdy,
            debug_DIN     => w_debug_din,
            debug_Address => w_debug_address,
            debug_wr_rd   => w_debug_wr_rd,
            debug_cs      => w_debug_cs,
            debug_DOut    => w_debug_dout
        );

    -------------------------------------------------------------
    -- Cache Controller
    -------------------------------------------------------------
    CACHE_BLOCK : entity work.CacheController
        port map (
            clk              => clk,
            rst              => vioOut(0),--vioOut(0)

            CPU_ADD          => w_cpu_add,
            CPU_WR_RD        => w_cpu_wr_rd,
            CPU_CS           => w_cpu_cs,
            CPU_RDY           => w_cpu_rdy,

            SDRAM_ADD        => w_SDRAM_ADD,
            SDRAM_WR_RD      => w_SDRAM_WR_RD,
            SDRAM_MSTRB      => w_SDRAM_MSTRB,

            SRAM_DOUT_SELECT => w_SRAM_DOUT_SELECT,
            SRAM_ADD         => w_SRAM_ADD,
            SRAM_WEN         => w_SRAM_WEN,
            SRAM_DIN_SELECT  => w_SRAM_DIN_SELECT,

            debug_CPU_ADD        => w_debug_cache_cpu_add,
            debug_CPU_WR_RD      => w_debug_cache_cpu_wr_rd,
            debug_CPU_CS         => w_debug_cache_cpu_cs,
            debug_CPU_RDY        => w_debug_cache_cpu_rdy,

            debug_SDRAM_ADD      => w_debug_cache_sdram_add,
            debug_SDRAM_WR_RD    => w_debug_cache_sdram_wr_rd,
            debug_SDRAM_MSTRB    => w_debug_cache_sdram_mstrb,

            debug_SRAM_DOUT_SELECT => w_debug_cache_sram_dout_select,
            debug_SRAM_ADD         => w_debug_cache_sram_add,
            debug_SRAM_WEN         => w_debug_cache_sram_wen,
            debug_SRAM_DIN_SELECT  => w_debug_cache_sram_din_select,

            debug_Current_St => w_debug_cache_Current_St
        );

    -------------------------------------------------------------
    -- SRAM
    -------------------------------------------------------------
    SRAM_BLOCK : entity work.SRAM
        port map (
            clk              => clk,

            CPU_DOUT         => w_cpu_dout,
            CPU_DIN          => w_SRAM_CPU_DIN,

            SDRAM_DIN        => w_SRAM_SDRAM_DIN,
            SDRAM_DOUT       => w_SDRAM_DOUT,

            SRAM_ADD         => w_SRAM_ADD,
            SRAM_WEN         => w_SRAM_WEN,
            SRAM_DIN_SELECT  => w_SRAM_DIN_SELECT,
            SRAM_DOUT_SELECT => w_SRAM_DOUT_SELECT,

            debug_SRAM_DIN   => w_debug_SRAM_DIN,
            debug_SRAM_DOUT  => w_debug_SRAM_DOUT,
            debug_SRAM_ADD   => w_debug_SRAM_ADD,
            debug_SRAM_WEN   => w_debug_SRAM_WEN
        );

    -------------------------------------------------------------
    -- SDRAM
    -------------------------------------------------------------
    SDRAM_BLOCK : entity work.SDRAM
        port map (
            clk         => clk,

            SDRAM_ADD   => w_SDRAM_ADD,
            SDRAM_WR_RD => w_SDRAM_WR_RD,
            SDRAM_MSTRB => w_SDRAM_MSTRB,
            SDRAM_DIN   => w_SRAM_SDRAM_DIN,
            SDRAM_DOUT  => w_SDRAM_DOUT,

            debug_SDRAM_ADD   => w_debug_SDRAM_ADD,
            debug_SDRAM_WR_RD => w_debug_SDRAM_WR_RD,
            debug_SDRAM_MSTRB => w_debug_SDRAM_MSTRB,
            debug_SDRAM_DIN   => w_debug_SDRAM_DIN,
            debug_SDRAM_DOUT  => w_debug_SDRAM_DOUT
        );

    -------------------------------------------------------------
    -- Test Circuits
    -------------------------------------------------------------

    -- ICON
    systemIcon : sysIcon
    port map (
        CONTROL0 => control0,
        CONTROL1 => control1
    );

    -- ILA
    systemIla : sysIla
    port map (
        CONTROL => control0,
        CLK     => clk,
        DATA    => ilaData,
        TRIG0   => ilaTrig
    );

    -- VIO
    systemVio : sysVio
    port map (
        CONTROL   => control1,
        ASYNC_OUT => vioOut
    );

    -------------------------------------------------------------
    -- CPU Data Input
    -------------------------------------------------------------
    w_cpu_din <= w_SRAM_CPU_DIN;

    -------------------------------------------------------------
    -- Forward CPU Debug Signals
    -------------------------------------------------------------
    debug_rst     <= w_debug_rst;
    debug_trig    <= w_debug_trig;
    debug_RDY     <= w_debug_rdy;
    debug_DIN     <= w_debug_din;
    debug_Address <= w_debug_address;
    debug_wr_rd   <= w_debug_wr_rd;
    debug_cs      <= w_debug_cs;
    debug_DOut    <= w_debug_dout;

    -------------------------------------------------------------
    -- Forward Cache Debug Signals
    -------------------------------------------------------------
    debug_cache_cpu_add   <= w_debug_cache_cpu_add;
    debug_cache_cpu_wr_rd <= w_debug_cache_cpu_wr_rd;
    debug_cache_cpu_cs    <= w_debug_cache_cpu_cs;
    debug_cache_cpu_rdy   <= w_debug_cache_cpu_rdy;

    debug_cache_sdram_add   <= w_debug_cache_sdram_add;
    debug_cache_sdram_wr_rd <= w_debug_cache_sdram_wr_rd;
    debug_cache_sdram_mstrb <= w_debug_cache_sdram_mstrb;

    debug_cache_sram_dout_select <= w_debug_cache_sram_dout_select;
    debug_cache_sram_add         <= w_debug_cache_sram_add;
    debug_cache_sram_wen         <= w_debug_cache_sram_wen;
    debug_cache_sram_din_select  <= w_debug_cache_sram_din_select;

    debug_cache_Current_St <= w_debug_cache_Current_St;

    -------------------------------------------------------------
    -- Forward SRAM Debug Signals
    -------------------------------------------------------------
    debug_SRAM_DIN  <= w_debug_SRAM_DIN;
    debug_SRAM_DOUT <= w_debug_SRAM_DOUT;
    debug_SRAM_ADD  <= w_debug_SRAM_ADD;
    debug_SRAM_WEN  <= w_debug_SRAM_WEN;

    -------------------------------------------------------------
    -- Forward SDRAM Debug Signals
    -------------------------------------------------------------
    debug_SDRAM_ADD   <= w_debug_SDRAM_ADD;
    debug_SDRAM_WR_RD <= w_debug_SDRAM_WR_RD;
    debug_SDRAM_MSTRB <= w_debug_SDRAM_MSTRB;
    debug_SDRAM_DIN   <= w_debug_SDRAM_DIN;
    debug_SDRAM_DOUT  <= w_debug_SDRAM_DOUT;

    -------------------------------------------------------------
    -- Debug Signal Assignments
    -------------------------------------------------------------
    ilaData(0) <= vioOut(0);
    ilaData(1) <= vioOut(1);
    ilaData(2) <= w_debug_trig;
    ilaData(3) <= w_debug_rdy;
    ilaData(4) <= w_debug_cs;
    ilaData(20 downto 5) <= w_debug_address;
    ilaData(21) <= w_debug_wr_rd;
    ilaData(29 downto 22) <= w_debug_din;
    ilaData(37 downto 30) <= w_debug_dout;
    ilaData(40 downto 38) <= w_debug_cache_Current_St;
    ilaData(41) <= w_debug_cache_sram_din_select;
    ilaData(42) <= w_debug_cache_sram_dout_select;
    ilaData(50 downto 43) <= w_debug_sram_add;
    ilaData(51) <= w_debug_sram_wen;
    ilaData(59 downto 52) <= w_debug_sram_din;
    ilaData(67 downto 60) <= w_debug_sram_dout;
    ilaData(83 downto 68) <= w_debug_sdram_add;
    ilaData(84) <= w_debug_sdram_wr_rd;
    ilaData(85) <= w_debug_sdram_mstrb;
    ilaData(93 downto 86) <= w_debug_sdram_din;
    ilaData(101 downto 94) <= w_debug_sdram_dout;
	 ilaData(102) <= clk;

    ilaTrig(0) <= vioOut(0);
    ilaTrig(1) <= vioOut(1);
    ilaTrig(7 downto 2) <= (others => '0');

end Behavioral;