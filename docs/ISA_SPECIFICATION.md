# 16-bit Single-Cycle Processor – ISA Specification

## 1. Overview
A custom 16-bit RISC-V-inspired single-cycle processor.

## 2. Architecture Specifications
- Data width: 16 bits
- Instruction width: 16 bits
- General-purpose registers: 8
- Register width: 16 bits
- Register R0: Constant zero
- Instruction memory: 256 × 16 bits
- Data memory: 256 × 16 bits
- Memory architecture: Harvard

## 3. Supported Instructions

### Arithmetic
ADD, SUB, ADDI, MUL

### Logical
AND, OR, XOR, NOT, SLL, SRL

### Data Transfer
LOAD, STORE

### Branch
BEQ, BNE, BLT, BGT

### Jump and Control
JUMP, JAL, HALT

Total instructions: 20.

## 4. Register Organization

| Register | Description |
|---|---|
| R0 | Constant zero |
| R1–R7 | General-purpose registers |

## 5. Execution Model
The processor uses a single-cycle architecture. Each instruction completes execution within one clock cycle.