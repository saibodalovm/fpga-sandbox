# fpga-sandbox

A learning repository of **SystemVerilog** projects and experiments for the **Sipeed Tang Nano 9K** FPGA board, built using a fully open-source toolchain.

## Hardware & Toolchain

* **Board:** Sipeed Tang Nano 9K (Gowin `GW1NR-LV9QN88PC6/I5`, `GW1N-9C` family)
* **Clock:** Onboard 27 MHz oscillator
* **Peripherals:** 6 onboard LEDs (active-low), 2 user buttons (`btn1`, `btn2`)
* **HDL:** SystemVerilog
* **Toolchain:** `yosys` (synthesis) → `nextpnr-himbaechel` (place & route) → `gowin_pack` (bitstream generation) → `openFPGALoader` (flashing)

## Projects

| Directory | Project | Key Concepts & Features |
| :--- | :--- | :--- |
| `01_blinky_counter` | Blinky Counter | Basic clock division using a hardware counter. |
| `02_ring_counter` | Ring Counter | Running LED pattern implemented with a circular shift register. |
| `03_blinky_speed` | Speed & Direction Control | **Clock Enable** pattern, speed switching (`btn1`), direction reversal (`btn2`), and simultaneous-press reset. |
| `04_pwm_comet` | PWM Comet Trail | 8-bit **PWM** with logarithmic brightness steps (`255 → 64 → 16 → 4 → 1 → 0`) for a smooth fading tail effect. |
| `05_catch_the_comet_game` | Catch the Comet | Multi-module architecture: dedicated PWM display driver (`pwm_driver.sv`), hardware button debouncer with edge detection (`btn_debounce.sv`), and an **FSM** (`PLAY`, `WIN_FLASH`, `LOSE_FLASH`) in `top.sv` with progressive speed scaling. |

## Build & Flash

Navigate to the target project directory and run the toolchain pipeline.

**Single-file projects (`01`–`04`):**

```bash
yosys -p "read_verilog -sv top.sv; synth_gowin -top top -json top.json" && \
nextpnr-himbaechel --json top.json --write pnr.json --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C --vopt cst=pins.cst && \
gowin_pack -d GW1N-9C -o pack.fs pnr.json && \
openFPGALoader -b tangnano9k pack.fs

**Single-file projects (`05`):**
```bash
yosys -p "read_verilog -sv btn_debounce.sv pwm_driver.sv top.sv; synth_gowin -top top -json top.json" && \
nextpnr-himbaechel --json top.json --write pnr.json --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C --vopt cst=pins.cst && \
gowin_pack -d GW1N-9C -o pack.fs pnr.json && \
openFPGALoader -b tangnano9k pack.fs