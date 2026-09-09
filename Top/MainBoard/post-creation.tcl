# Force regeneration of the Block Design targets.
# Required to correctly resolve the RunControl_AXI RTL Module Reference
# when the project is recreated from scratch with Hog.

set bd_file [get_files -quiet */TOP_block.bd]

if {[llength $bd_file] == 0} {
    error "TOP_block.bd not found in project"
}

# Regenerate BD output products and resolve RTL module references.
generate_target all $bd_file -force

# Generate TOP_block_wrapper.vhd and import it directly into sources_1.
make_wrapper -files $bd_file -top -force -import -fileset sources_1

update_compile_order -fileset sources_1
