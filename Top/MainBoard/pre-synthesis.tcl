# White Rabbit firmware BRAM initialization

# Hog executes this script from the repository root.
set repo_root [file normalize [pwd]]

set bram_src [file join \
    $repo_root external white_rabbit firmware wrc_last.bram]

if {![file isfile $bram_src]} {
    error "White Rabbit firmware not found: $bram_src"
}

# Directory used by the standalone Vivado synthesis process.
set synth_dir [file join \
    $repo_root Projects MainBoard MainBoard.runs synth_1]

if {![file isdirectory $synth_dir]} {
    error "Synthesis directory not found: $synth_dir"
}

set bram_dst [file join $synth_dir wrc_last.bram]

file copy -force $bram_src $bram_dst

puts "WR BRAM source: $bram_src"
puts "WR BRAM destination: $bram_dst"
