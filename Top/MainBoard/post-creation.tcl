# Force regeneration of the Block Design targets.
# Required to correctly resolve the RunControl_AXI RTL Module Reference
# when the project is recreated from scratch with Hog.

set bd_file [get_files -quiet */TOP_block.bd]

if {[llength $bd_file] == 0} {
    error "TOP_block.bd not found in project"
}

generate_target all $bd_file -force
