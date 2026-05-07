# Pipelined Processor — Verilog Implementation

A 5-stage pipelined processor implemented in Verilog, featuring hazard detection, forwarding, and branch handling.

## Pipeline Stages

1. **IF** — Instruction Fetch
2. **ID** — Instruction Decode & Register Read
3. **EX** — Execution (ALU)
4. **MEM** — Memory Access
5. **WB** — Write Back

## Features

- Full 5-stage pipeline with pipeline registers (IF/ID, ID/EX, EX/MEM, MEM/WB)
- **Forwarding Unit** to resolve data hazards without stalling where possible
- **Hazard/Stall Unit** for load-use hazards
- **Kill Unit** for control hazard handling (branch flushing)
- **PC Control Unit** for jump and branch target calculation
- ALU with comparator for branch condition evaluation
- Separate Instruction and Data memories
- Signed immediate extender

## File Structure

```
src/
├── PipelinedProcessor.v   # Top-level module
├── Fetch.v                # IF stage
├── Decode.v               # ID stage
├── Execution.v            # EX stage
├── Memory.v               # MEM stage
├── ALU.v                  # Arithmetic Logic Unit
├── ControlUnit.v          # Main control signals
├── ForwardingUnit.v       # Data forwarding logic
├── StallUnit.v            # Stall detection
├── killUnit.v             # Branch flush logic
├── PC_ControlUnit.v       # Next PC selection
├── RegisterFile.v         # 16 general-purpose registers
├── IF_ID.v / ID_EX.v / EX_MEM.v / MEM_WB.v  # Pipeline registers
├── Hazard_ControlUnit.v
├── SplitInstruction.v
├── Extender.v
├── Comparator.v
├── InstFile.dat           # Instruction memory initialization
├── DataFile.dat           # Data memory initialization
└── SignalsFile.dat        # Control signal reference
```

## Simulation

Open the project in **Active-HDL** using `ArchProj.aws` / `ArchProj.wsw`, or import the `.v` files into any Verilog simulator (ModelSim, Vivado, etc.).

## Report

See `arch_proj.pdf` for full architecture design, instruction set, and test results.
