# Force regeneration of the Block Design targets.
# Required to correctly resolve the RunControl_AXI RTL Module Reference
# when the project is recreated from scratch with Hog.

set bd_file [get_files -quiet */TOP_block.bd]

if {[llength $bd_file] == 0} {
    error "TOP_block.bd not found in project"
}

# Regenerate BD output products and resolve RTL module references.
generate_target all $bd_file -force

# Generate the HDL wrapper used by TOP.vhd.
make_wrapper -files $bd_file -top -force

# Add the generated wrapper to the project sources.
set wrapper_file [file normalize "[file dirname [get_property FILE_NAME $bd_file]]/hdl/TOP_block_wrapper.vhd"]

if {![file exists $wrapper_file]} {
    error "TOP_block_wrapper.vhd was not generated"
}

add_files -norecurse $wrapper_file
update_compile_order -fileset sources_1
