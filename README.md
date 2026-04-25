# Multicycle RISC-V Processor Controller

This repository contains the SystemVerilog implementation of a multicycle RISC-V processor controller, designed as part of ELE432. The controller uses a Finite State Machine (FSM) to divide instruction execution into multiple clock cycles (Fetch, Decode, Execute, Memory, Writeback), optimizing the critical path compared to a single-cycle design.

## Features
The controller successfully decodes and coordinates the datapath for the following RISC-V instructions:
* **Memory:** `lw`, `sw`
* **Arithmetic/Logical:** `add`, `sub`, `and`, `or`, `slt`, `addi`
* **Control Flow:** `beq`, `jal`

*Note: The ALU Decoder in this specific implementation has been adapted to output classic MIPS-style ALU control signals (`010` for Add, `110` for Sub) to maintain compatibility with the provided automated testbench.*

## File Structure
* **`controller.sv`**: The top-level hierarchical module that instantiates the FSM and decoders, and computes the final `PCWrite` logic.
* **`mainfsm.sv`**: The main Finite State Machine managing the multi-cycle state transitions.
* **`aludec.sv`**: Combinational logic that determines the specific ALU operation.
* **`instrdec.sv`**: Combinational logic that decodes the immediate source (`ImmSrc`) based on the opcode.
* **`testbench.sv`**: Automated simulation testbench.
* **`controller.tv`**: Test vectors used by the testbench to verify cycle-by-cycle output accuracy.

## How to Simulate (Questa / ModelSim)
This project is verified using an automated testbench in Questa. To run the simulation:

1. Open Questa and navigate to the project directory:
   `File > Change Directory...`
2. Compile all SystemVerilog files:
   ```bash
   vlog *.sv