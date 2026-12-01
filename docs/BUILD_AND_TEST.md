# Build, simulation and timing

## Windows / Vivado

1. Extract the ZIP; keep the repository root separate from the original coursework.
2. Open Vivado, create an RTL project for an installed Artix-7 target (or the original XA7A35T device if installed).
3. Add every file in `rtl/` and `baseline/` as Design Sources. Set `ALU_8bit` as design top.
4. Add `tb/directed/*.v` and `tb/tb_regression.sv` as Simulation Sources. Use `tb_ALU_8bit` for the original directed waveform.
5. Select Run Simulation → Run Behavioral Simulation. Use Run All. Inspect `A`, `B`, `Op`, `result`, `Product`, `Zero`, `Carry`, `Negative`, `Overflow`.
6. For automatic verification, set `tb_regression` as simulation top, launch simulation and Run All. A successful complete run prints `PASS ALU=524288 ADDERS=262144 MULTIPLIERS=131072 TOTAL=917504`; a failure prints the first mismatch and exits with `$fatal`. This expected message is not a measured result.

For the scripted alternative, use the Vivado Tcl shell from the repository root:

```tcl
source scripts/create_project.tcl
```

Or run `vivado -mode batch -source scripts/create_project.tcl` from a shell where Vivado is on PATH. Pass `-tclargs <installed-part>` if the default part is unavailable. Open `build/vivado/alu8.xpr` afterwards. The reconstructed script is not an original archived project file.

## Icarus Verilog (Windows or Linux)

Install Python 3 and Icarus Verilog, add the simulator executables to PATH and run `python scripts/run_tests.py` from the repository root. It compiles/runs four stimulus-only benches and the exhaustive SystemVerilog regression, separately selecting each top. The original benches only exercise waveforms; the regression checks results. Output files go to `build/simulation/`. The same command is configured in GitHub Actions; check the Actions tab after pushing. This has not been executed during packaging.

## Timing comparison (Vivado)

The ALU is combinational. The four timing wrappers register the operands on `clk`, then capture the arithmetic result on the next edge. The adder wrappers include carry-in; the multiplier wrappers do not. The 10 ns and 6 ns constraints come from the archived reports. These files reconstruct a plausible register-to-register timing harness, not the missing original sources.

Run from the repository root:

```sh
vivado -mode batch -source scripts/run_timing.tcl
```

The script performs synthesis, optimization, placement and routing separately for each wrapper and exports filtered maximum timing paths, timing summaries and utilization into `build/timing/`. It uses register name filters matching the original report style. If tool optimization changes names, inspect the synthesized netlist and adjust the filters. There are no board pin constraints, external I/O delays, board programming or full timing sign-off; the goal is only an internal register-to-register arithmetic comparison. Actual timing will vary with tool version and routing. Do not overwrite `results/timing/archived/` with new results. The flow is provided for local verification and has not been run here.

## Publishing checklist

Review all tracked files and figures; verify permissions for any course/group material. Keep original personal reports and references outside this repository. In GitHub Desktop use File → Add local repository, select the extracted folder (or New repository with its parent as Local path), then confirm the full path. Do not create another README or gitignore. Inspect History → Initial commit, then Publish repository privately until publication is approved. GitHub Actions can run the testbench on push if enabled.
