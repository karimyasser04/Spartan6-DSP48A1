# Spartan-6 DSP48A1

A Verilog HDL implementation of the DSP48A1 slice used in Xilinx Spartan-6 FPGAs. The project implements the main DSP48A1 datapath functionality, including multiplexing and pipeline stages, and was verified through RTL simulation.

## Project Files

`top.v` : Top-level DSP48A1 implementation.

`mux4in1.v` : 4-to-1 multiplexer used in the datapath.

`pipeline_reg.v` : Pipeline register used for the datapath stages.

`active_high_dff.v` : Active-high D flip-flop used by the design.

`testbench.v` : Testbench used to verify the implementation.

`run.do` : QuestaSim simulation script.

`Karim_Yasser_Project1.pdf` : Simulation waveforms and verification results.

## Verification

The design was verified using a Verilog testbench and simulated using QuestaSim. The simulation results and waveforms are included in `Karim_Yasser_Project1.pdf`.

## DSP48A1 Reference

The implementation is based on the Spartan-6 DSP48A1 architecture.

For the official DSP48A1 architecture, functionality, and specifications, refer to the AMD/Xilinx DSP48A1 Slice User Guide:

https://docs.amd.com/v/u/en-US/ug389

## Tools

Verilog HDL
QuestaSim
Xilinx Spartan-6 DSP48A1

