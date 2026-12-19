# RTL-to-GDS-Multi-Clock-System
RTL-to-GDSII implementation of a low-power configurable multi-clock digital system (UART, Async FIFO, ALU, Register File, Clock Gating) using Verilog, Design Compiler, SpyGlass, and Formality.
# Low-Power Configurable Multi-Clock Digital System (RTL-to-GDS)

## Overview

This project implements a complete RTL-to-GDSII flow for a low-power configurable multi-clock digital system in Verilog HDL consisting of:

- UART Receiver (RX) & UART Transmitter (TX)
- Asynchronous FIFO & Synchronous FIFO
- ALU & Register File
- Integer Clock Divider & Clock Gating
- Synchronizers & Main Controller
- Self-checking Testbench

The design receives commands through the UART receiver to perform system functions such as register file read/write or ALU processing, and sends the results back through the UART transmitter using an asynchronous FIFO to handle different clock rates and prevent data loss.

---

## Features

- Efficient RTL coding from scratch in Verilog HDL
- Multi-clock domain handling with Async FIFO and Synchronizers
- Low-power design techniques using Clock Gating
- Configurable Integer Clock Divider
- Self-checking Verilog testbench
- TCL scripting for synthesis constraints
- Static Timing Analysis (STA) and Setup/Hold violation fixing
- Lint, CDC, and RDC checks
- Design For Testing (DFT) insertion
- Formal verification (Post-Synthesis, Post-DFT, Post-PnR)
- Full ASIC Physical Implementation (Floorplanning, CTS, Placement, Routing, Timing Closure, Chip Finishing, Sign-Off)
- Post-layout Gate-Level Simulation (GLS) with actual delays

## Project Phases

✔ RTL Design & Integration

✔ Functional Verification (Self-checking Testbench)

✔ Synthesis & Constraints (TCL Scripts & Design Compiler)

✔ Lint / CDC / RDC Analysis & Fixing (SpyGlass)

✔ Static Timing Analysis (Setup & Hold Closure)

✔ Formal Equivalence Verification (Formality)

✔ Physical Implementation (ASIC Flow to GDS File using Cadence Encounter)

✔ Post-Layout Verification (Gate-Level Simulation)

---

## Tools

- Verilog HDL
- TCL Scripting
- QuestaSim / ModelSim
- SpyGlass
- Design Compiler
- Formality
- Cadence Encounter
