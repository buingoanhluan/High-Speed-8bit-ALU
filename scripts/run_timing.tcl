# Usage: vivado -mode batch -source scripts/run_timing.tcl -tclargs <part>
# Reconstructed comparison: internal register-to-register paths, NOT board sign-off.
set root [file normalize [file join [file dirname [info script]] ..]]
set part xa7a35tcpg236-1I
if {[info exists argc] && $argc > 0 && [llength $argv] > 0} {set part [lindex $argv 0]}
if {[llength [get_parts -quiet $part]] == 0} {error "Part $part not installed; pass an available Vivado part explicitly."}
set out [file join $root build timing]
file mkdir $out
foreach {top kind} {RCA_Timing_Wrapper adder CLA_Timing_Wrapper adder Array_Timing_Wrapper multiplier Wallace_True_Timing_Wrapper multiplier} {
    create_project -in_memory -part $part
    read_verilog [glob -directory [file join $root rtl] *.v]
    read_verilog [glob -directory [file join $root baseline] *.v]
    read_verilog [file join $root timing wrappers ${top}.v]
    read_xdc [file join $root timing constraints ${kind}.xdc]
    synth_design -top $top -part $part
    opt_design
    place_design
    route_design
    set from_cells [get_cells -hierarchical -filter {IS_SEQUENTIAL == 1 && (NAME =~ *A_reg* || NAME =~ *B_reg* || NAME =~ *Cin_reg*)}]
    set to_cells [get_cells -hierarchical -filter {IS_SEQUENTIAL == 1 && (NAME =~ *Sum_reg* || NAME =~ *Cout_reg* || NAME =~ *Product_reg*)}]
    if {[llength $from_cells] == 0 || [llength $to_cells] == 0} {error "Register filter empty for $top; inspect synthesized names."}
    report_timing -from $from_cells -to $to_cells -delay_type max -max_paths 10 -path_type full -input_pins -file [file join $out ${top}_timing.rpt]
    report_utilization -file [file join $out ${top}_utilization.rpt]
    report_timing_summary -file [file join $out ${top}_summary.rpt]
    close_project
}
puts "New timing reports: $out (archived results are unchanged)."
