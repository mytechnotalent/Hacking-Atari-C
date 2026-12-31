# =============================================================
# FILE: build.ps1
#
# DESCRIPTION:
# Build the Atari 2600 cartridge of this week.
#
# BRIEF:
# cc65 compiles all C files and links them into the cartridge
# build\0x002b_vault-chase.bin of 4096 bytes, then check_frame.py
# proves that every frame has exactly 262 lines. Give the switch
# -Run to start it in the Stella emulator after a good build.
#
#   .\build.ps1
#   .\build.ps1 -Run
#
# AUTHOR: Kevin Thomas
# CREATION DATE: December 30, 2026
# UPDATE DATE: December 30, 2026
# =============================================================

# Start the cartridge after a good build, and the command for Python
param([switch]$Run, [string]$Python = "python")

# Stop at the first failed command
$ErrorActionPreference = "Stop"

# Name of the cartridge
$Name = "0x002b_vault-chase"

# Take a tool of setup.ps1 if it is there, else the one of the system
function Find-Tool([string]$Path, [string]$Command) {
    $Own = Join-Path $PSScriptRoot "..\..\tools\$Path"
    if (Test-Path $Own) { return $Own }
    return $Command
}

# Compile one file and give back the name of its object file
function Build-File([string]$File) {
    $Options = if ($File -like "*.c") { "-Oirs", "-Cl", "-I", ".", "-Wc", "-W,error" } else { @() }
    & $Compiler -t atari2600 -c -o "build\$File.o" @Options $File | Out-Host
    if ($LASTEXITCODE) { throw "cc65 found a mistake in $File. Read the first error above." }
    return "build\$File.o"
}

# List the files with one ending. The order is the same on every computer, and so are all addresses
function Get-Source([string]$Ending) {
    $Names = [string[]]@(Get-ChildItem "*.$Ending" | ForEach-Object Name)
    [Array]::Sort($Names, [StringComparer]::Ordinal)
    return $Names
}

# The tools
$Compiler = Find-Tool "cc65\bin\cl65.exe" "cl65"
$Stella = Find-Tool "stella\Stella.exe" "Stella"

# Compile and link the cartridge, then check that every frame has exactly 262 lines
Push-Location $PSScriptRoot
try {
    New-Item -ItemType Directory -Force build | Out-Null
    $Files = @(Get-Source "c") + @(Get-Source "s")
    $Objects = @($Files | Where-Object { $_ } | ForEach-Object { Build-File $_ })
    & $Compiler -t atari2600 -o "build\$Name.bin" -m "build\$Name.map" -Ln "build\$Name.lbl" @Objects
    if ($LASTEXITCODE) { throw "The linker found a mistake. Read the first error above." }
    & $Python -B ..\..\check_frame.py "build\$Name.bin"
    if ($LASTEXITCODE) { throw "The frame check failed. See the message above." }
}
finally { Pop-Location }

# Report the finished cartridge
Write-Host "Built: $(Join-Path $PSScriptRoot "build\$Name.bin")"

# Start Stella when asked
if ($Run) { & $Stella (Join-Path $PSScriptRoot "build\$Name.bin") }
