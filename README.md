# VZ200 inside FPGA

Emulation of the **VTech VZ200** home computer (Video Technology, 1983, also
sold as the Laser 200, Texet TX8000 and Dick Smith VZ200) on a Digilent
**Basys 3** board (AMD Artix-7 XC7A35T). Developer: **D. Laurens**.

## The project

The VZ200 is a small and inexpensive machine built around a **Z80**
processor and the **Motorola MC6847 VDG** (video display generator), the
same video chip as the Dragon 32 and the TRS-80 Color Computer. The machine is
entirely described in VHDL and runs on a single FPGA board: the Z80, the
MC6847, the 2 KB video RAM, 36 KB of RAM, the BASIC and DOS ROMs, the
keyboard matrix fed by a PS/2 keyboard, the speaker and a serial link that
replaces the tape recorder. The MC6847 is a VHDL core written by the author
and shared with the [Dragon 32 emulation](https://github.com/orpigame/Dragon32-inside-FPGA);
it produces a **VGA 640 x 480 at 60 Hz** picture.

The bitstream contains the BASIC V2.0 and DOS V1.2 ROMs and has been checked
on the Basys 3 board; programs in `.vz` format are loaded from the PC with
**K7TapeRecorder**.

> **ROMs not included.** The VZ200 BASIC ROM, the DOS ROM and the MC6847
> character ROM are **not distributed** in this repository. The project
> cannot be rebuilt without them. See [ROMs not included](#roms-not-included)
> below.

## Documentation

The operation of the emulation is described in detail (architecture, clocks,
memory map, the $6800 latch and keyboard port, the two video modes of the
MC6847 and the way it addresses the video RAM, colours, keyboard matrix,
frame interrupt, tape over the serial link and the ROM changes, differences
from the original machine, known limitations) on the documentation website:
https://orpigame.github.io/VZ200-inside-FPGA/ (folder `docs/`).

## Repository content

```
VZ200/
  sources/
    Top_Level.vhd          Top level of the VZ200: CPU clock, latch, connections
    AddressDecoder.vhd     Memory map, I/O ports $E0-$E3, data multiplexer
    ClockGen.vhd           Clock generation (MMCM): 100 MHz -> 50 MHz
    RAMH.VHD               32 KB RAM, $8000-$FFFF
    RAML.VHD               2 x 2 KB RAM, $6000-$67FF and $7800-$7FFF (one BRAM)
    VRAM.VHD               2 KB dual-port video RAM (CPU port + VDG port)
  CmodA7_Master.xdc        Pin and clock constraints for the Basys 3
  SIMU/Top_level_Tb.vhd    Simulation test bench
  SIMU/*.wcfg              Simulation waveform configuration
VHDL core/
  Z80/                     Z80 processor (T80 core, see below)
  MC6847/                  MC6847 VDG (VGA output)
  PS2/                     PS/2 keyboard interface and VZ200 keyboard matrix
  UART/                    Serial link used for tape loading
  define.vhd               Common constants
bitstream/
  VZ200.bit                Ready-to-load bitstream for the Basys 3
tools/
  K7TapeRecorder/          Tape loading tool for Windows (K7TapeRecorder.exe)
docs/
  index.html, figures/     Documentation of the emulation (GitHub Pages)
  images/                  Pictures of this presentation
```

## Project history

* **November 2014: the VDG.** The first VHDL version of the MC6847 VDG dates
  back to November 2014.
* **November 2016 to January 2018: the VZ200.** The machine is built around
  the T80 Z80 core and the MC6847, with the tape routines of the ROMs
  redirected to a UART.
* **November 2026: the reviewed VDG.** The VZ200 takes the MC6847 core
  reviewed and validated for the Dragon 32 (reverse-video text, upward
  counting, no reset latches) and is rebuilt with Vivado 2024.1 for the
  Basys 3.

## Features

* **Z80 CPU** at 3.571 MHz (50 MHz / 14), without wait states.
* **MC6847 VDG** wired as on the VZ200: **mode 0**, 32 x 16 text with
  reverse video and semigraphics 4 (8 colours), and **mode 1**, CG2 graphics
  of 128 x 64 dots in 4 colours, with both colour sets (CSS). Each VDG dot
  becomes 2 x 2 VGA pixels: the 256 x 192 picture is shown as a centred
  512 x 384 window, with the border colour of the mode.
* **Dual-port video RAM**: the processor and the VDG never compete for the
  video memory, so the picture has none of the interference of the original
  machine.
* **Memory**: 16 KB BASIC V2.0 ROM, 8 KB DOS V1.2 ROM, 36 KB of RAM
  ($6000-$67FF, $7800-$FFFF) and 2 KB of video RAM ($7000-$77FF).
* **Latch at $6800**: mode (A/G), colour set (CSS) and the two speaker bits.
* **Frame interrupt**: the vertical sync of the VDG drives the INT input of
  the Z80 and bit 7 of $6800, as on the original machine.
* **PS/2 keyboard** translated into the VZ200 keyboard matrix (AZERTY
  layout, see [Keyboard](#ps2-keyboard-pmod-jc)).
* **Sound**: the speaker bit 5 of the latch on one pin for a buzzer.
* **Tape loading over the USB serial link**: the tape routines of the BASIC
  ROM are redirected to a small UART at I/O ports $E0-$E3, and `.vz` files are
  sent from the PC with **K7TapeRecorder** (`tools/K7TapeRecorder/`).

## Target board: Digilent Basys 3

| Item | Characteristics |
|---|---|
| FPGA | AMD (Xilinx) **Artix-7 XC7A35T-1CPG236C** |
| Resources | 33,280 logic cells, 1,800 Kb of block RAM (50 x 36 Kb BRAM), 90 DSP slices, 5 clock management tiles |
| Board clock | 100 MHz oscillator (pin W5) |
| Internal clocks | 50 MHz system clock (MMCM); 25 MHz VGA pixel clock; 3.571 MHz for the CPU |
| Resources used | 1,529 LUTs (7 %), 445 registers, 16.5 BRAM tiles (33 %), 1 MMCM |
| Power and programming | Micro-USB port, which also provides the serial link with the PC |
| Development tool | AMD Vivado 2024.1 |

The constraints file keeps the name `CmodA7_Master.xdc`, but its pins are
those of the **Basys 3**.

## Connectors used

![Basys 3 board and VZ200 connections](docs/images/basys3_connections.png)

*Schematic view of the board (not to scale) with the buzzer, the PS/2 module,
the VGA monitor, the PC link and the reset button.*

### Summary

| Connector | Board pin | FPGA pin | Signal | Function |
|---|---|---|---|---|
| Pmod **JC** | JC1 | K17 | `Ps2_Data` | PS/2 keyboard data |
| Pmod **JC** | JC3 | N17 | `Ps2_Clk` | PS/2 keyboard clock |
| Pmod **JC** | JC5 / JC6 | — | GND / VCC 3.3 V | PS/2 module supply |
| Pmod **JA** | JA1 | J1 | `SPEAKER_B` | Buzzer |
| Pmod **JA** | JA5 or JA11 | — | GND | Buzzer ground |
| **BTNC** push button (centre) | — | U18 | `Rst` | Reset |
| **VGA** | — | see below | `rgb`, `VGA_HSYNC_n`, `VGA_VSYNC_n` | Monitor |
| **Micro-USB** (USB-UART bridge) | — | A18 / B18 | TX / RX | Tape loading from the PC |
| Clock | — | W5 | `Clk` | 100 MHz |

On the Basys 3 Pmod connectors, pins 1 to 6 form one row and pins 7 to 12 the
other; in each row, pin 5 (or 11) is ground and pin 6 (or 12) is 3.3 V.

The second speaker output, `SPEAKER_A` (bit 0 of the latch), is constrained
on pin R3, which is the pin of switch **SW11** on the Basys 3: keep it in mind
before using SW11 (see the known limitations in the documentation).

### Buzzer (Pmod JA)

Sound is output on pin **JA1** (FPGA pin J1), at 3.3 V logic level. The buzzer
is connected between JA1 and a ground pin of the same connector (JA5 or JA11).
It carries bit 5 of the $6800 latch, one of the two speaker bits of the
VZ200, which is enough for the `SOUND` command of BASIC and for the games.

### PS/2 keyboard (Pmod JC)

The keyboard is connected through a **PS/2 Pmod module** (mini-DIN socket to
I/O pins) plugged into pins **JC1 to JC6**, with the FPGA internal pull-ups
enabled on both lines. The keys are decoded by position for a French
**AZERTY** keyboard: the key marked A gives the A of the VZ200, and the top
row gives the digits without Shift. Special keys of the VZ200:

| VZ200 key | PC key (AZERTY) |
|---|---|
| RETURN | Enter |
| SHIFT | Left Shift |
| CTRL | Left Ctrl |
| BREAK (CTRL + -) | Esc |
| - | ) (right of 0) |
| . | ù |
| Cursor (CTRL + M, `,`, `.`, SPACE) | Ctrl + arrow keys |

The decoder keeps one key at a time, besides SHIFT and CTRL. The full matrix
is given in the documentation.

### Reset

The **centre push button (BTNC)** resets the clock manager: the whole machine
is held in reset until the clock is locked again, then restarts.

### VGA output

The picture is **VGA, 640 x 480 at 60 Hz** (25 MHz pixel clock, 31.25 kHz
line rate, negative sync pulses).

| Signal | FPGA pins |
|---|---|
| Red (4 bits) | G19, H19, J19, **N19** |
| Green (4 bits) | G17, J17, H17, **D17** |
| Blue (4 bits) | N18, L18, K18, **J18** |
| Horizontal sync | P19 |
| Vertical sync | R19 |

The VDG produces one bit per colour: it is carried by the most significant
bit of each component (in bold). The three other bits are held at 1, so a
component that is off is at 7/15 of full scale.

### Serial link (micro-USB)

The micro-USB port includes a USB-UART bridge, used to replace the tape
recorder. The UART sits at I/O ports **$E0-$E3** (command, status, receive,
transmit), and the tape routines of the BASIC ROM are redirected to it;
programs in `.vz` format are loaded with `CLOAD` or `CRUN` and saved with
`CSAVE`.

* Pin A18: transmit (FPGA to PC).
* Pin B18: receive (PC to FPGA).

## Tape loading software: K7TapeRecorder

**K7TapeRecorder** is a Windows application written by D. Laurens (in Delphi).
The executable is in [`tools/K7TapeRecorder/K7TapeRecorder.exe`](tools/K7TapeRecorder/).
The PC plays the part of the cassette, and the programs travel over the USB
serial link of the board. For the VZ200, it reads tapes in **`.vz`** format
(file type *VZ200/VZ300 Files* in the open dialog). The same tool serves the
author's other FPGA emulations; the machine is chosen with the file type of
the open dialog.

### How it works

![K7TapeRecorder window](docs/images/k7taperecorder.png)

*K7TapeRecorder ready to send a tape on COM9: one line per file of the tape,
with the information read in its header; each click on Next file sends the
next one.*

The window has three menus: **File**, **Port COM** and **About**.

1. **Port COM**: select the serial port of the board. The menu lists the
   ports present on the PC.
2. **File > Open**: choose a tape file (`.vz`). The tool analyses it and
   lists its content in the window.
3. On the VZ200, start the load command (`CLOAD` or `CRUN`).
4. Click **Next file** to send it. A progress bar follows the transfer.
5. **File > Save** does the opposite: it receives a program saved by the
   machine (`CSAVE`) and writes it to a file on the PC.
6. **File > Analyze** shows the content of a tape file without sending it.

The transfer is protected by a byte-level handshake: the machine requests
each byte by sending `$AA`, and the tool sends the next byte only when it
receives this request. No byte is lost, whatever the speed of the emulated
machine and of its loading routine.

Serial settings: **115,200 baud, 8 data bits, no parity, 2 stop bits**.

### Serial port setting on the PC: latency timer

The USB-UART bridge of the Basys 3 (FTDI) buffers the received data and only
forwards it to the PC after a delay, the **latency timer**, which is 16 ms by
default. Since K7TapeRecorder waits for the `$AA` request before each byte,
every byte pays this delay, and the transfer becomes very slow.

Set the latency timer to **1 ms**:

1. Open the **Device Manager**, then **Ports (COM & LPT)**.
2. Open the properties of the **USB Serial Port (COMx)** of the board.
3. In **Port Settings**, click **Advanced...**.
4. In **BM Options**, set **Latency Timer (msec)** to **1**, then confirm.

The setting is stored by Windows for this COM port and only has to be done
once.

## ROMs not included

The following files contain copyrighted ROM contents. They are **not
distributed** and are ignored by Git (`.gitignore`). To rebuild the project,
provide them yourself at these locations, with these entities:

| File | Entity | Ports | Content |
|---|---|---|---|
| `VZ200/sources/VZROM.VHD` | `VZROM` | `CLK`, `ADDR[13:0]`, `DO[7:0]` | VZ200 BASIC V2.0 ROM, $0000-$3FFF (16 KB), with the tape routines redirected to the UART |
| `VZ200/sources/VZDOS.VHD` | `VZDOS` | `CLK`, `ADDR[12:0]`, `DO[7:0]` | VZ DOS V1.2 ROM, $4000-$5FFF (8 KB), with a UART memory transfer routine at $5F7D |
| `VHDL core/MC6847/VDU_ROM.VHD` | `VDU_ROM` | `CLK`, `ADDR[8:0]`, `DATA[7:0]` | MC6847 character generator: 64 characters x 8 rows |

All three have synchronous reads (one clock cycle of latency).

The BASIC ROM used by the bitstream is the original V2.0 ROM, modified in four
places ($3511-$351B, $35ED-$35F0, $377C-$377F, $378F-$37A5) so that the tape
routines exchange whole bytes with the UART instead of bits with the cassette
interface. The DOS ROM is the original V1.2 ROM; its free area at
$5F7D-$5FEF, originally filled with $FF, holds a small routine that reads or
writes a block of memory over the UART (a debugging aid). Both are described
in the documentation.

## Building

1. Create an AMD Vivado project for the part **xc7a35tcpg236-1**.
2. Add all the VHDL files of `VZ200/sources` and `VHDL core`, plus the three
   ROM files listed above. The memories use the `BRAM_SINGLE_MACRO` and
   `BRAM_TDP_MACRO` primitives of the Xilinx `UNIMACRO` library.
3. Add the constraints file `VZ200/CmodA7_Master.xdc`. Besides the pins, it
   declares the generated clocks `vga_clk` (VDG pixel clock) and `cpu_clk`
   (Z80 clock), so that all the paths between clock domains are timed.
4. Set `Top_Level` as the top module, then generate the bitstream.

## Using the bitstream

Load `bitstream/VZ200.bit` with the Vivado Hardware Manager, with the VGA
monitor, the PS/2 keyboard and the buzzer connected as described above.
Programs in tape format (`.vz`) are loaded from the PC with **K7TapeRecorder**
(`CLOAD` or `CRUN` on the VZ200).

## Third-party code

The Z80 processor (`VHDL core/Z80/`) is the **T80** core by Daniel Wallner,
maintained by MikeJ (fpgaarcade.com). Its source files keep their original
headers. As required by its license for redistribution in synthesized form
(the bitstream of this repository), its notice is reproduced here:

```
Copyright (c) 2001-2002 Daniel Wallner (jesus@opencores.org)

All rights reserved

Redistribution and use in source and synthezised forms, with or without
modification, are permitted provided that the following conditions are met:

Redistributions of source code must retain the above copyright notice,
this list of conditions and the following disclaimer.

Redistributions in synthesized form must reproduce the above copyright
notice, this list of conditions and the following disclaimer in the
documentation and/or other materials provided with the distribution.

Neither the name of the author nor the names of other contributors may
be used to endorse or promote products derived from this software without
specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO,
THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR
PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE AUTHOR OR CONTRIBUTORS BE
LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
POSSIBILITY OF SUCH DAMAGE.
```

## License

Copyright D. Laurens, except the third-party code above, which keeps its own
license. See `LICENSE` (CERN-OHL-S v2).

The same MC6847 core drives the **Dragon 32** emulation:
[Dragon32-inside-FPGA](https://github.com/orpigame/Dragon32-inside-FPGA). The
other machines of the project are listed in
[FPGA-Emulator](https://github.com/orpigame/FPGA-Emulator).
