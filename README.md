# High-Speed 8-bit ALU

RTL design and timing analysis of an 8-bit arithmetic logic unit with a carry look-ahead adder (CLA) and an unsigned Wallace-tree multiplier.

![HDL](https://img.shields.io/badge/HDL-Verilog-blue) ![Verification](https://img.shields.io/badge/Testbench-SystemVerilog-blue) ![EDA](https://img.shields.io/badge/EDA-Vivado-red)

## Overview

This academic project explores arithmetic architecture optimization at the register-transfer level. The ALU implements addition, subtraction, four logic operations and unsigned multiplication. A separate 16-bit multiplication output preserves the complete product. Conventional ripple-carry and partial-product array designs are included for comparison.

| Specification | Value |
|---|---|
| Datapath | 8-bit combinational ALU |
| Inputs | Two 8-bit operands and 3-bit opcode |
| Outputs | 8-bit result, 16-bit product, four status flags |
| Adder | Two 4-bit CLA blocks with group generate/propagate |
| Multiplier | Four stages of HA/FA compression and final addition |
| Baselines | Ripple-carry adder and sequential partial-product addition |
| Archived timing tool | Xilinx Vivado 2015.2 |
| Archived timing device | XA7A35T-CPG236, speed grade -1I |

## System architecture

![ALU block diagram](docs/architecture/alu_architecture.png)

*Original ALU block diagram from the academic report (Figure 11).*

The arithmetic path preprocesses operand B for two's-complement subtraction and uses the CLA for both addition and subtraction. The logic path decodes the ALU opcode into the internal logic operation. The multiplier input gate disables its inputs outside multiplication. A multiplexer selects the 8-bit result; the flag logic handles carry, zero, negative and signed overflow.

| Opcode | Operation | Output |
|---|---|---|
| `000` | ADD | `result = A + B` (low 8 bits) |
| `001` | SUB | `result = A - B` (low 8 bits) |
| `010` | AND | `result = A & B` |
| `011` | OR | `result = A \| B` |
| `100` | XOR | `result = A ^ B` |
| `101` | NOT | `result = ~A` |
| `110` | MUL (unsigned) | `Product = A × B`, `result = 0` |
| `111` | Reserved | Both outputs zero |

`Product` is zero for all non-multiplication opcodes. Carry is the adder carry-out for ADD and SUB (for SUB, 1 means no borrow). Overflow indicates signed two's-complement overflow only for ADD and SUB. Negative follows the 8-bit result sign bit except for unsigned multiplication, when it is zero. Zero uses the 16-bit product for MUL and the 8-bit result otherwise; reserved opcode therefore sets Zero to 1.

### RTL implementation

| Module | Purpose |
|---|---|
| `ALU_8bit` | Top-level integration |
| `ADD_SUB_8bit` | Operand inversion and carry-in selection |
| `CLA_4bit`, `CLA_8bit_Optimized` | Carry look-ahead adder |
| `Logic_Op`, `LogicUnit_8bit` | Opcode mapping and logic operations |
| `Mult_Enable_8bit` | Multiplier input gating |
| `WallaceTreeMultiplier_8bit` | Unsigned partial-product reduction |
| `WTM_FA`, `WTM_HA` | Compressor building blocks |
| `MUX_8bit` | Arithmetic/logic result selection |
| `FlashLogic` | Status flags (original module name retained) |

![CLA RTL](docs/architecture/cla_rtl.png)

![Wallace RTL](docs/architecture/wallace_rtl.png)

![Top-level RTL](docs/architecture/alu_rtl_schematic.png)

## Functional verification

### Archived simulations

The original academic report documents directed waveform-based checks for logic, signed/unsigned addition and subtraction, carry/overflow, unsigned multiplication and the reserved opcode. Four original stimulus testbenches are preserved under `tb/directed/`.

**Logic operations**

![Logic simulation](results/simulation/logic_operations.png)

**Signed addition and overflow**

![Signed addition](results/simulation/signed_addition.png)

**Unsigned multiplication**

![Multiplication](results/simulation/multiplication.png)

See [all archived waveforms](results/simulation/) and the [report summary](docs/REPORT_SUMMARY.md).

### New source-equation verification

The Python/NumPy checker evaluates the CLA equations, RCA wiring, Wallace compressor connectivity and partial-product chain against integer arithmetic. These are software checks of arithmetic equations and source connections, not HDL simulation.

| Architecture | Checked vectors | Result |
|---|---:|---|
| CLA | 131,072 | PASS |
| RCA | 131,072 | PASS |
| Wallace Tree | 65,536 | PASS |
| Array partial-product chain | 65,536 | PASS |
| **Total** | **393,216** | **PASS** |

[Verification log](results/verification/arithmetic_source_check.txt) · [Checker source](scripts/check_arithmetic_structure.py)

### New exhaustive RTL testbench

`tb/tb_regression.sv` checks all 256 × 256 operand combinations for all eight opcodes, including the complete output/flag tuple. It separately checks both adders with both carry-in values and both multipliers. The testbench stops on the first mismatch.

| Coverage | Planned comparisons |
|---|---:|
| ALU (result, product, flags) | 524,288 |
| CLA and RCA | 262,144 |
| Wallace and Array | 131,072 |
| **Total** | **917,504** |

**Status:** Added and reviewed, not executed in an HDL simulator during repository preparation. The GitHub Actions workflow can run it with Icarus Verilog after the repository is pushed. No new RTL PASS result is claimed here.

## Timing comparison

The original Vivado timing reports are retained in [results/timing/archived](results/timing/archived/), with only local host/path identifiers removed. The table uses the first reported maximum setup path from each registered arithmetic wrapper. These are historical post-implementation results, not fresh measurements or full-ALU timing.

| Architecture | Data path (ns) | Logic (ns) | Route (ns) | Logic levels | Clock constraint (ns) | Slack (ns) |
|---|---:|---:|---:|---:|---:|---:|
| RCA | 4.240 | 0.952 | 3.288 | 4 | 10 | 5.728 |
| CLA | 3.763 | 0.952 | 2.811 | 4 | 10 | 6.205 |
| Array | 5.483 | 2.653 | 2.830 | 7 | 6 | 0.516 |
| Wallace Tree | 5.350 | 1.909 | 3.441 | 6 | 6 | 0.696 |

![Archived path delay comparison](results/timing/timing_comparison.png)

- CLA reduces the reported data-path delay by **11.25%** relative to RCA.
- Wallace Tree reduces the reported data-path delay by **2.43%** and logic delay by **28.04%** relative to the array baseline.
- The Wallace implementation reduces logic levels from 7 to 6, but its larger routing delay limits total improvement.

The array baseline is the original chained partial-product addition RTL, not a newly designed structural array. Timing results depend on synthesis mapping, placement, routing, part and constraints; the exact original timing wrappers were absent. Four reconstructed wrappers and clock constraints are provided to run a new comparison. They are not claimed to reproduce the original reports exactly.

[Timing data (CSV)](results/timing/timing_summary.csv) · [Timing procedure](docs/BUILD_AND_TEST.md)

## Repository structure

```text
High-Speed-8bit-ALU/
├── rtl/                 # 12 main Verilog RTL files
├── baseline/            # RCA and array-reference multiplier
├── tb/
│   ├── directed/        # Original waveform stimuli
│   └── tb_regression.sv # New exhaustive self-checking testbench
├── timing/
│   ├── wrappers/        # Reconstructed registered harnesses
│   └── constraints/     # 10 ns and 6 ns clocks
├── scripts/             # Simulation, source checks and Vivado Tcl
├── docs/                # Architecture and technical documentation
├── results/             # Original waveforms/reports and new Python checks
├── .github/workflows/   # Automated RTL simulation
├── .gitignore
└── README.md
```

## Run the project

**Vivado:** create a new RTL project, add `rtl/*.v` and `baseline/*.v` as design sources, add `tb/directed/*.v` and `tb/tb_regression.sv` as simulation sources, then set `ALU_8bit` as design top. Use `tb_ALU_8bit` for the original waveform or `tb_regression` for the exhaustive test. Alternatively, run the included Tcl script from the repository root:

```sh
vivado -mode batch -source scripts/create_project.tcl
```

**Icarus Verilog:** install Python 3 and Icarus Verilog, with `iverilog` and `vvp` available on PATH:

```sh
python scripts/run_tests.py
```

**Python equation checks:**

```sh
python -m pip install numpy
python scripts/check_arithmetic_structure.py
```

**New timing analysis:**

```sh
vivado -mode batch -source scripts/run_timing.tcl
```

Both Tcl scripts default to `xa7a35tcpg236-1I`; pass an installed device with `-tclargs <part>` if necessary. Generated projects/reports are written to the ignored `build/` directory. See [detailed instructions](docs/BUILD_AND_TEST.md).

## Scope and limitations

- The ALU is a combinational RTL design, not a pipelined processor.
- No physical FPGA demonstration or full-ALU power/area/timing sign-off is claimed.
- Archived results are separated from the newly added verification scripts and reconstructed timing harnesses.
- Full personal/academic paperwork and third-party reference PDFs are not included. Selected original technical figures and a summary are provided instead.
- The packaged RTL simulator flow and Vivado Tcl flows have not been executed locally because these tools were unavailable in the preparation environment.

## Author

**Bui Ngo Anh Luan** — Electronics and Telecommunications Engineering, Academic Project 1 (2026).

Project scope: digital architecture, Verilog RTL design, functional simulation and timing comparison, as documented in the supplied academic report.

## References

- C. S. Wallace, “A Suggestion for a Fast Multiplier,” *IEEE Transactions on Electronic Computers*, 1964.
- Original academic report, *High-Speed 8-bit ALU*, Chapters 3–5 (2026).

See [release notes](docs/RELEASE_NOTES.md) for source provenance and modifications. No license is granted by the repository packaging; confirm publication rights before making the repository public.
