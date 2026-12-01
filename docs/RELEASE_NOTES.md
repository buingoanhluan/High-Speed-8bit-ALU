# Packaging and source provenance

## Sources

- Primary: `Đồ án 1.rar`, `code/Module` and `code/Sim`, four timing reports, detailed Word academic report named `Đồ án 1 - Đại trà.docx`.
- The nested coursework RAR contains the same RTL and testbench bytes (CRC-32 comparison matched all 19 Verilog entries).
- Secondary: `Do_an_1.rar` contains a different Vivado project/RTL variant with 4-bit opcode and a different top-level interface. It was reviewed for context but is not merged into this repository. Its synthesis reports are not presented as results of the selected RTL.

## Changes

- Preserve all 12 main RTL modules, original 3-bit opcode and separate 16-bit product. Normalize text encoding; replace unreadable legacy comments only.
- Repair all eight full-adder instances in `baseline/RCA_8bit.v`: use existing `WTM_FA` and its actual lower-case ports (`a`, `b`, `cin`, `sum`, `carry`). The original unresolved `Full_Adder` name/port interface is removed. No arithmetic topology change.
- Preserve the original array partial-product chain. Do not substitute a different baseline architecture.
- Preserve four directed benches; omit one empty duplicate testbench, remove duplicate timescale in logic bench, change multiplier `$stop` to `$finish` for batch simulation.
- Add `tb_regression.sv`, Icarus test runner and GitHub Actions workflow. No simulator run was possible in the preparation environment.
- Add a Python checker for arithmetic source equations/connections; 393,216 comparisons passed. This does not verify HDL elaboration, timing, or ALU flag behavior.
- Reconstruct four timing wrappers and two XDC clock constraints based on archived design names and reported clock periods; add Vivado project/timing Tcl scripts. Exact original wrappers and full original constraints were unavailable. New flows are untested in Vivado.
- Extract selected original report figures, summarize the academic report, preserve archived timing reports (host and local output path redacted), export CSV and new plot. No invented measurements.
- Omit build/cache files, empty test script, personal paperwork, full reports with student identifiers, macro-enabled slides and third-party reference PDFs. No license added without permission.
