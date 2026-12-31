#!/bin/bash
# =============================================================
# FILE: build.sh
#
# DESCRIPTION:
# Build the Atari 2600 cartridge of this week.
#
# BRIEF:
# cc65 compiles all C files and links them into the cartridge
# build/0x002b_vault-chase.bin of 4096 bytes, then check_frame.py
# proves that every frame has exactly 262 lines. Give the word
# run to start it in the Stella emulator after a good build.
#
#   ./build.sh
#   ./build.sh run
#
# AUTHOR: Kevin Thomas
# CREATION DATE: December 30, 2026
# UPDATE DATE: December 30, 2026
# =============================================================

# Stop at the first failed command
set -euo pipefail

# Folder of this week, name of the cartridge and command for Python
HERE="$(cd "$(dirname "$0")" && pwd)"
NAME="0x002b_vault-chase"
PYTHON="${PYTHON:-python3}"

##
# Take a tool of setup.ps1 if it is there, else the one of the system.
#
# Arguments:
#   $1 - path    : path of the tool below the folder tools
#   $2 - command : name of the tool in the system
#
# Outputs:
#   Writes the command to use to stdout.
##
find_tool() {
    if [ -x "$HERE/../../tools/$1" ]; then echo "$HERE/../../tools/$1"; else echo "$2"; fi
}

##
# Compile one file into the build folder.
#
# Arguments:
#   $1 - file : name of the C or assembly file
#
# Returns:
#   0 on success, or the error code of cc65.
##
build_file() {
    local options=()
    if [[ "$1" == *.c ]]; then options=(-Oirs -Cl -I . -Wc "-W,error"); fi
    "$CL65" -t atari2600 -c -o "build/$1.o" ${options[@]+"${options[@]}"} "$1"
}

# Sort all names in the same way on every computer, so all addresses are the same, too
export LC_ALL=C

# The tools
CL65="$(find_tool cc65/bin/cl65.exe cl65)"
STELLA="$(find_tool stella/Stella.exe stella)"

# Compile all files, the C files first
cd "$HERE"
mkdir -p build
OBJECTS=()
for FILE in $(find . -maxdepth 1 -name '*.c' | sort) $(find . -maxdepth 1 -name '*.s' | sort); do
    build_file "$(basename "$FILE")"
    OBJECTS+=("build/$(basename "$FILE").o")
done

# Link the cartridge
"$CL65" -t atari2600 -o "build/$NAME.bin" -m "build/$NAME.map" -Ln "build/$NAME.lbl" "${OBJECTS[@]}"

# Check that every frame has exactly 262 lines
"$PYTHON" ../../check_frame.py "build/$NAME.bin"

# Report the finished cartridge
echo "Built: $HERE/build/$NAME.bin"

# Start Stella when the first word is run
if [ "${1:-}" = "run" ]; then
    "$STELLA" "build/$NAME.bin"
fi
