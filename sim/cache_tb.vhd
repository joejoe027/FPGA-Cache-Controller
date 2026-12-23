-- Self-checking testbench for the cache controller.
-- Connects CPU_gen, CacheController, SRAM and SDRAM directly, so no
-- ChipScope cores or Xilinx libraries are needed.
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity cache_tb is
end cache_tb;

architecture sim of cache_tb is
    constant CLK_PERIOD : time := 20 ns; -- 50 MHz board clock

    signal clk  : std_logic := '0';
    signal rst  : std_logic := '1';
    signal trig : std_logic := '0';
    signal done : boolean := false;

    signal cpu_add, sdram_add            : std_logic_vector(15 downto 0);
    signal cpu_din, cpu_dout             : std_logic_vector(7 downto 0);
    signal sdram_din, sdram_dout         : std_logic_vector(7 downto 0);
    signal sram_add                      : std_logic_vector(7 downto 0);
    signal cpu_wr_rd, cpu_cs, cpu_rdy    : std_logic;
    signal sdram_wr_rd, sdram_mstrb      : std_logic;
    signal sram_wen, din_sel, dout_sel   : std_logic;
    signal state                         : std_logic_vector(2 downto 0);
    signal trig_r                        : std_logic;

    -- Record of everything written to main memory
    type mem_t is array (0 to 65535) of std_logic_vector(7 downto 0);
    signal written   : mem_t := (others => (others => 'U'));
    signal mem_reads : natural := 0; -- cycles spent in refill states
    signal mem_writes: natural := 0; -- bytes written back

    -- The 32 bytes preloaded into every tested SDRAM block
    type block_t is array (0 to 31) of std_logic_vector(7 downto 0);
    constant PATTERN : block_t := (
        x"11", x"22", x"33", x"44", x"55", x"66", x"77", x"88",
        x"99", x"AA", x"BB", x"CC", x"DD", x"EE", x"FF", x"10",
        x"20", x"30", x"40", x"50", x"60", x"70", x"80", x"90",
        x"A0", x"B0", x"C0", x"D0", x"E0", x"F0", x"12", x"34");
begin
    clk <= not clk after CLK_PERIOD / 2 when not done else '0';

    cpu : entity work.CPU_gen port map (
        clk => clk, rst => rst, trig => trig, RDY => cpu_rdy, DIN => cpu_din,
        Address => cpu_add, wr_rd => cpu_wr_rd, cs => cpu_cs, DOut => cpu_dout,
        debug_trig => trig_r);

    cache : entity work.CacheController port map (
        clk => clk, rst => rst, CPU_ADD => cpu_add, CPU_WR_RD => cpu_wr_rd,
        CPU_CS => cpu_cs, CPU_RDY => cpu_rdy, SDRAM_ADD => sdram_add,
        SDRAM_WR_RD => sdram_wr_rd, SDRAM_MSTRB => sdram_mstrb,
        SRAM_DOUT_SELECT => dout_sel, SRAM_ADD => sram_add,
        SRAM_WEN => sram_wen, SRAM_DIN_SELECT => din_sel,
        debug_Current_St => state);

    sram_i : entity work.SRAM port map (
        clk => clk, CPU_DOUT => cpu_dout, CPU_DIN => cpu_din,
        SDRAM_DIN => sdram_din, SDRAM_DOUT => sdram_dout, SRAM_ADD => sram_add,
        SRAM_WEN => sram_wen, SRAM_DIN_SELECT => din_sel,
        SRAM_DOUT_SELECT => dout_sel);

    sdram_i : entity work.SDRAM port map (
        clk => clk, SDRAM_ADD => sdram_add, SDRAM_WR_RD => sdram_wr_rd,
        SDRAM_MSTRB => sdram_mstrb, SDRAM_DIN => sdram_din,
        SDRAM_DOUT => sdram_dout);

    monitor : process(clk)
    begin
        if rising_edge(clk) then
            if sdram_wr_rd = '1' and sdram_mstrb = '1' then
                written(to_integer(unsigned(sdram_add))) <= sdram_din;
                mem_writes <= mem_writes + 1;
            end if;
            if state = "100" or state = "101" then
                mem_reads <= mem_reads + 1;
            end if;
        end if;
    end process;

    stimulus : process
        variable failures : natural := 0;

        procedure check(ok : boolean; msg : string) is
        begin
            if not ok then
                report "FAIL: " & msg severity error;
                failures := failures + 1;
            end if;
        end procedure;

        -- Issue the next instruction and check how it was handled.
        -- path lists the states visited, e.g. "142" = S1, S4, S2.
        procedure run(n : positive; cycles : positive; path : string;
                      refill, writeback : natural) is
            variable count, len : natural := 0;
            variable seen       : string(1 to 8) := (others => ' ');
            variable last       : std_logic_vector(2 downto 0) := "000";
            variable r0, w0     : natural;
        begin
            r0 := mem_reads;
            w0 := mem_writes;
            wait until falling_edge(clk);
            trig <= '1';
            wait until falling_edge(clk) and trig_r = '1';
            trig <= '0';
            loop
                wait until falling_edge(clk);
                count := count + 1;
                if state /= last then
                    last := state;
                    if state /= "000" and len < 8 then
                        len := len + 1;
                        seen(len) := character'val(48 + to_integer(unsigned(state)));
                    end if;
                end if;
                exit when (cpu_rdy = '1' and len > 0) or count > 500;
            end loop;

            report "Instruction " & integer'image(n) & ": " &
                   integer'image(count) & " cycles, states S" & seen(1 to len);
            check(count = cycles, "instruction " & integer'image(n) &
                  " expected " & integer'image(cycles) & " cycles");
            check(seen(1 to len) = path, "instruction " & integer'image(n) &
                  " expected state path " & path);
            check(mem_reads - r0 = refill, "instruction " & integer'image(n) &
                  " wrong number of refill cycles");
            check(mem_writes - w0 = writeback, "instruction " & integer'image(n) &
                  " wrong number of bytes written back");
        end procedure;

        procedure check_read(n : positive; expected : std_logic_vector(7 downto 0)) is
        begin
            check(cpu_din = expected,
                  "instruction " & integer'image(n) & " returned wrong data");
        end procedure;

        -- A written-back block must hold the pattern plus the CPU's writes.
        procedure check_block(base : natural; off_a : natural;
                              val_a : std_logic_vector(7 downto 0); off_b : natural;
                              val_b : std_logic_vector(7 downto 0)) is
            variable expected : std_logic_vector(7 downto 0);
        begin
            for i in 0 to 31 loop
                if i = off_a then expected := val_a;
                elsif i = off_b then expected := val_b;
                else expected := PATTERN(i);
                end if;
                check(written(base + i) = expected,
                      "bad write-back at byte " & integer'image(base + i));
            end loop;
        end procedure;
    begin
        wait for 5 * CLK_PERIOD;
        rst <= '0';
        wait for 5 * CLK_PERIOD;

        run(1,  70, "142",  64, 0);   -- write AA to 1100, clean miss
        run(2,   6, "12",    0, 0);   -- write BB to 1102, hit
        run(3,   6, "13",    0, 0);   -- read 1100, hit
        check_read(3, x"AA");
        run(4,   6, "13",    0, 0);   -- read 1102, hit
        check_read(4, x"BB");
        run(5,  70, "153",  64, 0);   -- read 3346, clean miss
        check_read(5, x"77");
        run(6,  70, "153",  64, 0);   -- read 4444, clean miss
        check_read(6, x"55");
        run(7, 134, "1642", 64, 32);  -- write CC to 5504, dirty miss
        check_block(16#1100#, 0, x"AA", 2, x"BB");
        run(8, 134, "1753", 64, 32);  -- read 6606, dirty miss
        check_read(8, x"77");
        check_block(16#5500#, 4, x"CC", 4, x"CC");

        if failures = 0 then
            report "ALL TESTS PASSED";
        else
            report integer'image(failures) & " CHECK(S) FAILED" severity failure;
        end if;
        done <= true;
        wait;
    end process;
end sim;
