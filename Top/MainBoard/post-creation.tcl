# Force regeneration of the Block Design targets.
# Required to correctly resolve the RunControl_AXI RTL Module Reference
# when the project is recreated from scratch with Hog.

set bd_file [get_files -quiet */TOP_block.bd]

if {[llength $bd_file] == 0} {
    error "TOP_block.bd not found in project"
}

# Open and validate the BD before generating its output products.
# SmartConnect instances build their internal sub-design (bd_xxxx) only
# during validation: without it sfp/smartconnect_1 is generated empty and
# becomes a black box in synthesis (DRC INBB-3 in opt_design).
open_bd_design $bd_file
validate_bd_design -force

# Regenerate BD output products and resolve RTL module references.
reset_target all $bd_file
generate_target all $bd_file -force

# Generate TOP_block_wrapper.vhd and import it directly into sources_1.
make_wrapper -files $bd_file -top -force -import -fileset sources_1

update_compile_order -fileset sources_1
