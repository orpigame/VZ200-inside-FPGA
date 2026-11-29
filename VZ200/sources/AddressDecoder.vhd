----------------------------------------------------------------------------------
-- Author: Denis Laurens 
-- 
-- Create Date:    21:16:26 22/11/2016 
-- Design Name: 
-- Module Name:    AddressDecoder - Behavioral 
-- Project Name: 
-- Target Devices: XC7A15T (ARTIX 7) 
-- Tool versions: 
-- Description: 
--
-- Dependencies: DEFINE.VHD 
--
-- Revision: 
-- Revision 0.01 - File Created
-- Additional Comments: 
--
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.define.all; 

entity AddressDecoder is
    Port ( MREQ_n      : in  STD_LOGIC;
           IORQ_n      : in  STD_LOGIC;
           WR_n        : in  STD_LOGIC;
           RFSH_n      : in  STD_LOGIC;
           QVideoRam   : in  STD_LOGIC_VECTOR(7 downto 0);
           QhRam       : in  STD_LOGIC_VECTOR(7 downto 0);
           QVZRom      : in  STD_LOGIC_VECTOR(7 downto 0);		
           QVZDos      : in  STD_LOGIC_VECTOR(7 downto 0);		  
           QKeyboard   : in  STD_LOGIC_VECTOR(7 downto 0);
		   QTape       : in  STD_LOGIC_VECTOR(7 downto 0);
		   QlRAM       : in  STD_LOGIC_VECTOR(15 downto 0);
           Address     : in  STD_LOGIC_VECTOR(15 downto 0);
           K7          : out STD_LOGIC;
           hRAM        : out STD_LOGIC;
           Key_CS      : out STD_LOGIC;
		   LATCH_RW    : out STD_LOGIC; -- Latch signal
		   VDU_RW      : out STD_LOGIC_VECTOR(1 downto 0);
		   Raml_RW     : out STD_LOGIC_VECTOR(1 downto 0);
           Dout        : out STD_LOGIC_VECTOR(7 downto 0)
         );
end AddressDecoder;

architecture Behavioral of AddressDecoder is

-- ROM addresses
constant VZROM_Address      : std_logic_vector(15 downto 0) :=x"4000";
constant VZDOS_Address      : std_logic_vector(15 downto 0) :=x"6000";

-- Peripheral addresses
constant Peripheral_Address : std_logic_vector(15 downto 0) :=x"7000";

-- RAM addresses
constant Cartridge_Address  : std_logic_vector(15 downto 0) :=x"6800";
constant VIDEORAM_Address   : std_logic_vector(15 downto 0) :=x"7800";
constant lRAM_Address       : std_logic_vector(15 downto 0) :=x"8000";

-- We only keep the LSB of the address
alias AddressIO             : std_logic_vector(7 downto 0) is Address(7 downto 0);

-- Internal signals
signal hRam_Cs              : std_logic;
signal lRam_Cs0             : std_logic;
signal lRam_Cs1             : std_logic;
signal VRAM_CS              : std_logic;
signal Latch_Cs             : std_logic;

begin

----------------------------------------------------------------------------
--
--                          MAPPING
--
-- Memory address decoding:
-- $8000 - $FFFF --> 32KB high RAM
-- $7800 - $7FFF --> 2KB low RAM
-- $7000 - $77FF --> 2KB VIDEORAM
-- $6800 - $6FFF --> Keyboard, tape, sound and MC6847 mode management
-- $6000 - $67FF --> 2KB cartridge area RAM
-- $4000 - $5FFF --> 8KB DOS ROM
-- $0000 - $3FFF --> 16KB ROM
--
-- I/O address decoding based solely on the LSB of the address bus
-- $E0 -- $E3 --> Tape management
----------------------------------------------------------------------------
process(Address, RFSH_n, MREQ_n, WR_n, IORQ_n, QhRam, QVZRom, QVZDos,  
        QKeyboard, QTape, QlRam, QVideoRam, QlRAM)
begin
  -- Memory addresses are processed when MREQ_n=0 and IORQ_n=1
  if (MREQ_n=INACTIF and IORQ_n=ACTIF and RFSH_n=ACTIF) then
    K7 <= INACTIF;
    -- ROM addressing ($0000 - $3FFF)
    if (Address<VZROM_Address) then
      Dout     <= QVZRom;
      hRam_Cs  <= INACTIF;
      lRam_Cs0 <= INACTIF;
      lRam_Cs1 <= INACTIF;
      VRAM_CS  <= INACTIF;
      Latch_Cs <= INACTIF;
		
    -- DOS ROM addressing ($4000 - $5FFF)
    elsif (Address<VZDOS_Address) then
      Dout     <= QVZDos;
      hRam_Cs  <= INACTIF;
      lRam_Cs0 <= INACTIF;
      lRam_Cs1 <= INACTIF;
      VRAM_CS  <= INACTIF;
      Latch_Cs <= INACTIF;
      
    -- Cartridge RAM addressing ($6000 - $67FF)
    elsif (Address<Cartridge_Address) then
      -- LSB fetch
      Dout     <= QlRam(7 downto 0);
      hRam_Cs  <= INACTIF;
      lRam_Cs0 <= ACTIF;
      lRam_Cs1 <= INACTIF;
      VRAM_CS  <= INACTIF;
      Latch_Cs <= INACTIF;
            
    -- Peripheral addressing ($6800 - $6FFF)
    elsif (Address<Peripheral_Address) then
      hRam_Cs  <= INACTIF;
      lRam_Cs0 <= INACTIF;
      lRam_Cs1 <= INACTIF;
      VRAM_CS  <= INACTIF;
      Latch_Cs <= ACTIF;
      -- Read the data returned by the keyboard
      Dout     <= QKeyboard;  
      
    -- VIDEORAM addressing ($7000 - $77FF)
    elsif (Address<VIDEORAM_Address) then
      Dout     <= QVideoRam;
      VRAM_CS  <= ACTIF;
      hRam_Cs  <= INACTIF;
      lRam_Cs0 <= INACTIF;
      lRam_Cs1 <= INACTIF;
      Latch_Cs <= INACTIF;
      
    -- RAM addressing ($7800 - $7FFF)
    elsif (Address<lRAM_Address) then
      -- MSB fetch
      Dout     <= QlRam(15 downto 8);
      hRam_Cs  <= INACTIF;
      lRam_Cs0 <= INACTIF;
      lRam_Cs1 <= ACTIF;
      VRAM_CS  <= INACTIF;
      Latch_Cs <= INACTIF;

    -- RAM addressing ($8000 - $FFFF)
    else
      Dout     <= QhRam;
      hRam_Cs  <= ACTIF;
      lRam_Cs0 <= INACTIF;
      lRam_Cs1 <= INACTIF;
      VRAM_CS  <= INACTIF;
      Latch_Cs <= INACTIF;
    end if;
    
  -- I/O operations are handled when MREQ_n=1 and IORQ_n=0
  -- The I/O address is located in the LSB of the address
  -- and the data in the MSB.
  elsif (MREQ_n=ACTIF and IORQ_n=INACTIF) then
    hRam_Cs  <= INACTIF;
    lRam_Cs0 <= INACTIF;
    lRam_Cs1 <= INACTIF;
    VRAM_CS  <= INACTIF;
    Latch_Cs <= INACTIF; 
    
    -- Addressing zone ($E0 - $E3)
    -- Serial link management
    -- $E0: Command register
    -- $E1: Status and control register
    -- $E2: Receive register
    -- $E3: Transmit register
    if (AddressIO>x"DF" and AddressIO<x"E4") then
      Dout <= QTape;     
      K7   <= ACTIF;
    
    -- We are outside the addressing scope
    else
      Dout <= (others=>'1');     
      K7   <= INACTIF;
    end if;   
    
  -- I/O management
  else
    K7       <= INACTIF;
    hRam_Cs  <= INACTIF;
    lRam_Cs0 <= INACTIF;
    lRam_Cs1 <= INACTIF;
    VRAM_CS  <= INACTIF;
    Latch_Cs <= INACTIF;
    Dout     <= (others=>'1'); 
  end if;
end process;

-- RAM read/write signal.
-- A write operation occurs when WR_n is ACTIVE; otherwise,
-- a read operation takes place.
hRAM <= ACTIF when(WR_n=INACTIF and hRam_Cs=ACTIF) else
        INACTIF;

-- Video RAM read/write
VDU_RW <= "01" when(WR_n=INACTIF and VRAM_CS=ACTIF) else
          "00";

-- LATCH latching for the video and sound management
LATCH_RW <= ACTIF when(WR_n=INACTIF and Latch_Cs=ACTIF) else
            INACTIF;

-- Keyboard read
Key_CS <= Latch_Cs;

-- 16-bit RAM management
Raml_RW <= "01" when(WR_n=INACTIF and lRam_Cs0=ACTIF) else 
           "10" when(WR_n=INACTIF and lRam_Cs1=ACTIF) else 
           "00";
           
end Behavioral;

