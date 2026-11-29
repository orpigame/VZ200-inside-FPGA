-- BRAMGenerator (Denis Laurens (c)2017) 
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.numeric_std.all;

Library UNIMACRO;
use UNIMACRO.vcomponents.all;

entity RAML is
  port (
         CLK  : in  std_logic;
         WE   : in  std_logic_vector(1 downto 0);
         DI   : in  std_logic_vector(15 downto 0);
         DO   : out std_logic_vector(15 downto 0);
         ADDR : in  std_logic_vector(10 downto 0)
       );
end;

architecture RTL of RAML is


begin  


RAML0 : BRAM_SINGLE_MACRO
      generic map (
        BRAM_SIZE   => "36Kb", -- Target BRAM, "18Kb" or "36Kb"
        DEVICE      => "7SERIES", -- Target Device: "VIRTEX5", "7SERIES", "VIRTEX6, "SPARTAN6"
        WRITE_WIDTH => 16,   -- Valid values are 1-72 (37-72 only valid when BRAM_SIZE="36Kb"
        READ_WIDTH  => 16    -- Valid values are 1-72 (37-72 only valid when BRAM_SIZE="36Kb"
      )
      port map ( DI    => DI(15 downto 0),
                 DO    => DO(15 downto 0),
                 RST   => '0',
                 REGCE => '0',
                 ADDR  => ADDR,
                 CLK   => CLK,
                 EN    => '1',
                 WE    => WE
               );

end RTL;
