# 5-Stage Pipelined RISC-V Processor

### From Sequential Datapath to Pipelined Architecture with Forwarding and Hazard Handling

---

## Overview

This project presents the design, implementation, and verification of a **32-bit RISC-V processor in Verilog**, progressing from a **single-cycle (sequential) datapath** to a **fully pipelined 5-stage architecture**.

The final design incorporates:

* Data forwarding (bypassing)
* Hazard detection with stall control
* Control hazard handling using branch prediction and flushing

The processor supports arithmetic, logical, memory, and branch instructions, and is validated using a comprehensive test program.

---

## Architecture

### Pipeline Stages

The processor follows the classic 5-stage RISC pipeline:

1. **Instruction Fetch (IF)** – Fetch instruction using Program Counter
2. **Instruction Decode (ID)** – Decode instruction and read registers
3. **Execute (EX)** – Perform ALU operations and compute addresses
4. **Memory Access (MEM)** – Read/write data memory
5. **Write Back (WB)** – Write results to register file

### Pipeline Registers

To enable instruction overlap, the design includes:

* IF/ID
* ID/EX
* EX/MEM
* MEM/WB

---

## Instruction Set

### R-Type

ADD, SUB, AND, OR, XOR

### I-Type

ADDI, LD

### S-Type

SD

### B-Type

BEQ

---

## Sequential Baseline

The initial design is a **single-cycle processor**, where each instruction completes all five stages within one clock cycle.

* Execution time: proportional to number of instructions × 5 stages
* Serves as a **reference model** for validating the pipelined implementation

---

## Data Hazard Handling

### Forwarding (Bypassing)

To avoid unnecessary stalls, results are forwarded from intermediate pipeline stages:

* EX/MEM → EX stage
* MEM/WB → EX stage

This resolves most **read-after-write (RAW)** hazards.

---

### Double Data Hazards

When multiple instructions update the same register, the processor ensures correctness by prioritizing:

* **EX/MEM forwarding over MEM/WB**, ensuring the most recent value is used

---

### Load-Use Hazard

Forwarding cannot resolve the following case:

```assembly
LD  x1, 0(x2)
ADD x3, x1, x4
```

Since the loaded value is available only after the MEM stage, a **1-cycle stall** is introduced.

#### Stall Mechanism

* Program Counter is frozen
* IF/ID register is held
* A bubble (NOP) is inserted into ID/EX

---

## Control Hazard Handling

### Branch Strategy: Predict Not Taken

* Instructions are fetched sequentially
* If a branch is taken, incorrectly fetched instructions are discarded

### Flush Mechanism

* IF/ID register is cleared
* ID/EX register is cleared
* PC is updated to branch target

---

## Optimization: Early Branch Resolution

Branch evaluation is moved from the EX stage to the **ID stage** to reduce penalty.

### Impact

| Design              | Branch Penalty |
| ------------------- | -------------- |
| EX-stage resolution | 2 cycles       |
| ID-stage resolution | 1 cycle        |

### Trade-offs

* Increased critical path in ID stage
* Additional forwarding complexity
* Higher hardware resource usage

---

## Verification

The design is verified using a **15-instruction test program** covering:

* Arithmetic dependencies
* Memory operations
* Load-use hazards
* Branch behavior

### Observations

* Forwarding correctly resolves RAW hazards
* Load-use hazards introduce exactly one stall
* Branch mispredictions trigger correct pipeline flush

---

## Sample Final Register State

```
x1  = 15
x2  = -5
x3  = 10
x4  = 10
x5  = 10
x6  = -5
x10 = 15
x13 = 30
```

---

## Simulation and Tools

Simulation was performed using:

* **Icarus Verilog (iverilog)**
* **GTKWave** for waveform analysis

### Execution Steps

```bash
iverilog -o cpu.out *.v
vvp cpu.out
gtkwave dump.vcd
```

---

## Key Takeaways

* Forwarding significantly reduces pipeline stalls
* Load-use hazards require unavoidable stalling
* Early branch resolution improves performance at the cost of complexity
* Pipeline design involves critical trade-offs between performance and hardware cost

---

## Conclusion

This project demonstrates the transformation of a sequential processor into a pipelined architecture capable of achieving higher throughput through instruction-level parallelism. The implementation effectively balances performance optimization with correct hazard handling.

---

## Future Work

* Dynamic branch prediction
* Cache integration
* Superscalar execution
* Out-of-order execution
