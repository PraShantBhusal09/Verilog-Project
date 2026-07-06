# Assignment: 8-bit ALU

This project is a simple 8-bit ALU made in Verilog. It takes two 8-bit inputs
(`a` and `b`), a 3-bit select line (`op`), and an enable signal (`en`), then
gives the output in `out`.

## Inputs and Outputs

- `a`: 8-bit input
- `b`: 8-bit input
- `op`: 3-bit control signal (operation select)
- `en`: 1-bit enable signal
- `out`: 8-bit output (result)

There is no separate carry/borrow flag in this design — arithmetic results
simply wrap around modulo 256 (normal 8-bit overflow/underflow behavior).

## Operations

| `op`  | Operation          |
|-------|--------------------|
| `000` | A + B              |
| `001` | A - B              |
| `010` | A AND B            |
| `011` | A OR B             |
| `100` | A XOR B            |
| `101` | NOT A              |
| `110` | A + 1 (Increment)  |
| `111` | A - 1 (Decrement)  |

If `en = 0`, `out` is forced to `0` no matter what `op` is.

## How It Is Implemented

The ALU is written using `always @(*)` and a `case(op)` block. Each value of
`op` selects one operation. Everything is wrapped in an `if (en)` check —
when `en` is high the case statement runs, and when `en` is low `out` is
just set to `8'b0000_0000`.

## Simulation

Use these commands in terminal:

```
iverilog -o alu_sim alu.v alu_tb.v
vvp alu_sim
gtkwave alu.vcd
```

## Waveform / Test Results

The testbench holds `a = 25 (0x19)` and `b = 10 (0x0A)`, and steps through
every operation for 10 ns each, then tests the enable signal, and finally
checks an overflow and an underflow case:

| Time (ns) | `en` | `op`  | `a`  | `b`  | `out`  | Meaning                        |
|-----------|------|-------|------|------|--------|---------------------------------|
| 0–10      | 1    | `000` | 0x19 | 0x0A | `0x23` | 25 + 10 = 35                   |
| 10–20     | 1    | `001` | 0x19 | 0x0A | `0x0F` | 25 - 10 = 15                    |
| 20–30     | 1    | `010` | 0x19 | 0x0A | `0x08` | 0x19 AND 0x0A                   |
| 30–40     | 1    | `011` | 0x19 | 0x0A | `0x1B` | 0x19 OR 0x0A                    |
| 40–50     | 1    | `100` | 0x19 | 0x0A | `0x13` | 0x19 XOR 0x0A                   |
| 50–60     | 1    | `101` | 0x19 | 0x0A | `0xE6` | NOT 0x19                        |
| 60–70     | 1    | `110` | 0x19 | 0x0A | `0x1A` | 0x19 + 1                        |
| 70–80     | 1    | `111` | 0x19 | 0x0A | `0x18` | 0x19 - 1                        |
| 80–90     | 0    | `111` | 0x19 | 0x0A | `0x00` | Disabled → output forced to 0   |
| 90–100    | 1    | `000` | 0xFF | 0x01 | `0x00` | Overflow: 255 + 1 wraps to 0    |
| 100–110   | 1    | `001` | 0x00 | 0x01 | `0xFF` | Underflow: 0 - 1 wraps to 255   |

This matches what shows up in the waveform viewer and confirms the ALU works
correctly for every operation, the enable signal, and both overflow and
underflow cases.

## Simulation Waveform
![Waveform](waveform.png)


