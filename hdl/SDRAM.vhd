library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity SDRAM is
    Port (
        clk         : in STD_LOGIC;

        SDRAM_ADD   : in STD_LOGIC_VECTOR(15 downto 0);
        SDRAM_WR_RD : in STD_LOGIC;
        SDRAM_MSTRB : in STD_LOGIC;
        SDRAM_DIN   : in STD_LOGIC_VECTOR(7 downto 0);
        SDRAM_DOUT  : out STD_LOGIC_VECTOR(7 downto 0);

        -- Debug Signals
        debug_SDRAM_ADD   : out STD_LOGIC_VECTOR(15 downto 0);
        debug_SDRAM_WR_RD : out STD_LOGIC;
        debug_SDRAM_MSTRB : out STD_LOGIC;
        debug_SDRAM_DIN   : out STD_LOGIC_VECTOR(7 downto 0);
        debug_SDRAM_DOUT  : out STD_LOGIC_VECTOR(7 downto 0)
    );
end SDRAM;

architecture Behavioral of SDRAM is

    type SDRAM_ARRAY is array (0 to 32767) of STD_LOGIC_VECTOR(7 downto 0); -- supposed to be 2^16 but will cut it to 2^15 for hardware memory constraints

    signal SDRAM_MEMORY : SDRAM_ARRAY := (
        -- Instruction 1
        16#1100# => X"11", 16#1101# => X"22", 16#1102# => X"33", 16#1103# => X"44",
        16#1104# => X"55", 16#1105# => X"66", 16#1106# => X"77", 16#1107# => X"88",
        16#1108# => X"99", 16#1109# => X"AA", 16#110A# => X"BB", 16#110B# => X"CC",
        16#110C# => X"DD", 16#110D# => X"EE", 16#110E# => X"FF", 16#110F# => X"10",
        16#1110# => X"20", 16#1111# => X"30", 16#1112# => X"40", 16#1113# => X"50",
        16#1114# => X"60", 16#1115# => X"70", 16#1116# => X"80", 16#1117# => X"90",
        16#1118# => X"A0", 16#1119# => X"B0", 16#111A# => X"C0", 16#111B# => X"D0",
        16#111C# => X"E0", 16#111D# => X"F0", 16#111E# => X"12", 16#111F# => X"34",

        -- Instruction 5
        16#3340# => X"11", 16#3341# => X"22", 16#3342# => X"33", 16#3343# => X"44",
        16#3344# => X"55", 16#3345# => X"66", 16#3346# => X"77", 16#3347# => X"88",
        16#3348# => X"99", 16#3349# => X"AA", 16#334A# => X"BB", 16#334B# => X"CC",
        16#334C# => X"DD", 16#334D# => X"EE", 16#334E# => X"FF", 16#334F# => X"10",
        16#3350# => X"20", 16#3351# => X"30", 16#3352# => X"40", 16#3353# => X"50",
        16#3354# => X"60", 16#3355# => X"70", 16#3356# => X"80", 16#3357# => X"90",
        16#3358# => X"A0", 16#3359# => X"B0", 16#335A# => X"C0", 16#335B# => X"D0",
        16#335C# => X"E0", 16#335D# => X"F0", 16#335E# => X"12", 16#335F# => X"34",

        -- Instruction 6
        16#4440# => X"11", 16#4441# => X"22", 16#4442# => X"33", 16#4443# => X"44",
        16#4444# => X"55", 16#4445# => X"66", 16#4446# => X"77", 16#4447# => X"88",
        16#4448# => X"99", 16#4449# => X"AA", 16#444A# => X"BB", 16#444B# => X"CC",
        16#444C# => X"DD", 16#444D# => X"EE", 16#444E# => X"FF", 16#444F# => X"10",
        16#4450# => X"20", 16#4451# => X"30", 16#4452# => X"40", 16#4453# => X"50",
        16#4454# => X"60", 16#4455# => X"70", 16#4456# => X"80", 16#4457# => X"90",
        16#4458# => X"A0", 16#4459# => X"B0", 16#445A# => X"C0", 16#445B# => X"D0",
        16#445C# => X"E0", 16#445D# => X"F0", 16#445E# => X"12", 16#445F# => X"34",

        -- Instruction 7
        16#5500# => X"11", 16#5501# => X"22", 16#5502# => X"33", 16#5503# => X"44",
        16#5504# => X"55", 16#5505# => X"66", 16#5506# => X"77", 16#5507# => X"88",
        16#5508# => X"99", 16#5509# => X"AA", 16#550A# => X"BB", 16#550B# => X"CC",
        16#550C# => X"DD", 16#550D# => X"EE", 16#550E# => X"FF", 16#550F# => X"10",
        16#5510# => X"20", 16#5511# => X"30", 16#5512# => X"40", 16#5513# => X"50",
        16#5514# => X"60", 16#5515# => X"70", 16#5516# => X"80", 16#5517# => X"90",
        16#5518# => X"A0", 16#5519# => X"B0", 16#551A# => X"C0", 16#551B# => X"D0",
        16#551C# => X"E0", 16#551D# => X"F0", 16#551E# => X"12", 16#551F# => X"34",

        -- Instruction 8
        16#6600# => X"11", 16#6601# => X"22", 16#6602# => X"33", 16#6603# => X"44",
        16#6604# => X"55", 16#6605# => X"66", 16#6606# => X"77", 16#6607# => X"88",
        16#6608# => X"99", 16#6609# => X"AA", 16#660A# => X"BB", 16#660B# => X"CC",
        16#660C# => X"DD", 16#660D# => X"EE", 16#660E# => X"FF", 16#660F# => X"10",
        16#6610# => X"20", 16#6611# => X"30", 16#6612# => X"40", 16#6613# => X"50",
        16#6614# => X"60", 16#6615# => X"70", 16#6616# => X"80", 16#6617# => X"90",
        16#6618# => X"A0", 16#6619# => X"B0", 16#661A# => X"C0", 16#661B# => X"D0",
        16#661C# => X"E0", 16#661D# => X"F0", 16#661E# => X"12", 16#661F# => X"34",

        others => X"00"
    );

    signal sdram_add_value : integer range 0 to 32767 := 0; -- supposed to be 2^16 but will cut it to 2^15 for hardware memory constraints 

    -- Debug Output Signals
    signal w_SDRAM_DOUT : STD_LOGIC_VECTOR(7 downto 0) := (others => '0');

begin

    sdram_add_value <= conv_integer(SDRAM_ADD(14 downto 0));

    -------------------------------------------------------------
    -- Block Management
    -------------------------------------------------------------

    BlockManagement : process(clk)
    begin
        if (clk'event and clk = '1') then

            -- Write to SDRAM
            if (SDRAM_WR_RD = '1') then

                if (SDRAM_MSTRB = '1') then
                    SDRAM_MEMORY(sdram_add_value) <= SDRAM_DIN;
                end if;

                w_SDRAM_DOUT <= (others => '0');

            -- Read from SDRAM
            elsif (SDRAM_WR_RD = '0') then
                w_SDRAM_DOUT <= SDRAM_MEMORY(sdram_add_value);
            else
                w_SDRAM_DOUT <= (others => '0');
            end if;
        end if;
    end process;

    -------------------------------------------------------------
    -- Output Connections
    -------------------------------------------------------------

    SDRAM_DOUT <= w_SDRAM_DOUT;

    -------------------------------------------------------------
    -- Debug Output Connections
    -------------------------------------------------------------

    debug_SDRAM_ADD <= SDRAM_ADD;
    debug_SDRAM_WR_RD <= SDRAM_WR_RD;
    debug_SDRAM_MSTRB <= SDRAM_MSTRB;
    debug_SDRAM_DIN <= SDRAM_DIN;
    debug_SDRAM_DOUT <= w_SDRAM_DOUT;

end Behavioral;