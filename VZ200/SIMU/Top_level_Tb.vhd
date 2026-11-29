-- Test bench of the VZ200 top level.
--
-- Originally generated from schematic C:\Alice32K\Top_Level.sch
-- (Sun Aug 09 16:41:26 2015). Updated on 29 November 2026 for the current
-- ports of Top_Level: 12-bit rgb bus, VGA_HSYNC_n / VGA_VSYNC_n, and the
-- 100 MHz board clock of the Basys 3 expected by the MMCM (ClockGen,
-- CLKIN1_PERIOD = 10 ns).
LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;
LIBRARY UNISIM;
USE UNISIM.Vcomponents.ALL;

ENTITY Top_Level_tb IS
END Top_Level_tb;
ARCHITECTURE behavioral OF Top_Level_tb IS

   COMPONENT Top_Level is
   PORT(  Clk         : IN  STD_LOGIC;
          Ps2_Clk     : IN  STD_LOGIC;
          Ps2_Data    : IN  STD_LOGIC;
          Rst         : IN  STD_LOGIC;
          RX          : IN  STD_LOGIC;
          TX          : OUT STD_LOGIC;
          SPEAKER_A   : OUT STD_LOGIC;
          SPEAKER_B   : OUT STD_LOGIC;
          VGA_HSYNC_n : OUT STD_LOGIC;
          VGA_VSYNC_n : OUT STD_LOGIC;
          rgb         : OUT STD_LOGIC_VECTOR(11 downto 0)
          );
   END COMPONENT;

   SIGNAL Clk         : STD_LOGIC := '0';
   SIGNAL Ps2_Clk     : STD_LOGIC := '1';   -- PS/2 lines idle (pulled up)
   SIGNAL Ps2_Data    : STD_LOGIC := '1';
   SIGNAL Rst         : STD_LOGIC := '1';
   SIGNAL RX          : STD_LOGIC := '1';   -- UART line idle
   SIGNAL TX          : STD_LOGIC;
   SIGNAL SPEAKER_A   : STD_LOGIC;
   SIGNAL SPEAKER_B   : STD_LOGIC;
   SIGNAL VGA_HSYNC_n : STD_LOGIC;
   SIGNAL VGA_VSYNC_n : STD_LOGIC;
   SIGNAL rgb         : STD_LOGIC_VECTOR(11 downto 0);

   -- Colour bit of each component (the three other bits are held at 1)
   ALIAS VGA_RED   : STD_LOGIC IS rgb(3);
   ALIAS VGA_GREEN : STD_LOGIC IS rgb(7);
   ALIAS VGA_BLUE  : STD_LOGIC IS rgb(11);

   -- 100 MHz oscillator of the Basys 3 (pin W5)
   constant Clock_period : time := 10 ns;

BEGIN

   UUT: Top_Level PORT MAP(
      Clk         => Clk,
      Ps2_Clk     => Ps2_Clk,
      Ps2_Data    => Ps2_Data,
      Rst         => Rst,
      RX          => RX,
      TX          => TX,
      SPEAKER_A   => SPEAKER_A,
      SPEAKER_B   => SPEAKER_B,
      VGA_HSYNC_n => VGA_HSYNC_n,
      VGA_VSYNC_n => VGA_VSYNC_n,
      rgb         => rgb
   );

   Clock_process : process
   begin
     Clk <= '0';
     wait for Clock_period/2;
     Clk <= '1';
     wait for Clock_period/2;
   end process;

-- *** Test Bench - User Defined Section ***
   tb : PROCESS
   BEGIN
      -- Rst resets the MMCM (BTNC): the machine starts when it is locked
      Rst <= '1';
      wait for 10 us;
      Rst <= '0';

      WAIT; -- will wait forever
   END PROCESS;
-- *** End Test Bench - User Defined Section ***

END;
