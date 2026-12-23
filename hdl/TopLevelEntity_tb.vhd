library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity TopLevelEntity_tb is
end TopLevelEntity_tb;

architecture Behavioral of TopLevelEntity_tb is

    -------------------------------------------------------------
    -- Inputs
    -------------------------------------------------------------
    signal clk  : STD_LOGIC := '0';
    signal rst  : STD_LOGIC := '0';
    signal trig : STD_LOGIC := '0';

    -------------------------------------------------------------
    -- CPU Debug Outputs
    -------------------------------------------------------------
    signal debug_rst     : STD_LOGIC;
    signal debug_trig    : STD_LOGIC;
    signal debug_RDY     : STD_LOGIC;
    signal debug_DIN     : STD_LOGIC_VECTOR(7 downto 0);
    signal debug_Address : STD_LOGIC_VECTOR(15 downto 0);
    signal debug_wr_rd   : STD_LOGIC;
    signal debug_cs      : STD_LOGIC;
    signal debug_DOut    : STD_LOGIC_VECTOR(7 downto 0);

    -------------------------------------------------------------
    -- Cache CPU Debug Outputs
    -------------------------------------------------------------
    signal debug_cache_cpu_add   : STD_LOGIC_VECTOR(15 downto 0);
    signal debug_cache_cpu_wr_rd : STD_LOGIC;
    signal debug_cache_cpu_cs    : STD_LOGIC;
    signal debug_cache_cpu_rdy   : STD_LOGIC;
	 
	 signal debug_cache_Current_St : STD_LOGIC_VECTOR(2 downto 0);

    -------------------------------------------------------------
    -- Cache SDRAM Debug Outputs
    -------------------------------------------------------------
    signal debug_cache_sdram_add   : STD_LOGIC_VECTOR(15 downto 0);
    signal debug_cache_sdram_wr_rd : STD_LOGIC;
    signal debug_cache_sdram_mstrb : STD_LOGIC;

    -------------------------------------------------------------
    -- Cache SRAM Debug Outputs
    -------------------------------------------------------------
    signal debug_cache_sram_dout_select : STD_LOGIC;
    signal debug_cache_sram_add         : STD_LOGIC_VECTOR(7 downto 0);
    signal debug_cache_sram_wen         : STD_LOGIC;
    signal debug_cache_sram_din_select  : STD_LOGIC;

    -------------------------------------------------------------
    -- SRAM Memory Debug Outputs
    -------------------------------------------------------------
    signal debug_SRAM_DIN  : STD_LOGIC_VECTOR(7 downto 0);
    signal debug_SRAM_DOUT : STD_LOGIC_VECTOR(7 downto 0);
    signal debug_SRAM_ADD  : STD_LOGIC_VECTOR(7 downto 0);
    signal debug_SRAM_WEN  : STD_LOGIC;

    -------------------------------------------------------------
    -- SDRAM Memory Debug Outputs
    -------------------------------------------------------------
    signal debug_SDRAM_ADD   : STD_LOGIC_VECTOR(15 downto 0);
    signal debug_SDRAM_WR_RD : STD_LOGIC;
    signal debug_SDRAM_MSTRB : STD_LOGIC;
    signal debug_SDRAM_DIN   : STD_LOGIC_VECTOR(7 downto 0);
    signal debug_SDRAM_DOUT  : STD_LOGIC_VECTOR(7 downto 0);

begin

    -------------------------------------------------------------
    -- Unit Under Test
    -------------------------------------------------------------
    uut : entity work.TopLevelEntity
        port map (
            clk  => clk,
            rst  => rst,
            trig => trig,

            -- CPU Debug Signals
            debug_rst     => debug_rst,
            debug_trig    => debug_trig,
            debug_RDY     => debug_RDY,
            debug_DIN     => debug_DIN,
            debug_Address => debug_Address,
            debug_wr_rd   => debug_wr_rd,
            debug_cs      => debug_cs,
            debug_DOut    => debug_DOut,

            -- Cache CPU Debug Signals
            debug_cache_cpu_add   => debug_cache_cpu_add,
            debug_cache_cpu_wr_rd => debug_cache_cpu_wr_rd,
            debug_cache_cpu_cs    => debug_cache_cpu_cs,
            debug_cache_cpu_rdy   => debug_cache_cpu_rdy,
				
				debug_cache_Current_St => debug_cache_Current_St,

            -- Cache SDRAM Debug Signals
            debug_cache_sdram_add   => debug_cache_sdram_add,
            debug_cache_sdram_wr_rd => debug_cache_sdram_wr_rd,
            debug_cache_sdram_mstrb => debug_cache_sdram_mstrb,

            -- Cache SRAM Debug Signals
            debug_cache_sram_dout_select => debug_cache_sram_dout_select,
            debug_cache_sram_add         => debug_cache_sram_add,
            debug_cache_sram_wen         => debug_cache_sram_wen,
            debug_cache_sram_din_select  => debug_cache_sram_din_select,

            -- SRAM Memory Debug Signals
            debug_SRAM_DIN  => debug_SRAM_DIN,
            debug_SRAM_DOUT => debug_SRAM_DOUT,
            debug_SRAM_ADD  => debug_SRAM_ADD,
            debug_SRAM_WEN  => debug_SRAM_WEN,

            -- SDRAM Memory Debug Signals
            debug_SDRAM_ADD   => debug_SDRAM_ADD,
            debug_SDRAM_WR_RD => debug_SDRAM_WR_RD,
            debug_SDRAM_MSTRB => debug_SDRAM_MSTRB,
            debug_SDRAM_DIN   => debug_SDRAM_DIN,
            debug_SDRAM_DOUT  => debug_SDRAM_DOUT
        );

    -------------------------------------------------------------
    -- Clock: 10 ns period (100 MHz)
    -------------------------------------------------------------
    clk_process : process
    begin
        while true loop
            clk <= '0';
            wait for 5 ns;

            clk <= '1';
            wait for 5 ns;
        end loop;
    end process;

    -------------------------------------------------------------
    -- Test Stimulus: 8 Instructions
    -------------------------------------------------------------
    tb : process
    begin
        -- Initial reset
        trig <= '0';
        rst  <= '1';
        wait for 20 ns;

        rst <= '0';
        wait for 60 ns;

        -- Instruction 1
        trig <= '1';
        wait for 20 ns;
        trig <= '0';
        wait for 680 ns;

        -- Instruction 2
        trig <= '1';
        wait for 20 ns;
        trig <= '0';
        wait for 40 ns;

        -- Instruction 3
        trig <= '1';
        wait for 20 ns;
        trig <= '0';
        wait for 40 ns;

        -- Instruction 4
        trig <= '1';
        wait for 20 ns;
        trig <= '0';
        wait for 40 ns;

        -- Instruction 5
        trig <= '1';
        wait for 20 ns;
        trig <= '0';
        wait for 680 ns;

        -- Instruction 6
        trig <= '1';
        wait for 20 ns;
        trig <= '0';
        wait for 680 ns;

        -- Instruction 7
        trig <= '1';
        wait for 20 ns;
        trig <= '0';
        wait for 1320 ns;

        -- Instruction 8
        trig <= '1';
        wait for 20 ns;
        trig <= '0';
        wait for 1320 ns;

        wait;
    end process;

end Behavioral;