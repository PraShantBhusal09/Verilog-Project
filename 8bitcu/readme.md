# Assignment: 8-bit Control Unit

This project is a simple 8-bit processor Control Unit made in Verilog. It takes
a 16-bit instruction (`instruction`), a clock (`clk`), and an active-low reset
(`rst_n`), then decodes the instruction and produces control signals for the
register file, datapath multiplexers, and ALU.

## Inputs and Outputs

- `clk`: 1-bit clock signal
- `rst_n`: 1-bit active-low reset
- `instruction`: 16-bit instruction word
- `pc`: 8-bit program counter output
- `readreg1`: 3-bit register file read address 1
- `readreg2`: 3-bit register file read address 2
- `writereg`: 3-bit register file write address
- `writeenable`: 1-bit register write enable
- `immediate`: 8-bit immediate value
- `sel_operand1`: 1-bit MUX select (0 = register, 1 = immediate)
- `sel_2s_complement`: 1-bit flag for 2's complement (used in SUB/CMP)
- `alu_op`: 3-bit ALU operation code

There is no separate flag output — comparison results are reflected through the
`alu_op = CMP` control path without writing back to the register file.

## Instruction Format

```
[15:12] [11:9]  [8:6]   [5:3]   [2:0]
OPCODE  SOURCE1 SOURCE2  DEST   UNUSED
```

For LOAD (opcode `1000`):

```
[15:12]    [11:4]       [5:3]  [2:0]
OPCODE   IMMEDIATE[7:0]  DEST  UNUSED
```

## Operations

| `opcode` | Operation           | `alu_op` |
|----------|---------------------|----------|
| `0000`   | ADD (A + B)         | `000`    |
| `0001`   | SUB (A - B)         | `001`    |
| `0010`   | AND (A AND B)       | `010`    |
| `0011`   | OR  (A OR B)        | `011`    |
| `0100`   | XOR (A XOR B)       | `100`    |
| `0101`   | INC (A + 1)         | `101`    |
| `0110`   | DEC (A - 1)         | `110`    |
| `0111`   | CMP (A - B)         | `111`    |
| `1000`   | LOAD (immediate)    | `000`    |

If `rst_n = 0`, all outputs are cleared and `pc` is reset to `0`.

## How It Is Implemented

The Control Unit is written using two `always` blocks. The first block is
sequential (`always @(posedge clk or negedge rst_n)`) and handles the program
counter, incrementing it on every rising clock edge. The second block is
combinational (`always @(*)`) and uses a `case(opcode)` statement to decode
the instruction and set the control signals. Each opcode selects one operation,
mapping the instruction fields to the correct register addresses, write enable,
immediate value, mux selects, and ALU op code. Default values are assigned at
the start of the case block to avoid latch inference.

## Simulation

Use these commands in terminal:

```
iverilog -o cu_sim 8bitcu.v cu_tb.v
vvp cu_sim
gtkwave cu.vcd
```

## Waveform / Test Results

The testbench releases reset after 12 ps, then applies one instruction every
10 ps, stepping through every opcode:

| Time (ps) | `instruction`              | `opcode` | `rd1` | `rd2` | `wr` | `we` | `alu_op` | `imm` | `sel_op1` | `sel_2s` | Meaning              |
|-----------|----------------------------|----------|-------|-------|------|------|----------|-------|-----------|----------|----------------------|
| 12–22     | `0000_001_010_011_000`     | `0000`   | 1     | 2     | 3    | 1    | `000`    | 0     | 0         | 0        | ADD R3 = R1 + R2     |
| 22–32     | `0001_001_010_100_000`     | `0001`   | 1     | 2     | 4    | 1    | `001`    | 0     | 0         | 1        | SUB R4 = R1 - R2     |
| 32–42     | `0010_001_010_101_000`     | `0010`   | 1     | 2     | 5    | 1    | `010`    | 0     | 0         | 0        | AND R5 = R1 & R2     |
| 42–52     | `0011_001_010_110_000`     | `0011`   | 1     | 2     | 6    | 1    | `011`    | 0     | 0         | 0        | OR  R6 = R1 \| R2    |
| 52–62     | `0100_001_010_111_000`     | `0100`   | 1     | 2     | 7    | 1    | `100`    | 0     | 0         | 0        | XOR R7 = R1 ^ R2     |
| 62–72     | `0101_001_000_000_000`     | `0101`   | 1     | 0     | 1    | 1    | `101`    | 0     | 0         | 0        | INC R1               |
| 72–82     | `0110_010_000_000_000`     | `0110`   | 2     | 0     | 2    | 1    | `110`    | 0     | 0         | 0        | DEC R2               |
| 82–92     | `0111_001_010_000_000`     | `0111`   | 1     | 2     | 0    | 0    | `111`    | 0     | 0         | 1        | CMP R1, R2 (no write)|
| 92–102    | `1000_00001111_011_0`      | `1000`   | 0     | 0     | 3    | 1    | `000`    | 15    | 1         | 0        | LOAD R3 = 15         |

This matches what shows up in the waveform viewer and confirms the Control Unit
decodes every opcode correctly, generates the right control signals for the
register file and ALU, and handles the immediate LOAD path along with reset
behavior.

## Simulation Waveform
![Waveform](waveform.png)