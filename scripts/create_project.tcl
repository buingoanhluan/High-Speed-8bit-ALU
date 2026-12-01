# Usage: vivado -mode batch -source scripts/create_project.tcl -tclargs <part>
# Or source this file in the Vivado Tcl console; defaults to the archived device.
set root [file normalize [file join [file dirname [info script]] ..]]
set part xa7a35tcpg236-1I
if {[info exists argc] && $argc > 0 && [llength $argv] > 0} {set part [lindex $argv 0]}
if {[llength [get_parts -quiet $part]] == 0} {error "Part $part not installed; pass an available Vivado part explicitly."}
create_project -force alu8 [file join $root build vivado] -part $part
add_files -norecurse [glob -directory [file join $root rtl] *.v]
add_files -norecurse [glob -directory [file join $root baseline] *.v]
set_property top ALU_8bit [get_filesets sources_1]
add_files -fileset sim_1 -norecurse [glob -directory [file join $root tb directed] *.v]
add_files -fileset sim_1 -norecurse [file join $root tb tb_regression.sv]
set_property top tb_ALU_8bit [get_filesets sim_1]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1
puts "Project created. Select tb_regression as simulation top and run all for exhaustive checks."
