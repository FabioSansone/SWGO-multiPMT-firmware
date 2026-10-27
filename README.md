# SWGO multiPMT — MainBoard Firmware

FPGA firmware for the SWGO multiPMT Main Board.

## Hardware

- **System-on-Module:** Trenz TE0715-2I
- **FPGA:** Xilinx Zynq-7000
- **Device:** `xc7z015clg485-2`

## Toolchain

- Xilinx Vivado 2024.2
- CERN Hog (`Hog2026.2-3`)
- Git / Git Bash (Windows)
- Tcllib (required by Hog)

## Repository Structure

| Directory | Description |
|---|---|
| `src/` | VHDL/Verilog firmware sources |
| `constraints/` | FPGA timing and pin constraints |
| `ip/` | Vivado IP configurations |
| `bd/` | Vivado Block Design |
| `external/white_rabbit/` | White Rabbit cores and firmware |
| `Top/MainBoard/` | Hog project configuration and Tcl hooks |
| `Hog/` | CERN Hog Git submodule |
| `patches/hog/` | Windows compatibility patch for Hog |
| `Projects/` | Generated Vivado projects (not versioned) |

## Building the Firmware

The Vivado project is generated using CERN Hog.

From Git Bash, in the repository root:

```bash
export PATH="/c/Xilinx/Vivado/2024.2/bin:$PATH"
export TCLLIBPATH="$HOME/tcllib-packages"

git submodule update --init --recursive

# Apply the Windows-specific Hog patch if not already applied
git -C Hog apply --check ../patches/hog/windows-git-status-chunk.patch
git -C Hog apply ../patches/hog/windows-git-status-chunk.patch

./Hog/Do CREATE MainBoard
```

Open the generated project in Vivado:

```text
Projects/MainBoard/MainBoard.xpr
```

Run **Synthesis → Implementation → Generate Bitstream** using the Vivado GUI.

The bitstream is generated at:

```text
Projects/MainBoard/MainBoard.runs/impl_1/TOP.bit
```
