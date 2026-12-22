# FPGA LED Reaction Timing Game

CET 4805 final project · Fall 2026 · City Tech, CUNY · Ronny Yeap

A reaction game implemented in structural Verilog on the **Terasic DE0-CV (Cyclone V 5CEBA4F23C7)**. A moving LED sweeps from LEDR9 to LEDR0 and the player attempts to hit a predetermined target at the right time. A correct attempt increments the score and displays PASS; an incorrect attempt shows FAIL without changing the score.

## Controls

| Control | Function |
|---|---|
| KEY0 | Hit attempt |
| KEY1 | Start / initialize RAM |
| KEY2 | Pause / resume |
| KEY3 | Reset |
| SW[1:0] | Easy, medium, hard or expert |
| HEX5–HEX2 | Game status or target |
| HEX1–HEX0 | Two-digit score |
| CLOCK_50 | Onboard 50 MHz clock |

Nominal movement intervals: 500, 250, 125 and 62.5 ms respectively.

## Architecture

```mermaid
flowchart LR
  K[Keys / switches] --> C[FSM]
  CLK[50 MHz] --> T[Timer and counters]
  T --> C
  RAM[16 × 4-bit RAM] --> C
  C --> L[LED movement]
  RAM --> E[Equality comparator]
  L --> E
  E --> C
  C --> S[BCD score / seven-segment decoder]
```

The design uses RAM, binary and BCD counters, a timer, multiplexers, error detection, button debouncing, seven-segment decoding and a game FSM. The target sequence is predetermined in this version.

## Files and reproduction

- [RTL](rtl/) — 15 modules, with `FPGA_Final.v` as top-level entity.
- [Simulation testbench](simulation/FPGA_Final_tb.v) — separate from synthesis; exercises RAM writes, hit/miss, pause/resume, wrap and reset.
- [Reported pin mapping](docs/pin-mapping.md).

Create a new Quartus II project using the DE0-CV device, add only the RTL files, set the top-level entity, and verify every pin against the actual board reference. ModelSim can compile the RTL and testbench separately. This archive is not a complete Quartus project.

## Reported testing

The final report documents submodule simulations for 16-word RAM readback, binary-counter wrap/hold and equality detection. The hardware test record lists 12 passes: reset, start, RAM initialization, correct timing, incorrect timing, next round, pause, resume and all four difficulties. It does not establish full-system simulation, actual timing measurements, score saturation or post-Fitter M10K utilization.

**Source provenance:** The RTL and testbench are reconstructed from the numbered V2.0 listings in the final engineering report; listing numbers were removed without changing functional statements. The original local Quartus files were not supplied or byte-compared. The unrelated DE1-SoC memory-challenge V2/V3 files are not represented as this game. This recovered archive has not been recompiled or independently hardware-tested.

## Future work

Add a pseudorandom target generator, verify physical timing and synthesis mapping, and investigate external GPIO-connected hardware for a standalone product.
