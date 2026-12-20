# Gomputer Pomputer Tomputer: Roadmap

Goal: a RISC-V computer built from scratch on an FPGA: my own CPU, memory system,
peripherals, accelerators and kernel, ending with **Doom running as a user process**.

Rule: every phase ends with a **demo** that still works if later phases slip.

---

## Phase 0: Decisions and setup (Dec–Jan break)
- [x] Pick the FPGA board: ZedBoard (main) + cheap home board (docs/decisions/0001-board.md)
- [ ] ISA: **RV32IM** (add Zicsr for the kernel phase)
- [x] HDL: SystemVerilog, small synthesizable subset (docs/decisions/0002-hdl.md)
- [x] Vivado + Vitis installed (Windows)
- [x] WSL (Ubuntu) available
- [x] In WSL: Verilator 5.020, `gcc-riscv64-unknown-elf` 13.2, make, python3; GTKWave on Windows (`gtkwave.exe`)
- [ ] Install ZedBoard board files in Vivado
- [x] git init, set up a Makefile skeleton (`make sim`, `make test`, `make bit`)

**Demo:** blinking LED on the board, "hello" from a Verilator testbench.

## Phase 1: RV32I core in simulation (Jan–Feb)
- [ ] Multi-cycle RV32I core: ALU, register file, decoder, branch unit, load/store
- [ ] Simple unified memory (block RAM) loaded from a `.hex` file
- [ ] Verilator harness: load ELF/hex, run, dump registers, detect `ecall`/magic address to stop
- [ ] Pass the official **riscv-tests** (rv32ui)
- [ ] Add **M extension** (mul/div) and pass rv32um

**Demo:** a C program compiled with GCC prints over a simulated UART.

## Phase 2: On hardware + basic peripherals (Feb–Mar)
- [ ] Synthesize the core on the board, meet timing at a modest clock (25–50 MHz)
- [ ] Memory-mapped I/O bus with address decoder
- [ ] UART (TX first, then RX), timer (`mtime`/`mtimecmp`), GPIO/LEDs
- [ ] Bootloader in BRAM: receives a program over UART and jumps to it

**Demo:** upload a program over UART and it runs on the real FPGA.

## Phase 3: Pipeline and memory hierarchy (comp arch semester)
- [ ] 5-stage pipeline: forwarding, hazard detection, branch handling
- [ ] Instruction and data caches (start direct-mapped)
- [ ] External RAM via vendor IP or LiteDRAM (**don't write a DDR controller**)
- [ ] Measure CPI and cache hit rate with performance counters

**Demo:** benchmark (CoreMark/Dhrystone) running from external RAM, with numbers.

## Phase 4: Video, storage, input
- [ ] VGA/HDMI controller: 320×200 (or 320×240), 8-bit palette, framebuffer in BRAM
- [ ] SD card over SPI (or put the WAD in flash)
- [ ] Keyboard: PS/2 or keys over UART

**Demo:** a test pattern, then an image loaded from the SD card on screen.

## Phase 5: Bare-metal Doom
- [ ] Minimal libc (newlib, plus a few syscall stubs)
- [ ] Port **doomgeneric**: `DG_Init`, `DG_DrawFrame`, `DG_SleepMs`, `DG_GetTicksMs`, `DG_GetKey`
- [ ] Load the shareware `doom1.wad`

**Demo:** Doom running on my CPU. (Big milestone.)

## Phase 6: Kernel (OS semester)
- [ ] Zicsr, traps, exception handling, machine/user privilege modes
- [ ] Timer interrupts, preemptive scheduler
- [ ] Syscalls: `read`, `write`, `open`, `exit`, `sbrk`, ...
- [ ] Simple file system (read-only FAT or a custom one) over the SD driver
- [ ] Shell; launch programs as user processes
- [ ] Stretch: S-mode and Sv32 virtual memory (xv6-riscv as reference)

**Demo:** boot into a shell, type `doom`, and Doom runs as a user process.

## Phase 7: Accelerators
- [ ] Profile Doom with performance counters: find the hot functions
- [ ] Likely targets: `R_DrawColumn`/`R_DrawSpan` (column/span drawer), `FixedMul`/`FixedDiv`
- [ ] Memory-mapped accelerator or a custom instruction (RISC-V custom-0 opcode)
- [ ] Before/after FPS comparison

**Demo:** FPS graph with and without the accelerator.

---

## Out of scope (on purpose)
- Writing my own compiler (use GCC)
- Writing a DDR controller (use IP)
