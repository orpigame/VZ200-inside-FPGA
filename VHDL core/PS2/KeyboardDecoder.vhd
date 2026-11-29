----------------------------------------------------------------------------------
-- Engineer:       Denis Laurens
-- 
-- Create Date:    08:07:58 03/13/2015 
-- Design Name: 
-- Module Name:    KeyboardDecoder - Behavioral 
-- Project Name: 
-- Target Devices: XC7A15T
-- Tool versions: 
-- Description: 
--
-- Dependencies: DEFINE.VHD  
--
-- Revision: 
-- Revision 0.01 - File Created
-- Additional Comments: 
--
-- Interface between a PS2 keyboard and the keyboard handling routine of the
-- VZ200/300 microcomputer.
-- The keyboard is scanned through the 3 least significant address bits A2..A0
-- and the data bus D7..D0.
-- After address decoding, the columns of the keyboard matrix are scanned
-- as shown below.
--
-- Keyboard column scan timing diagram
--      __________     ____________________________________________
-- (C0)           |___|
--      ______________     ________________________________________
-- (C1)               |___|
--      ______________________     ________________________________
-- (C2)                       |___|
--      __________________________     _____________________________
-- (C3)                           |___|
--      ______________________________     _________________________
-- (C4)                               |___|
--      __________________________________     _____________________
-- (C5)                                   |___|
--      ______________________________________     _________________
-- (C6)                                       |___|
--      __________________________________________     _____________
-- (C7)                                           |___|
--
-- C7..C0 are the columns; they are scanned successively according to the values
-- of A2..A0.
--
-- During the column scan, the RD_N read signal is driven low in order to
-- read the LINE vector data. This vector provides the Z80 with the HEX code
-- of the expected key, according to the key pressed on the PS2 keyboard.
--
-- Specific processing is applied to the so-called "SPECIAL" keys, which is the case
-- for the CONTROL and SHIFT keys.
--
-- Keyboard key mapping table
--
--     | 
--     | L
--     | I
--     | N
--     | E
--     |
--     |           COLUMN
--     --------------------------------->
--
--                                                                     
--  D7..D0 |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   | A2..A0 
-- --------|-------|-------|-------|-------|-------|-------|-------|-------|-------
-- Col 0   |  INSL | CTRL  |  FB   |  FD   |  FG   | SHIFT |       |  EFF  |  000
-- Col 1   |   A   |  FH   |  ENT  |       |  CAPS |  ESP  |   Q   |  RUN  |  001
-- Col 2   |   Z   |   :   |   1   |   B   |   V   |   C   |   X   |   W   |  010
-- Col 3   |   ;   |   2   |   6   |   5   |   4   |   3   |   E   |   S   |  011
-- Col 4   |   P   |   O   |   I   |   U   |   G   |   F   |   *   |   /   |  100
-- Col 5   |   9   |   8   |   7   |   ,   |   ..  |   ]   |   0   |       |  101
-- Col 6   |   D   |  PRT  |   <   |   Y   |   T   |   R   |   +   |   -   |  101
-- Col 7   |   M   |   L   |   K   |   H   |   J   |   N   |  EFFL |   =   |  111
-----------------------------------------------------------------------------------
--         |   FE  |   FD  |   FB  |   F7  |   EF  |   DF  |   BF  |   7F  | HEX code
 
---------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.define.all;

entity KeyboardDecoder is
    Port ( Clk      : in  STD_LOGIC;
           Reset    : in  STD_LOGIC;
           RD_n     : in  STD_LOGIC;
           Key_CS   : in  STD_LOGIC;
		   ps2_new  : in  STD_LOGIC;
		   ps2_code : in  STD_LOGIC_VECTOR (7 downto 0);
		   A        : in  STD_LOGIC_VECTOR (7 downto 0);
           Data     : out STD_LOGIC_VECTOR (5 downto 0)
          );
end KeyboardDecoder;

architecture Behavioral of KeyboardDecoder is

signal BreakCode : boolean;   -- Key released flag
signal MakeCode  : boolean;   -- Key pressed flag
signal Spc_CTRL  : boolean;   -- CONTROL key flag
signal Spc_SHIFT : boolean;   -- SHIFT key flag
signal Spc_BREAK : boolean;   -- BREAK key flag

signal Row  : integer range 0 to 8; -- Column counter
signal Line : std_logic_vector(5 downto 0);  -- Line counter
signal Key  : std_logic_vector(7 downto 0);  -- Latched ScanCode

-- System key ScanCode
constant BREAK_SCANCCODE : std_logic_vector(7 downto 0) := x"76"; -- BREAK key ScanCode
constant SHIFT_SCANCCODE : std_logic_vector(7 downto 0) := x"12"; -- SHIFT key ScanCode
constant CTRL_SCANCCODE  : std_logic_vector(7 downto 0) := x"14"; -- CONTROL key ScanCode
constant LEFT_SCANCCODE  : std_logic_vector(7 downto 0) := x"6B"; -- LEFT key ScanCode
constant RIGHT_SCANCCODE : std_logic_vector(7 downto 0) := x"74"; -- RIGHT key ScanCode
constant UP_SCANCCODE    : std_logic_vector(7 downto 0) := x"75"; -- UP key ScanCode
constant DOWN_SCANCCODE  : std_logic_vector(7 downto 0) := x"72"; -- DOWN key ScanCode
constant BACK_SCANCCODE  : std_logic_vector(7 downto 0) := x"66"; -- BACKSPACE key ScanCode
constant ENTER_SCANCCODE : std_logic_vector(7 downto 0) := x"5A"; -- ENTER key ScanCode
constant M_SCANCCODE     : std_logic_vector(7 downto 0) := x"4C"; -- Q key ScanCode
constant SPACE_SCANCCODE : std_logic_vector(7 downto 0) := x"29"; -- A key ScanCode
constant DOT_SCANCCODE   : std_logic_vector(7 downto 0) := x"52"; -- Z key ScanCode
constant COMMA_SCANCCODE : std_logic_vector(7 downto 0) := x"3A"; -- W key ScanCode

-- Line address of the special keys
constant LineCtrl  : std_logic_vector(5 downto 0) := "111011"; -- CONTROL key
constant LineShift : std_logic_vector(5 downto 0) := "111011"; -- SHIFT key

begin
---------------------------------------------
-- Key detection and update of the         --
-- MakeCode, BreakCode and special key     --
-- flags.                                  --
-- Key encoding:                           --
-- SCANCODE F0 SCANCODE                    --
-- E0 SCANCODE E0 F0 SCANCODE              --
-- Ex: Key A  pressed  1C                  --
--     Key A  released F0 1C               --
--     Key <- pressed  E0 1F               -- 
--     Key <- released E0 F0 1F            -- 
---------------------------------------------
process(Reset, Clk, ps2_new, ps2_code, BreakCode)
begin
  if (Reset=ACTIF) then
    Spc_CTRL  <= FALSE;
    Spc_SHIFT <= FALSE;
    Spc_BREAK <= FALSE;
    MakeCode  <= FALSE;
    BreakCode <= FALSE;
 
  elsif rising_edge(Clk) then
    if (ps2_new = ACTIF) then
      -- Special scancode processing
      -- ScanCode E0 XX.
      if (ps2_code=x"E0") then
        MakeCode  <= FALSE;
        BreakCode <= FALSE;
     
      -- Filtering of released keys
      -- Break Code --> F0 XX (BreakCode indicating a released key)
      elsif (ps2_code=x"F0") then
        -- Released key flag
        MakeCode  <= FALSE;
        BreakCode <= TRUE;
       
      -- BreakCode flag of the released key
		  -- All multi-byte keys are filtered, except the arrow keys
      elsif (BreakCode) then
        -- Clear the special key flags
        if (ps2_code=BREAK_SCANCCODE) then
          Spc_BREAK <= FALSE;
        elsif (ps2_code = CTRL_SCANCCODE) then
          Spc_CTRL <= FALSE;
        elsif (ps2_code = SHIFT_SCANCCODE) then
          Spc_SHIFT <= FALSE;
        end if;
        BreakCode <= FALSE;
        
      -- BREAK key processing
      elsif (ps2_code=BREAK_SCANCCODE) then
        Spc_BREAK <= TRUE;

      -- CONTROL key processing
      elsif (ps2_code=CTRL_SCANCCODE) then
        Spc_CTRL <= TRUE;
        
      -- SHIFT key processing
      elsif (ps2_code=SHIFT_SCANCCODE) then
        Spc_SHIFT <= TRUE;
     
      -- Store the Make Code (key pressed)
      else
        -- Mapping of the Left, Right, Up and Down keys
        -- The Left key is mapped to the M key
        if (ps2_code=LEFT_SCANCCODE) then
          Key <= M_SCANCCODE;
          
        -- The Right key is mapped to the , key
        elsif (ps2_code=RIGHT_SCANCCODE) then
          Key <= COMMA_SCANCCODE;
          
        -- The Up key is mapped to the . key
        elsif (ps2_code=UP_SCANCCODE) then
          Key <= DOT_SCANCCODE;
           
        -- The Down key is mapped to the SPACE key
        elsif (ps2_code=DOWN_SCANCCODE) then
          Key <= SPACE_SCANCCODE;   
          
        -- Other keys
        else     
          Key <= ps2_code;
        end if;
        -- Key active
        MakeCode <= TRUE;
      end if;
    end if;
  end if;
end process;

---------------------------------------------------
--  Key management                               --
--------------------------------------------------- 
process(Reset, Clk, MakeCode, Spc_CTRL, Spc_SHIFT, RD_n,
        Row, A)
begin
  if (Reset=ACTIF) then
	  Data  <= "111111";
  -- Clock rising edge
  elsif rising_edge(Clk) then
    -- Wait for a key read
	  if (MakeCode) and (Key_CS=ACTIF) and (RD_n=INACTIF) then
	    -- BREAK key processing
	    if (Spc_BREAK) then
        -- CTRL key
        if (A(1)=INACTIF) then
          Data <= LineCtrl;
        -- (-) key
        elsif (A(5)=INACTIF) then 
          Data <= LineCtrl;
        -- No key
        else
          Data <= "111111";  
        end if;

      -- If MakeCode is ACTIVE, a key has been pressed
	    elsif (MakeCode) then
        -- Unknown key
        if (Row=8) then
          Data  <= "111111";
        -- CONTROL key processing
        elsif (Spc_CTRL) and (A(1)=INACTIF) then
          Data <= LineCtrl;
        -- SHIFT key processing
        elsif (Spc_SHIFT) and (A(2)=INACTIF) then
          Data <= LineShift;
        -- Scan the current address using the column addressing.
        elsif (A(Row)=INACTIF) then
          -- Return the code of the identified key
	        Data <= Line;
		    -- No key pressed
		    else
          -- No key pressed
		      Data  <= "111111";
		    end if;
		  -- No key pressed
      else
        -- No key pressed
        Data  <= "111111";
      end if;
	  -- End of keyboard scan
	  else
      -- No key pressed
      Data <= "111111";
    end if;
  end if;
end process;

-- Address bus
        -- Key      R,          Q,           E,          nothing       W,             T
Row <=  0 when (Key=x"2D" or Key=x"1C" or Key=x"24"              or Key=x"1A" or Key=x"2C") else
        -- Key      F,          A,           D,           CTRL,        S,             G
        1 when (Key=x"2B" or Key=x"15" or Key=x"23"              or Key=x"1B" or Key=x"34") else
        -- Key      V,          Z,           C,           SHIFT,       X,             B
        2 when (Key=x"2A" or Key=x"1D" or Key=x"21"              or Key=x"22" or Key=x"32") else 
        -- Key      4,          1,           3,          nothing,      2,             5
        3 when (Key=x"25" or Key=x"16" or Key=x"26"              or Key=x"1E" or Key=x"2E") else
        -- Key      M,         SPACE,         ,,         nothing,      .,             N
        4 when (Key=x"4C" or Key=x"29" or Key=x"3A"              or Key=x"52" or Key=x"31") else
        -- Key      7,          0,           8,            -,          9,             6
        5 when (Key=x"3D" or Key=x"45" or Key=x"3E" or Key=x"4E" or Key=x"46" or Key=x"36")  else
        -- Key      U,          P,           I,           ENTER,       O,             Y
        6 when (Key=x"3C" or Key=x"4D" or Key=x"43" or Key=x"5A" or Key=x"44" or Key=x"35")  else 
        -- Key      J,          ;,           K,            :,          L,             H
        7 when (Key=x"3B" or Key=x"41" or Key=x"42" or Key=x"49" or Key=x"4B" or Key=x"33") else
        8;

-- Data bus
--                      Line  0      Line   1     Line   2     Line   3     Line   4     Line  5      Line  6      Line  7                                                                        
Line <= "011111" when (Key=x"2D" or Key=x"2B" or Key=x"2A" or Key=x"25" or Key=x"4C" or Key=x"3D" or Key=x"3C" or Key=x"3B") else  
        "101111" when (Key=x"1C" or Key=x"15" or Key=x"1D" or Key=x"16" or Key=x"29" or Key=x"45" or Key=x"4D" or Key=x"41") else 
        "110111" when (Key=x"24" or Key=x"23" or Key=x"21" or Key=x"26" or Key=x"3A" or Key=x"3E" or Key=x"43" or Key=x"42") else  
		"111011" when (             Key=x"14" or Key=x"12"                           or Key=x"4E" or Key=x"5A" or Key=x"49") else 
        "111101" when (Key=x"1A" or Key=x"1B" or Key=x"22" or Key=x"1E" or Key=x"52" or Key=x"46" or Key=x"44" or Key=x"4B") else 
        "111110" when (Key=x"2C" or Key=x"34" or Key=x"32" or Key=x"2E" or Key=x"31" or Key=x"36" or Key=x"35" or Key=x"33") else 
		"111111";
		  
end Behavioral;
