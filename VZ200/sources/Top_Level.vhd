----------------------------------------------------------------------------------
-- Author: Denis Laurens 
-- 
-- Create Date:    21:16:26 22/11/2016 
-- Design Name: 
-- Module Name: Top_Level - Behavioral
-- Project Name: 
-- Target Devices: XC7A35T
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- Emulation of a VZ200/VZ300 computer
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.define.all;

entity Top_Level is
   port ( Clk         : in    std_logic; 
          Ps2_Clk     : in    std_logic; 
          Ps2_Data    : in    std_logic; 
          Rst         : in    std_logic; 
          RX          : in    std_logic; 
          TX          : out   std_logic; 
          SPEAKER_A   : out   std_logic; 
          SPEAKER_B   : out   std_logic;
          VGA_HSYNC_n : out   std_logic; 
          VGA_VSYNC_n : out   std_logic;
          rgb         : out   std_logic_vector(11 downto 0)
        );
end Top_Level;

architecture BEHAVIORAL of Top_Level is
   signal ClkCPU        : std_logic :=INACTIF;
   signal Clk50Mhz      : std_logic;
   signal IORQ_n        : std_logic;
   signal MREQ_n        : std_logic;
   signal RD_n          : std_logic;
   signal WR_n          : std_logic;
   signal Reset_n       : std_logic;
   signal Reset_PLL     : std_logic;
   signal RFSH_n        : std_logic;
   signal an_g          : std_logic;
   signal gm0           : std_logic;
   signal gm1           : std_logic;
   signal SynchroFrame_n: std_logic;
   signal hRAM          : std_logic;
   signal LATCH_RW      : std_logic;
   signal Key_CS        : std_logic;
   
   signal VDC_BC        : std_logic;
   signal VDC_DM        : std_logic; 
   signal K7            : std_logic;
   
   signal Raml_RW       : std_logic_vector(1 downto 0);
   signal VDU_RW        : std_logic_vector(1 downto 0);
   
   signal KeyData       : std_logic_vector(5 downto 0);
   
   signal DI            : std_logic_vector(7 downto 0);
   signal DO            : std_logic_vector(7 downto 0);
   signal QKeyboard     : std_logic_vector(7 downto 0);
   signal QVideoram     : std_logic_vector(7 downto 0);
   signal QhRam         : std_logic_vector(7 downto 0);
   signal QVZRom        : std_logic_vector(7 downto 0);   
   signal QVZDos        : std_logic_vector(7 downto 0);    
   signal QTape         : std_logic_vector(7 downto 0);
   signal QVDU          : std_logic_vector(7 downto 0);

   signal VRAMAddr      : std_logic_vector(10 downto 0);  
   signal VDU_Addr      : std_logic_vector(12 downto 0);
   signal A             : std_logic_vector(15 downto 0);
   signal QinlRAM       : std_logic_vector(15 downto 0);
   signal QlRAM         : std_logic_vector(15 downto 0);
   
   -- CPU Clk counter
   signal CntClockCPU   : integer range 0 to CPUDivision :=0;

   -- alias   
   alias B0_SPEAKER_A   : std_logic is DO(0);
   alias B1_TAPE_MSB    : std_logic is DO(1);
   alias B2_TAPE_LSB    : std_logic is DO(2);
   alias B3_DM          : std_logic is DO(3);
   alias B4_BC          : std_logic is DO(4);
   alias B5_SPEAKER_B   : std_logic is DO(5);  

   -- alias
   alias RED            : std_logic is RGB(3);
   alias GREEN          : std_logic is RGB(7);
   alias BLUE           : std_logic is RGB(11);
 
begin
  -- NOT reset
  Reset_PLL <= not Reset_n;

  -- Vertical synchronization
  VGA_VSYNC_n <= SynchroFrame_n;
  VRAMAddr    <= VDU_Addr(10 downto 0);

  -- On read, bit 7 points to the interrupt
  -- Bit 6 ACTIVE is the tape input bit.
  QKeyboard <= SynchroFrame_n&ACTIF&KeyData;
  
  -- Clock generator
  -- Clkin   => 100Mhz
  -- Clk_Out => 50Mhz
  SysClock : entity work.ClockGen
     port map (ClkIn    => Clk,
               Clk50Mhz => Clk50Mhz,
               LOCKED   => Reset_n, 
               Reset    => Rst
              );

  -- Z80    
  MCUT80 : entity work.T80se
     port map ( BUSRQ_n => ACTIF,
                CLKEN   => ACTIF,
                CLK_n   => ClkCPU,
                DI      => DI,
                INT_n   => SynchroFrame_n,
                NMI_n   => ACTIF,
                RESET_n => Reset_n,
                WAIT_n  => ACTIF,
                A       => A,
                BUSAK_n => open,
                DO      => DO,
                HALT_n  => open,
                IORQ_n  => IORQ_n,
                MREQ_n  => MREQ_n,
                M1_n    => open,
                RD_n    => RD_n,
                RFSH_n  => RFSH_n,
                WR_n    => WR_n
               );

  -- MC6847 custom 
  VDU : entity work.MC6847
     port map (an_g        => VDC_DM,
               an_s        => QVDU(7),
               CLK         => Clk50Mhz,
               css         => VDC_BC,
               gm0         => INACTIF,
               gm1         => ACTIF,
               gm2         => INACTIF,
               intn_ext    => INACTIF,
               inv_Char    => QVDU(6),
               RAMData     => QVDU,
               RAMAddr     => VDU_Addr(12 downto 0),
               VGA_BLUE    => BLUE,
               VGA_GREEN   => GREEN,
               VGA_HSYNC_n => VGA_HSYNC_n,
               VGA_RED     => RED,
               VGA_VSYNC_n => SynchroFrame_n
               );
               
  -- Keyboard management
  PS2_Controler : entity work.Keyboard
     port map (Clk      => Clk50Mhz,
               Address  => A(7 downto 0),
               Ps2_clk  => Ps2_Clk,
               Ps2_data => Ps2_Data,
               Key_CS   => Key_CS,
               Reset    => Reset_PLL,
               RD_n     => RD_n,
               KeyData  => KeyData
              );
               
  -- UART for tape (K7) file read/write and for DEBUG
  UART : entity work.MiniUART
     port map (Addr     => A(1 downto 0),
               Clk      => Clk50Mhz,
               Cs       => K7,
               Data_In  => DO,
               Rd_n     => RD_n,
               Rst      => Reset_PLL,
               Rw_n     => WR_n,
               Rx       => RX,
               Data_Out => QTape,
               TX       => TX
              );   
  
  -- Address decoder
  Decoder : entity work.AddressDecoder
     port map ( MREQ_n      => MREQ_n,
                IORQ_n      => IORQ_n,
                WR_n        => WR_n,
                RFSH_n      => RFSH_n,
                K7          => K7,
                QhRam       => QhRam,
                QlRAM        => QlRAM,
                QVZRom      => QVZRom,   
                QVZDos      => QVZDos,     
                QKeyboard   => QKeyboard,
                QVideoRam   => QVideoRam,
                QTape       => QTape,
                Address     => A,
                hRAM        => hRAM,
                Raml_RW     => Raml_RW,
                VDU_RW      => VDU_RW,
                Key_CS      => Key_CS,
                LATCH_RW    => LATCH_RW, 
                Dout        => DI
               );
              
  -- Main ROM : $0000h..$3FFFh
  SystemVZROM: entity work.VZROM
     port map ( CLK  => Clk50Mhz,
                DO   => QVZRom(7 downto 0), 
                ADDR => A(13 downto 0)
              );

  -- ROM DOS : $4000h..$5FFFh                
  SystemVZDOS: entity work.VZDOS
     port map ( CLK  => Clk50Mhz,
                DO   => QVZDos, 
                ADDR => A(12 downto 0)
              );

  -- RAM  : $6000h..$67FFh   
  --      : $7800h..$7FFFh         
  SystemRAMl : entity work.RAMl
     port map( CLK  => Clk50Mhz,
               WE   => Raml_RW,
               DI   => QinlRAM, 
               DO   => QlRAM,
               ADDR => A(10 downto 0)
             );
             
  -- MSB+LSB point to the input data
  QinlRAM <= DO&DO;

  -- VIDEORAM : $7000h..77FFh 
  VIDEORAM : entity work.VRAM 
     port map ( CLKA   => Clk50Mhz,
                WEA    => VDU_RW,
                DIA    => DO,
                DOA    => QVideoRam,
                ADDRA  => A(10 downto 0),
                CLKB   => Clk50Mhz,
                WEB    => "00",
                DIB    => x"00",
                DOB    => QVDU,
                ADDRB  => VRAMAddr
             );
    
  -- RAM SYSTEME: $8000h..$FFFFh            
  SystemRAMh : entity work.RAMh
     port map ( CLK   => Clk50Mhz,
                WE(0) => hRAM,
                ADDR  => A(14 downto 0),
                DI    => DO,
                DO    => QhRam
              );
              
---------------------------------------------
--                                         --
--         3.8Mhz clock for the CPU        --
--                                         --
---------------------------------------------
process(Clk50Mhz, CntClockCPU) 
begin
  if rising_edge(Clk50Mhz) then
    if (CntClockCPU=CPUDivision) then
      CntClockCPU <= 0;
      ClkCPU      <= not ClkCPU;  
    --
    else
      CntClockCPU <= CntClockCPU + 1;
    end if;
  end if;
end process;
 
-- Peripheral signal latching
-- B5 --> SPEAKER A
-- B4 --> VDC BACKGROUND COLOUR
-- B3 --> VDC DISPLAY MODE
-- B2 --> CASSETTE OUT (LSB)
-- B1 --> CASSETTE OUT (MSB)
-- B0 --> SPEAKER B
process(Reset_PLL, ClkCPU, LATCH_RW)
begin
  -- Asynchronous reset
  if (Reset_PLL=ACTIF) then
    VDC_BC    <= INACTIF;
    VDC_DM    <= INACTIF;
    SPEAKER_A <= INACTIF;
    SPEAKER_B <= INACTIF;
  -- Rising edge
  elsif rising_edge(ClkCPU) then
    if (LATCH_RW=ACTIF) then
      VDC_BC    <= B4_BC;
      VDC_DM    <= B3_DM;
      SPEAKER_A <= B0_SPEAKER_A;
      SPEAKER_B <= B5_SPEAKER_B;
    end if;  
  end if;
end process;

RGB(2 downto 0)  <= "111";
RGB(6 downto 4)  <= "111";
RGB(10 downto 8) <= "111";
   
end BEHAVIORAL;

