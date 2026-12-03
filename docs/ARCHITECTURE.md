# 16-bit Single-Cycle RISC-V-Inspired Processor – Architecture

## 1. Introduction

This project implements a custom 16-bit RISC-V-inspired single-cycle processor using Verilog HDL.

The processor executes one complete instruction in one clock cycle.

The architecture is designed to support arithmetic, logical, memory access, branch, jump, and halt instructions.

## 2. Processor Specifications

| Parameter | Specification |
|---|---|
| Architecture | Custom RISC-V-inspired |
| Processor Type | Single-cycle |
| Data Width | 16 bits |
| Instruction Width | 16 bits |
| Register Count | 8 |
| Register Width | 16 bits |
| Program Counter Width | 8 bits |
| Instruction Memory | 256 × 16 bits |
| Data Memory | 256 × 16 bits |
| ALU Width | 16 bits |
| HDL | Verilog |
| Simulation Tool | ModelSim |

## 3. Overall Architecture

The processor consists of the following hardware modules:

1. Program Counter
2. Instruction Memory
3. Instruction Decoder
4. Register File
5. Immediate Generator
6. Control Unit
7. Arithmetic Logic Unit
8. Data Memory
9. Branch Unit
10. Processor Top Module

## 4. Module Descriptions

### 4.1 Program Counter

The Program Counter stores the address of the current instruction.

Functions:
- Maintain the current instruction address.
- Increment PC during normal execution.
- Accept branch and jump target addresses.
- Support processor reset.

PC width is 8 bits.

### 4.2 Instruction Memory

Instruction Memory stores the program instructions.

Specifications:
- 256 memory locations.
- Each location stores 16 bits.
- Addressed using the Program Counter.
- Supplies the instruction to the decoder.

### 4.3 Instruction Decoder

The Instruction Decoder extracts the instruction fields.

Functions:
- Identify opcode.
- Extract destination register.
- Extract source registers.
- Extract function field.
- Identify immediate values.

### 4.4 Register File

The Register File contains eight 16-bit registers.

Functions:
- Read two source registers.
- Write one destination register.
- Maintain R0 as a constant-zero register.
- Ignore writes to R0.

### 4.5 Immediate Generator

The Immediate Generator extracts and sign-extends immediate values.

Functions:
- Generate 16-bit signed I-Type immediate.
- Generate 16-bit signed B-Type offset.
- Generate 16-bit signed J-Type offset.

### 4.6 Control Unit

The Control Unit generates control signals based on the instruction opcode and function.

Main control signals:
- RegWrite
- ALUSrc
- MemRead
- MemWrite
- MemToReg
- Branch
- Jump
- Halt
- ALUControl

### 4.7 Arithmetic Logic Unit

The ALU performs arithmetic and logical operations.

Supported operations:
- ADD
- SUB
- MUL
- AND
- OR
- XOR
- NOT
- Shift Left Logical
- Shift Right Logical

ALU data width is 16 bits.

### 4.8 Data Memory

Data Memory stores and retrieves program data.

Specifications:
- 256 locations.
- Each location stores 16 bits.
- Supports read and write operations.
- Uses the lower 8 bits of the effective address.

### 4.9 Branch Unit

The Branch Unit evaluates conditional branch instructions.

Supported conditions:
- BEQ
- BNE
- BLT
- BGT

It determines whether the Program Counter should follow the sequential path or branch target.

### 4.10 Processor Top Module

The Processor Top Module connects all hardware modules.

It manages:
- Instruction fetching.
- Instruction decoding.
- Register reading.
- ALU execution.
- Memory access.
- Register write-back.
- Branch and jump selection.
- HALT operation.

## 5. Memory Architecture

The processor uses Harvard architecture.

Instruction Memory and Data Memory are physically separate logical blocks.

| Memory | Size | Purpose |
|---|---|---|
| Instruction Memory | 256 × 16 bits | Stores program instructions |
| Data Memory | 256 × 16 bits | Stores program data |

Both memories use word addressing.

## 6. Single-Cycle Execution Process

Every instruction completes in one clock cycle.

The execution process follows these steps:

### Step 1: Instruction Fetch
The Program Counter selects an instruction from Instruction Memory.

### Step 2: Instruction Decode
The Instruction Decoder identifies the instruction and extracts its fields.

### Step 3: Register Read
The Register File provides the required source operands.

### Step 4: Execute
The ALU performs the required arithmetic, logical, or address calculation operation.

### Step 5: Memory Access
LOAD reads data from Data Memory.

STORE writes data into Data Memory.

### Step 6: Write Back
The result is written into the destination register when required.

### Step 7: PC Update
The Program Counter selects the next sequential, branch, or jump address.

These operations are completed within one clock cycle.

## 7. Reset Behaviour

- Reset initializes the Program Counter to zero.
- Register R0 always remains zero.
- Other registers are initialized to zero.
- HALT status is cleared during reset.

## 8. HALT Behaviour

When a HALT instruction is decoded:
- The processor enters the halted state.
- Further instruction execution stops.
- The Program Counter remains unchanged.
- Reset restarts processor execution.

## 9. Design Constraints

- Every instruction is 16 bits wide.
- All general-purpose registers are 16 bits wide.
- R0 is hardwired to zero.
- The processor uses a single-cycle datapath.
- No pipeline stages are implemented.
- All instructions must be supported by the instruction decoder and control unit.

## 10. Verification Strategy

Each hardware module will first be tested independently.

After individual verification, all modules will be connected in the Processor Top Module.

The complete processor will be tested using ModelSim.

Verification will include:
- Arithmetic operations.
- Logical operations.
- Register read/write operations.
- Memory load/store operations.
- Conditional branches.
- Jump instructions.
- HALT operation.
- Reset behaviour.

## 11. Project Objective

The objective is to design, implement, simulate, and verify a functional custom 16-bit single-cycle processor using Verilog HDL.