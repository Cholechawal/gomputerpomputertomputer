# Memory map (draft, update as it changes)

| Range                     | Size   | Device            |
|---------------------------|--------|-------------------|
| 0x0000_0000 – 0x0000_FFFF | 64 KB  | Boot ROM / BRAM   |
| 0x1000_0000 – 0x1000_00FF | 256 B  | UART              |
| 0x1000_1000 – 0x1000_10FF | 256 B  | Timer (mtime/mtimecmp) |
| 0x1000_2000 – 0x1000_20FF | 256 B  | GPIO / LEDs       |
| 0x1000_3000 – 0x1000_30FF | 256 B  | SPI (SD card)     |
| 0x1000_4000 – 0x1000_40FF | 256 B  | Keyboard          |
| 0x2000_0000 – 0x2001_3FFF | 80 KB  | Framebuffer + palette |
| 0x8000_0000 – 0x9FFF_FFFF | 512 MB | DDR3 via Zynq AXI HP port (ZedBoard) |
