# 0001: FPGA boards

Status: **decided (two-board setup)**

## Main target: ZedBoard (campus lab, evenings)
- Part: **xc7z020clg484-1** (Zynq-7020, CLG484 package, speed grade -1 = slowest grade)
- ~53K LUTs, 140 BRAM36 (~4.9 Mb), 220 DSP48: plenty for a pipelined RV32IM + caches + accelerators
- Clock targets: 50 MHz first; aim for 100 MHz once pipelined (realistic on -1)
- 512 MB DDR3, attached to the Zynq's ARM side (PS)
- VGA (12-bit color, 4 bits per channel), HDMI via ADV7511 (harder to drive), SD slot, PMODs
- Vivado's free edition supports the 7z020

### How the RISC-V reaches DDR
The DDR controller is part of the ARM side (PS) and is already hard-wired.
My CPU (in the PL) reaches it through an **AXI HP port**, so I write an
AXI master in my cache/memory interface and no DDR controller.
The PS still has to bring DDR up at boot (FSBL).

Pragmatic option: the ARM loads `doom1.wad` and my kernel from SD into DDR,
then releases my RISC-V core from reset and does nothing after that. Later
I can replace this with my own SD driver on the RISC-V (Phase 4/6).

### Video
Start with VGA, since it's just counters and DACs. HDMI is a stretch goal.

## Home board: Sipeed Tang Nano 9K (chosen, not bought yet)
- Part: **GW1NR-LV9QN88PC6/I5** (Gowin): 8,640 LUT4, 6,480 FFs, ~486 Kbit block RAM
- 8 MB PSRAM, 27 MHz clock, HDMI, SD slot, USB-JTAG and USB-UART on board
- Use: testing modules separately (UART, timer, GPIO, SPI/SD, HDMI test patterns)
  and probably a simple RV32IM core running from block RAM
- **Not a Doom target:** a 320x200 8-bit framebuffer (512 Kbit) alone exceeds its block RAM

Alternative: Tang Nano 20K (20,736 LUT4, ~828 Kbit block RAM, 8 MB SDRAM). More
headroom, but it costs more, and the ZedBoard already covers the full system.

## Rules this creates
- Keep RTL **vendor-neutral**: no vendor primitives in `rtl/`; put board-specific
  wrappers, PLLs and constraints in `fpga/<board>/`.
- Simulation (Verilator) is the main dev loop at home; lab time is for hardware bring-up.
