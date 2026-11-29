----------------------------------------------------------------------------------
-- Author: Denis Laurens  
-- 
-- Create Date: 03.11.2016 12:23:47
-- Design Name: 
-- Module Name: Keyboard - Behavioral
-- Project Name: 
-- Target Devices: XC7A15T
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Keyboard is
   port ( Clk      : in    std_logic; 
          Ps2_clk  : in    std_logic; 
          Ps2_data : in    std_logic; 
          Reset    : in    std_logic; 
          Key_CS   : in    std_logic;
          RD_n     : in    std_logic; 
          Address  : in    std_logic_vector(7 downto 0); 
          KeyData  : out   std_logic_vector(5 downto 0) 
        );
end Keyboard;

architecture BEHAVIORAL of Keyboard is
   signal Row      : std_logic_vector(2 downto 0);
   signal Ps2_Code : std_logic_vector(7 downto 0);
   signal Ps2_New  : std_logic;
   
begin
   PS2_Kboard : entity work.ps2_keyboard
      port map (clk          => Clk,
                ps2_clk      => Ps2_clk,
                ps2_data     => Ps2_data,
                ps2_code     => Ps2_Code,
                ps2_code_new => Ps2_New
                );
   
   Decoder : entity work.KeyboardDecoder
      port map (Clk      => Clk,
                RD_n     => RD_n,
                Key_CS   => Key_CS,
                A        => Address,
                ps2_code => Ps2_Code,
                ps2_new  => Ps2_New,
                Reset    => Reset,
                Data     => KeyData
               );
end BEHAVIORAL;

