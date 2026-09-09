# Force regeneration of the Block Design targets.
# Required to correctly resolve the RunControl_AXI RTL Module Reference
# when the project is recreated from scratch with Hog.

set bd_file [get_files -quiet */TOP_block.bd]

if {[llength $bd_file] == 0} {
    error "TOP_block.bd not found in project"
}

# Regenerate BD output products and resolve RTL module references.
generate_target all $bd_file -force

# Generate the HDL wrapper used by TOP.vhd and add it to sources_1.
make_wrapper -files $bd_file -top -force -add
