# 16-bit Processor (VHDL)

> A 16-bit single-cycle processor designed in VHDL with register file, multi-unit ALU, memory, and control unit. It was verified with a simulation testbench in Xilinx Vivado.

![VHDL](https://img.shields.io/badge/VHDL-2C3E50?style=for-the-badge)
![Vivado](https://img.shields.io/badge/Xilinx%20Vivado-E80000?style=for-the-badge&logo=xilinx&logoColor=white)

![License](https://img.shields.io/badge/license-MIT-green)
![Grade](https://img.shields.io/badge/grade-18%2F20-brightgreen)

## Overview

A custom 16-bit processor built from scratch in VHDL as a Computer Architecture group project. The design implements a full datapath with an 8×16-bit register file, an ALU split into arithmetic, logic and shift units, a 16-bit addressable memory, sign extension, multiplexers, and a control unit that decodes instructions and drives the datapath. Correctness was validated with a stimulus testbench covering every instruction.

## Instruction Set

16-bit instructions, decoded by opcode (bits 15–12):

| Opcode | Instruction | Operation |
|--------|-------------|-----------|
| `0000` | ADD   | Rd ← Rs1 + (Rs2 or immediate) |
| `0001` | SUB   | Rd ← Rs1 − (Rs2 or immediate) |
| `0010` | AND   | Rd ← Rs1 & operand |
| `0011` | OR    | Rd ← Rs1 \| operand |
| `0100` | NOT   | Rd ← ¬Rs1 |
| `0110` | SHL   | Rd ← Rs1 shifted left |
| `1000` | SHR   | Rd ← Rs1 shifted right |
| `1010` | LOAD  | Rd ← Memory[address] |
| `1100` | STORE | Memory[address] ← Rs1 |

**Instruction format:** `[15:12]` opcode · `[11:9]` Rd/Rs1 · `[8]` immediate flag (I) · `[7:0]` immediate (sign-extended to 16 bits) · `[2:0]` Rs2.

The ALU exposes four status flags: **Zero, Negative, Overflow, Carry-out**.

| Module | Role |
|--------|------|
| `reg16bits` | Single 16-bit register |
| `banco_registos` | 8×16-bit register file (one-hot write, dual read) |
| `alu_unidade_aritmetica` | Addition / subtraction |
| `alu_unidade_logica` | AND / OR / NOT |
| `alu_unidade_deslocamentos` | Logical shifts |
| `alu_unidade_central` | ALU dispatch + status flags |
| `extensao_sinal` | 8→16-bit sign extension |
| `MUX` | 2:1 multiplexers (register/immediate, ALU/memory) |
| `unidade_memoria` | 16-bit addressable memory (read/write) |
| `unidade_controlo` | Instruction decode + datapath top level |

## Simulation

Open the sources in **Xilinx Vivado**, add the files under `src/` and the testbench `sim/tb_final.vhd`, then run behavioral simulation. The testbench drives ADD, SUB, shift, logic and memory (STORE/LOAD) instructions; expected results are logged as console notes (see `docs/resultado-testbench.txt`).

## Project Structure

```
.
├── src/        # VHDL design sources
├── sim/        # testbench (tb_final.vhd)
├── docs/       # report + testbench output
├── README.md
└── LICENSE
```

## Authors

- **Guilherme Rodrigues** ([@GR0driguez](https://github.com/GR0driguez))
- **Simão Dias** ([@simonsays16](https://github.com/simonsays16))
- **Thaís Patrício** ([@thais14](https://github.com/thais14))

## License

Distributed under the MIT License. See `LICENSE` for details.
