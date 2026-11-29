-- BRAMGenerator (Denis Laurens (c)2017) 
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.numeric_std.all;

Library UNIMACRO;
use UNIMACRO.vcomponents.all;

entity VRAM is
  port (
         CLKA  : in  std_logic;
         WEA   : in  std_logic_vector(1 downto 0);
         DIA   : in  std_logic_vector(7 downto 0);
         DOA   : out std_logic_vector(7 downto 0);
         ADDRA : in  std_logic_vector(10 downto 0);
         CLKB  : in  std_logic;
         WEB   : in  std_logic_vector(1 downto 0);
         DIB   : in  std_logic_vector(7 downto 0);
         DOB   : out std_logic_vector(7 downto 0);
         ADDRB : in  std_logic_vector(10 downto 0)
       );
end;

architecture RTL of VRAM is

signal DOUT0 : std_logic_vector(15 downto 0);
signal DOUT1 : std_logic_vector(15 downto 0);
signal DIN0  : std_logic_vector(15 downto 0);
signal DIN1  : std_logic_vector(15 downto 0);

begin  

DOA    <= DOUT0(7 downto 0);
DOB    <= DOUT1(7 downto 0);
DIN0  <= "00000000"&DIA;
DIN1  <= "00000000"&DIB;

VRAM0 : BRAM_TDP_MACRO
      generic map (
        BRAM_SIZE     => "36Kb", -- Target BRAM, "18Kb" or "36Kb"
        DEVICE        => "7SERIES", -- Target Device: "VIRTEX5", "7SERIES", "VIRTEX6, "SPARTAN6"
        READ_WIDTH_A  => 16,   -- Valid values are 1-72 (37-72 only valid when BRAM_SIZE="36Kb"
        READ_WIDTH_B  => 16,   -- Valid values are 1-72 (37-72 only valid when BRAM_SIZE="36Kb"
        WRITE_WIDTH_A => 16,   -- Valid values are 1-72 (37-72 only valid when BRAM_SIZE="36Kb"
        WRITE_WIDTH_B => 16,   -- Valid values are 1-72 (37-72 only valid when BRAM_SIZE="36Kb"
        WRITE_MODE_A  => "WRITE_FIRST", -- "WRITE_FIRST", "READ_FIRST" or "NO_CHANGE"
        WRITE_MODE_B  => "READ_FIRST" -- "WRITE_FIRST", "READ_FIRST" or "NO_CHANGE"
      )
      port map ( DIA    => DIN0(15 downto 0),
                 DIB    => DIN1(15 downto 0),
                 DOA    => DOUT0(15 downto 0),
                 DOB    => DOUT1(15 downto 0),
                 RSTA   => '0',
                 RSTB   => '0',
                 REGCEA => '0',
                 REGCEB => '0',
                 ADDRA  => ADDRA,
                 ADDRB  => ADDRB,
                 CLKA   => CLKA,
                 CLKB   => CLKB,
                 ENA   => '1',
                 ENB   => '1',
                 WEA    => WEA,
                 WEB    => WEB
               );

end RTL;
