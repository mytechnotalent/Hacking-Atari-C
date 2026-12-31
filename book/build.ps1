# =============================================================
# FILE: build.ps1
#
# DESCRIPTION:
# Build the book, the notebooks and the slides of all weeks.
#
# BRIEF:
# Checks how all code is written, builds and checks every
# program of the book, and writes the weeks and the slides.
# Then Typst makes the book as one PDF. A program
# that fails stops the build, so the book never shows broken
# code. With -Record every step of every program is recorded
# again first. Get Typst with: winget install Typst.Typst
#
#   .\book\build.ps1
#   .\book\build.ps1 -Record
#
# AUTHOR: Kevin Thomas
# CREATION DATE: December 30, 2026
# UPDATE DATE: December 31, 2026
# =============================================================

# Path of typst.exe, the command for Python, and whether to record the steps again
param([string]$Typst = "$env:LOCALAPPDATA\Programs\Typst\typst.exe", [string]$Python = "python", [switch]$Record)

# Stop at the first failed command
$ErrorActionPreference = "Stop"

# Name of the finished book
$Book = "..\textbook\Hacking-Atari-C.pdf"

# Settings of Typst
$Options = "--no-pdf-tags", "--root", ".", "--font-path", "fonts"

# Run one of the tools, and stop if it fails
function Invoke-Tool([string]$Name) {
    & $Python -B "tools\$Name.py"
    if ($LASTEXITCODE) { throw "$Name failed. See the message above." }
}

# Check the code, write the weeks and make the PDF
Push-Location $PSScriptRoot
try {
    Invoke-Tool check_standard
    Invoke-Tool test_code
    if ($Record) {
        Invoke-Tool record
        Invoke-Tool stella
    }
    foreach ($Name in "news", "hacks", "make_text", "make_games") { Invoke-Tool $Name }
    foreach ($Name in "make_weeks", "make_slides", "make_readme") { Invoke-Tool $Name }
    & $Typst compile @Options "text\book.typ" $Book
    if ($LASTEXITCODE) { throw "Making the book failed. See the message above." }
}
finally { Pop-Location }
Write-Host "Built: textbook\Hacking-Atari-C.pdf" -ForegroundColor Green
