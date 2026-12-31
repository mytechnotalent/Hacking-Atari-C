# =============================================================
# FILE: Makefile
#
# DESCRIPTION:
# Build the Atari 2600 cartridge of this week.
#
# BRIEF:
# make        compiles all C files with cc65 into the cartridge
#             build/0x002b_vault-chase.bin and checks that every
#             frame has exactly 262 lines.
# make run    starts the cartridge in the Stella emulator.
# make clean  removes the build folder.
#
# AUTHOR: Kevin Thomas
# CREATION DATE: December 30, 2026
# UPDATE DATE: December 30, 2026
# =============================================================

# Name of the cartridge and its path in the build folder
NAME := 0x002b_vault-chase
ROM  := build/$(NAME).bin

# The tools of setup.ps1 if they are there, else those of the system
CL65   := $(or $(wildcard ../../tools/cc65/bin/cl65.exe),cl65)
STELLA := $(or $(wildcard ../../tools/stella/Stella.exe),stella)
PYTHON ?= python3

# Options of the compiler: small code, and every warning is an error
OPTIONS := -Oirs -Cl -I . -Wc -W,error

# One object file for each source file, the C files first
OBJECTS := $(patsubst %,build/%.o,$(sort $(wildcard *.c)) $(sort $(wildcard *.s)))

# Build the cartridge by default
all: $(ROM)

# Link all parts and check the frames
$(ROM): $(OBJECTS)
	$(CL65) -t atari2600 -o $@ -m build/$(NAME).map -Ln build/$(NAME).lbl $^
	$(PYTHON) ../../check_frame.py $@
	@echo "Built: $@"

# Compile one C file
build/%.c.o: %.c $(wildcard *.h) | build
	$(CL65) -t atari2600 -c -o $@ $(OPTIONS) $<

# Assemble one assembly file
build/%.s.o: %.s | build
	$(CL65) -t atari2600 -c -o $@ $<

# Make the build folder
build:
	mkdir -p build

# Start the cartridge in the Stella emulator
run: $(ROM)
	$(STELLA) $(ROM)

# Remove the build folder
clean:
	rm -rf build

# Mark the rules that do not make a file
.PHONY: all run clean
