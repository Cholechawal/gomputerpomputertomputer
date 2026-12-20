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

## Home board: cheap FPGA (~₹1000)
Use: RTL bring-up, UART, peripherals, quick experiments when not in the lab.
Check before buying: LUT count, onboard RAM/PSRAM, open-source toolchain support.

## Rules this creates
- Keep RTL **vendor-neutral**: no vendor primitives in `rtl/`; put board-specific
  wrappers, PLLs and constraints in `fpga/<board>/`.
- Simulation (Verilator) is the main dev loop at home; lab time is for hardware bring-up.
