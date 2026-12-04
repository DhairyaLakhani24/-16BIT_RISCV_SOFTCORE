# 16-bit Single-Cycle Processor – Instruction Encoding

## 1. Overview

This document defines the binary instruction formats, opcode assignments, register encoding, and immediate values for the custom 16-bit processor.

Every instruction has a fixed width of 16 bits.

## 2. Register Encoding

The processor contains 8 general-purpose registers, each 16 bits wide.

| Register | Binary Encoding |
|---|---|
| R0 | 000 |
| R1 | 001 |
| R2 | 010 |
| R3 | 011 |
| R4 | 100 |
| R5 | 101 |
| R6 | 110 |
| R7 | 111 |

R0 is a constant-zero register. Its value is always zero, and writes to R0 are ignored.

## 3. Instruction Formats

The processor uses four instruction formats.

### 3.1 R-Type Format

Used for register-to-register arithmetic and logical operations.

Instructions:
ADD, SUB, MUL, AND, OR, XOR, NOT, SLL.

| Bit Positions | Field | Width |
|---|---|---|
| 15–12 | Opcode | 4 bits |
| 11–9 | Rd | 3 bits |
| 8–6 | Rs1 | 3 bits |
| 5–3 | Rs2 | 3 bits |
| 2–0 | Function | 3 bits |

### 3.2 I-Type Format

Used for immediate arithmetic and memory operations.

Instructions:
ADDI, LOAD, STORE.

| Bit Positions | Field | Width |
|---|---|---|
| 15–12 | Opcode | 4 bits |
| 11–9 | Rd / Data Register | 3 bits |
| 8–6 | Rs1 / Base Register | 3 bits |
| 5–0 | Immediate | 6 bits |

For STORE:
- Bits 11–9 identify the source data register.
- Bits 8–6 identify the base address register.
- Bits 5–0 contain the signed offset.

### 3.3 B-Type Format

Used for conditional branch instructions.

Instructions:
BEQ, BNE, BLT, BGT.

| Bit Positions | Field | Width |
|---|---|---|
| 15–12 | Opcode | 4 bits |
| 11–9 | Rs1 | 3 bits |
| 8–6 | Rs2 | 3 bits |
| 5–0 | Branch Offset | 6 bits |

### 3.4 J-Type Format

Used for unconditional jump and jump-and-link instructions.

Instructions:
JUMP, JAL.

JAL format:

| Bit Positions | Field | Width |
|---|---|---|
| 15–12 | Opcode | 4 bits |
| 11–9 | Rd | 3 bits |
| 8–0 | Jump Offset | 9 bits |

JUMP format:

| Bit Positions | Field | Width |
|---|---|---|
| 15–12 | Opcode | 4 bits |
| 11–3 | Jump Offset | 9 bits |
| 2–0 | Reserved | 3 bits |

Reserved bits must be zero.

### 3.5 HALT Format

HALT uses a dedicated encoding:

1111 0000 0000 0000

All bits except the opcode must be zero.

## 4. Opcode Assignment

| Instruction | Opcode | Function |
|---|---|---|
| ADD | 0000 | 000 |
| SUB | 0000 | 001 |
| MUL | 0000 | 010 |
| AND | 0000 | 011 |
| OR | 0000 | 100 |
| XOR | 0000 | 101 |
| NOT | 0000 | 110 |
| SLL | 0000 | 111 |
| ADDI | 0001 | N/A |
| LOAD | 0010 | N/A |
| STORE | 0011 | N/A |
| BEQ | 0100 | N/A |
| BNE | 0101 | N/A |
| BLT | 0110 | N/A |
| BGT | 0111 | N/A |
| JUMP | 1000 | N/A |
| JAL | 1001 | N/A |
| SRL  | 1010 | Separate opcode; no function field |
| HALT | 1111 | N/A |

**Special Encoding for SRL**

The R-Type instruction format uses a 3-bit function field, which supports a maximum of eight unique operations. Since our ISA requires nine ALU operations, SRL is assigned a separate primary opcode, `1010`, instead of using the R-Type function field.

SRL uses a separate register-register instruction format with primary opcode `1010`. It does not use the R-Type function field.

| Bit Positions | Field | Width |
|---|---|---|
| 15–12 | Opcode (`1010`) | 4 bits |
| 11–9 | Rd | 3 bits |
| 8–6 | Rs1 | 3 bits |
| 5–3 | Rs2 | 3 bits |
| 2–0 | Reserved (must be `000`) | 3 bits |

The Control Unit recognizes opcode `1010` and generates ALU control code `1000`, which selects the Shift Right Logical operation in the ALU.

The instruction decoder validates the reserved bits. An SRL instruction is valid only when bits `[2:0]` are `000`.


Total supported instructions: 19.

Note: All R-Type instructions share opcode 0000 and are distinguished using the function field.

## 5. Immediate Values

Immediate values are signed numbers.

| Format | Immediate Width | Minimum | Maximum |
|---|---|---|---|
| I-Type | 6 bits | -32 | +31 |
| B-Type | 6 bits | -32 | +31 |
| J-Type | 9 bits | -256 | +255 |

Immediate values are sign-extended to 16 bits before arithmetic operations.

## 6. Instruction Operation Definitions

| Instruction | Operation |
|---|---|
| ADD | Rd = Rs1 + Rs2 |
| SUB | Rd = Rs1 - Rs2 |
| MUL | Rd = lower 16 bits of (Rs1 × Rs2) |
| AND | Rd = Rs1 AND Rs2 |
| OR | Rd = Rs1 OR Rs2 |
| XOR | Rd = Rs1 XOR Rs2 |
| NOT | Rd = NOT Rs1 |
| SLL | Rd = Rs1 shifted left by Rs2[3:0] |
| SRL | Rd = Rs1 logically shifted right by Rs2[3:0] |
| ADDI | Rd = Rs1 + Immediate |
| LOAD | Rd = DataMemory[Rs1 + Immediate] |
| STORE | DataMemory[Rs1 + Immediate] = DataRegister |
| BEQ | Branch if Rs1 == Rs2 |
| BNE | Branch if Rs1 != Rs2 |
| BLT | Branch if signed Rs1 < signed Rs2 |
| BGT | Branch if signed Rs1 > signed Rs2 |
| JUMP | Unconditional PC-relative jump |
| JAL | Save PC + 1 in Rd and jump |
| HALT | Stop processor execution |

## 7. Program Counter Convention

- Program Counter width: 8 bits.
- Instruction memory contains 256 words.
- PC increments by 1 for normal sequential execution.
- Branch target = PC + 1 + sign-extended branch offset.
- Jump target = PC + 1 + sign-extended jump offset.
- JAL stores PC + 1 in its destination register.

All PC calculations use 8-bit arithmetic.

## 8. Memory Addressing

- Instruction memory: 256 × 16 bits.
- Data memory: 256 × 16 bits.
- Both memories are word-addressed.
- Effective data address = Base Register + Sign-Extended Immediate.
- The lower 8 bits of the effective address select the data memory word.

## 9. Encoding Examples

### Example 1: ADD R1, R2, R3

Operation:

R1 = R2 + R3

Encoding:

0000 | 001 | 010 | 011 | 000

Final 16-bit instruction:

0000001010011000

### Example 2: ADDI R1, R2, 5

Operation:

R1 = R2 + 5

Encoding:

0001 | 001 | 010 | 000101

Final 16-bit instruction:

0001001010000101

### Example 3: HALT

Final encoding:

1111000000000000

## 10. Implementation Notes

- All instructions have a fixed 16-bit width.
- Register addresses use 3 bits.
- The instruction decoder identifies the opcode and function fields.
- Invalid opcodes and invalid instruction combinations must not modify architectural state.
- R0 must always return zero.
- Signed comparisons must use signed 16-bit values.
- Reserved fields must follow the rules specified for each instruction.