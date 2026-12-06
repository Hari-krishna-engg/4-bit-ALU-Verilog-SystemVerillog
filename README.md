# Synchronous FIFO Design Using Verilog and SystemVerilog

## Overview

This project implements a Synchronous FIFO (First-In First-Out) memory using Verilog HDL and SystemVerilog.

The design supports sequential data storage and retrieval using a single clock, with read/write control logic and FULL/EMPTY status flags.

## Specifications

| Parameter | Value |
|---|---|
| FIFO Type | Synchronous |
| Data Width | 8 bits |
| FIFO Depth | 8 |
| Address Width | 3 bits |
| Reset | Active-Low Synchronous |

## Features

- FIFO memory implementation
- Read and write pointer management
- FULL and EMPTY flag generation
- FIFO occupancy counter
- Pointer wrap-around
- Overflow and underflow protection
- Simultaneous read/write operation
- Testbench-based verification

## Project Structure

```text
Synchronous-FIFO/
│
├── Verilog/
│   ├── rtl/
│   └── testbench/
│
├── SystemVerilog/
│   ├── rtl/
│   └── testbench/
│
├── Waveforms/
├── Documentation/
├── Results/
│
└── README.md
```

## Tools Used

- Verilog HDL
- SystemVerilog
- Icarus Verilog
- GTKWave
- Visual Studio Code
- Git and GitHub

## Simulation

Compile SystemVerilog files:

```bash
iverilog -g2012 -s tb_sync_fifo_sv -o fifo_sim.vvp rtl/sync_fifo.sv testbench/tb_sync_fifo.sv
```

Run simulation:

```bash
vvp fifo_sim.vvp
```

View waveform:

```bash
gtkwave fifo_sv.vcd
```

## Verification

The testbench covers:

- Reset operation
- FIFO read and write
- Data ordering
- FULL and EMPTY conditions
- Overflow and underflow protection
- Pointer wrap-around
- Simultaneous read/write

## Author

VLSI Design and Verification Project
