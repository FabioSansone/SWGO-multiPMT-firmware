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

# Apply the Windows-specific Hog patches if not already applied
for p in windows-git-status-chunk windows-git-stdin; do
  git -C Hog apply --check ../patches/hog/$p.patch && git -C Hog apply ../patches/hog/$p.patch
done
git config submodule.Hog.ignore dirty   # the patched submodule must not make the repo dirty

./Hog/Do CREATE MainBoard
```

## Windows patches for Hog (`patches/hog/`)

- `windows-git-status-chunk.patch`: runs Hog's `git status` dirty check in chunks of 10 files
  (one call with hundreds of paths fails with *Argument list too long*).
- `windows-git-stdin.patch`: gives every git call of Hog its own empty stdin (`<< ""` in `GitRet`).
  Without it git inherits the stdin of the Git Bash terminal through `tclsh` and Vivado; when another
  process has a read pending on it, `git.exe` blocks at start-up forever with 0% CPU, and Hog stops
  (e.g. after *Hog submodule ... not clean* during CREATE, or in pre-synthesis).

They are applied to the Hog checkout, not committed in the submodule: re-apply them after
`git submodule update`.

Open the generated project in Vivado:

```text
Projects/MainBoard/MainBoard.xpr
```

Run **Synthesis → Implementation → Generate Bitstream** using the Vivado GUI.

The bitstream is generated at:

```text
Projects/MainBoard/MainBoard.runs/impl_1/TOP.bit
```
