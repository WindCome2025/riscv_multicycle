# Multi-cycle RISC-V Processor

*A simplified educational multi-cycle RISC-V CPU implementation*

---

## Table of Contents

- [Multi-cycle RISC-V Processor](#multi-cycle-risc-v-processor)
  - [Table of Contents](#table-of-contents)
  - [Introduction](#introduction)
  - [Features](#features)
  - [Supported Instructions](#supported-instructions)
    - [Load / Store](#load--store)
    - [Arithmetic](#arithmetic)
    - [Control Flow](#control-flow)
    - [Planned / Pending](#planned--pending)
  - [Architecture Overview](#architecture-overview)
    - [Control States](#control-states)
    - [Main Components](#main-components)
    - [Full Multi-cycle Data path](#full-multi-cycle-data-path)
  - [Project Structure](#project-structure)
  - [Instruction Formats](#instruction-formats)
    - [R-type](#r-type)
    - [I-type](#i-type)
    - [S-type](#s-type)
    - [B-type](#b-type)
    - [UJ-type](#uj-type)
  - [Build \& Simulate](#build--simulate)
    - [Compile (VCS)](#compile-vcs)
    - [Debug (VERDI)](#debug-verdi)
  - [Performance Characteristics](#performance-characteristics)
  - [Notes \& Limitations](#notes--limitations)
  - [License](#license)

---

## Introduction

This project implements a **multi-cycle RISC-V CPU** supporting a small RV32I subset. Each instruction is executed over **multiple clock cycles**, enabling resource sharing and simplified control.

Designed for **learning CPU architecture, multi-cycle FSM control, and Verilog design principles**.

---

## Features

* **RV32I subset**: lw, sw, add, and, or, beq, jal
* **Multi-cycle execution** (3–5 cycles per instruction)
* **FSM control** with clear state transitions
* **Single unified memory** for instruction + data
* **Compact Verilog implementation** suitable for teaching

---

## Supported Instructions

### Load / Store

```
lw – load word from memory
sw – store word to memory
```

### Arithmetic

```
add – integer addition
and – bitwise AND
or  – bitwise OR
```

### Control Flow

```
beq – branch if equal
jal – jump and link
```

### Planned / Pending

* `lb` (load byte)

  * Requires support for byte addressing inside unified memory

---

## Architecture Overview

### Control States
![alt text](image-1.png)
The processor uses the following main states:

---
First Stage:
- `Fetch`:
    - Instructions fetch from unified-memory
    - Write the instruction into the instruction register,`IR`.
    - Write current PC into the `OldPC` register
    - Make PC+4

---
Second Stage
- `Decode`:
    - Read the register file and decode instructions.
    - Calculate PC target(because the PCTarget won't be changed when this instruction doesn't finish so that we could calculate it in the FSM stage even it's so early.)

---
Third Stage
- `MenAdr`: Calculate memory address by ALU  so that wo can read memory

- `ExecuteR`: Execute operation by ALU(rs1 and rs2)

- `ExecuteI`: Execute operation by ALU(rs1 and immediate)

- `BEQ` : ALU execute rs1-rs2 ,if ALU status flags have zero then ResultSrc selects ALU output

- `JAL` : Put ALUOut to PC, after that, put PC+4 to ALUOut

---
Fourth Stage
- `MemRead`: Read data from memory

- `MemWrite`:Write data read from register

- `ALUWB` : Write data calculated by ALU to register

---
Fifth Stage
- `MemWB`: Write data stored in memory to register


---

### Main Components

* Register File – 32 × 32-bit registers
* ALU – arithmetic and logic operations
* Control Unit – multi-cycle FSM controller
* Unified Memory – stores both instructions and data

> Note: Because instructions are 32 bits, supporting `lb` requires memory width modifications.

---

### Full Multi-cycle Data path

![alt text](image.png)

> Data path shown in JAL execution state
---

## Project Structure

``` bash
riscv_multicycle/              # Project root directory
│── .vscode/                   # Some Config File of VSCode
│
│──build
│
├── docs/                      # documents
│   └── coding_style.md
├── include/                   # include file header
│
├── rtl/                       # Verilog Design Code
│   ├── alu/                   # ALU MOdule
│   │   ├── adder32_ripple.v
│   │   ├── alu.v
│   │   ├── fulladder1.v
│   │   └── readme.md
│   │
│   ├── basic/                 # Basic Logic Module
│   │   ├── and32.v
│   │   ├── or32.v
│   │   ├── mux2.v
│   │   ├── mux3.v
│   │   └── imm_extend.v
│   │
│   ├── control/               # Control Unit Module
│   │   ├── control.v
│   │   ├── alu_decoder.v
│   │   └── main_decoder.v
│   │
│   ├── cpu/                   # CPU Core Module
│   │   └── cpu.v
│   │
│   ├── memory/                # Memory Module
│   │   ├── unified_mem.v
│   │   └── program.hex
│   │
│   └── register_file/         # Register File Module
│       └── regfile.v
│
├── scripts/                   # some tcl scripts for VCS VERDI
│   └── dump_fsdb_vcs.tcl
│
├── sim/                       # Verilog Testbench File
│   ├── alu/                   # ALU Testbench Module
│   │   ├── tb_adder32_ripple.v
│   │   ├── tb_alu.v
│   │   ├── tb_fulladder1.v
│   │   └── readme.md
│   │
│   ├── basic/                 # Basic Logic Testbench Module
│   │   ├── tb_and32.v
│   │   ├── tb_or32.v
│   │   ├── tb_mux2.v
│   │   ├── tb_mux3.v
│   │   └── tb_imm_extend.v
│   │
│   ├── control/               # Control Unit Testbench Module
│   │   ├── tb_alu_decoder.v
│   │   └── tb_main_decoder.v
│   │
│   ├── cpu/                   # CPU Core Testbench Module
│   │   ├── tb_cpu.v
│   │   └── tb_pc_update.v
│   │
│   │
│   ├── memory/                # Memory Testbench Module
│   │   ├── tb_data_mem.v
│   │   └── tb_instr_mem.v
│   │
│   ├── register_file/         # Register File Testbench
│   │    └── tb_regfile.v
│   │
│   ├── filelist               # filelist for verilog HDL files which will be used in compiling and simulation
│   └── makefile               # makefile File for compiling and simulation
│
│
└── README.md ( Current File)
```

---

## Instruction Formats

### R-type

```
funct7 | rs2 | rs1 | funct3 | rd | opcode
```

### I-type

```
imm[31:20] | rs1 | funct3 | rd | opcode
```

### S-type

```
imm[11:5] | rs2 | rs1 | funct3 | imm[4:0] | opcode
```

### B-type

```
imm[12|10:5] | rs2 | rs1 | funct3 | imm[4:1|11] | opcode
```

### UJ-type

```
imm[31:12] | rd | opcode
```

---

## Build & Simulate

### Compile (VCS)

```bash
make all
```

### Debug (VERDI)

```bash
make dbg
```

---

## Performance Characteristics

* Multi-cycle design: **3–5 cycles per instruction**
* ALU reused across stages → efficient hardware usage
* FSM-based control simplifies timing and logic

---

## Notes & Limitations

* No pipeline → hazard-free execution
* `lb` not yet supported (requires byte-level memory reads)
* Unified memory → cannot execute load/store and fetch in same cycle

---

## License

MIT License

---

This project is for educational use and understanding multi-cycle RISC-V processors.
