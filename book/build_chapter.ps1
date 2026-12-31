# =============================================================
# FILE: build_chapter.ps1
#
# DESCRIPTION:
# Build a program of the book, or your own game, and run it.
#
# BRIEF:
# cc65 turns the program into a cartridge in the folder build.
# Then a test program checks that every frame has exactly 262
# lines. With -Run the program starts in Stella, and with -Step
# it stops in the debugger before its first step. With -Answer
# a solution is put into a copy of the program first. -Hold
# keeps the joystick pressed from the beginning: R, L, U, D and
# F for the button, or Reset for the switch. -At, -Old and -New
# change bytes in the finished cartridge, for the hacks.
#
#   .\book\build_chapter.ps1 34 -Run
#   .\book\build_chapter.ps1 20 -Step -Hold L
#   .\book\build_chapter.ps1 5 -Answer swap -Run
#   .\book\build_chapter.ps1 34 -At 0x123 -Old "A9 03" -New "A9 09" -Run
#   .\book\build_chapter.ps1 -Folder mygame -Run
#
# AUTHOR: Kevin Thomas
# CREATION DATE: December 30, 2026
# UPDATE DATE: December 31, 2026
# =============================================================

# Number of the chapter, or a folder of your own, and what to do with the program
param(
    [int]$Chapter,
    [string]$Folder,
    [string]$Answer,
    [switch]$Run,
    [switch]$Step,
    [string]$Hold,
    [int]$At = -1,
    [string]$Old,
    [string]$New,
    [string]$Python = "python"
)

# Stop at the first failed command
$ErrorActionPreference = "Stop"

# The tools
$Root = Split-Path $PSScriptRoot
$Compiler = Join-Path $Root "tools\cc65\bin\cl65.exe"
$Stella = Join-Path $Root "tools\stella\Stella.exe"
foreach ($Tool in $Compiler, $Stella) {
    if (-not (Test-Path $Tool)) { throw "$Tool is missing. Run .\setup.ps1 first." }
}

# Find the folder of the program
function Get-Program {
    if ($Folder) { return Get-Item $Folder }
    $Found = Get-Item (Join-Path $Root ("WEEK{0:d2}\0x*" -f $Chapter))
    if (-not $Found) { throw "There is no program for chapter $Chapter." }
    return $Found
}

# Make an empty folder for what the tools make
function New-Build([string]$Path) {
    if (Test-Path $Path) { Remove-Item (Join-Path $Path "*") -Include *.o, *.c, *.h, *.s, main.* }
    return New-Item -ItemType Directory -Force $Path
}

# Put a solution into a copy of the program
function Copy-Answer($Program) {
    $Solution = Join-Path $Program.FullName "answers\$Answer.c"
    if (-not (Test-Path $Solution)) { throw "There is no solution $Answer in $($Program.Name)." }
    $Copy = New-Build (Join-Path $Program.FullName "build\$Answer")
    Get-ChildItem $Program.FullName -File | Where-Object Extension -In .c, .h, .s | Copy-Item -Destination $Copy.FullName
    & $Python -B (Join-Path $PSScriptRoot "tools\answers.py") $Copy.FullName $Solution | Out-Host
    if ($LASTEXITCODE) { throw "The solution does not fit into the program." }
    return $Copy
}

# Compile one file and give back the name of its object file
function Build-File([string]$Name) {
    $Options = if ($Name -like "*.c") { "-Oirs", "-Cl", "-I", ".", "-Wc", "-W,error" } else { @() }
    & $Compiler -t atari2600 -c -o "build\$Name.o" @Options $Name | Out-Host
    if ($LASTEXITCODE) { throw "cc65 found a mistake in $Name. Read the first error above." }
    return "build\$Name.o"
}

# List the files with one ending. The order is the same on every computer, and so are all addresses
function Get-Source([string]$Ending) {
    $Names = [string[]]@(Get-ChildItem "*.$Ending" | ForEach-Object Name)
    [Array]::Sort($Names, [StringComparer]::Ordinal)
    return $Names
}

# Compile all files and link them into one cartridge
function Build-Program {
    $Files = @(Get-Source "c") + @(Get-Source "s")
    $Objects = @($Files | Where-Object { $_ } | ForEach-Object { Build-File $_ })
    & $Compiler -t atari2600 -o build\main.bin -m build\main.map -Ln build\main.lbl @Objects | Out-Host
    if ($LASTEXITCODE) { throw "The linker found a mistake. Read the first error above." }
}

# Write the names of the program for the debugger of Stella
function Write-Names {
    Select-String "^al 00(\w{4}) \._?([a-zA-Z]\w*)$" build\main.lbl |
        ForEach-Object { "{0,-24} {1}" -f $_.Matches[0].Groups[2].Value, $_.Matches[0].Groups[1].Value } |
        Set-Content build\main.sym
}

# Check that every frame has exactly 262 lines
function Test-Frame {
    & $Python -B (Join-Path $Root "check_frame.py") build\main.bin | Out-Host
    if ($LASTEXITCODE -and -not $Step) { throw "The frame check failed. See the message above." }
    if ($LASTEXITCODE) { Write-Warning "The frame check failed. Now you can look for the reason." }
}

# Turn a text such as "A9 03" into bytes
function Get-Byte([string]$Text) {
    return [byte[]]@($Text.Split(" ") | ForEach-Object { [Convert]::ToByte($_, 16) })
}

# Change some bytes in the finished cartridge, if the old ones are there
function Edit-Cartridge([string]$Path) {
    $Rom = [IO.File]::ReadAllBytes($Path)
    $Bytes = Get-Byte $New
    $Found = [BitConverter]::ToString($Rom, $At, $Bytes.Length).Replace("-", " ")
    if ($Found -ne $Old) { throw "At byte $At there is $Found, not $Old. Look for $Old near it." }
    $Bytes.CopyTo($Rom, $At)
    [IO.File]::WriteAllBytes($Path, $Rom)
    Write-Host "Hacked: byte $At was $Old and is now $New" -ForegroundColor Yellow
}

# Start Stella with settings of its own
function Start-Program([string]$Build) {
    $Options = "-basedir", (Join-Path $Root "tools\stella\config"), "-userdir", $Build
    $Options += "-dev.settings", "1", "-dev.stats", "1", "-dev.tv.jitter", "0"
    if ($Hold -eq "Reset") { $Options += "-holdreset" } elseif ($Hold) { $Options += "-holdjoy0", $Hold }
    if ($Step) {
        $Options += "-dev.ramrandom", "0", "-dev.tiarandom", "0", "-dev.tiadriven", "0", "-dev.hsrandom", "0"
        $Options += "-dev.bankrandom", "0", "-dev.cpurandom", "none", "-debug"
    }
    & $Stella @Options (Join-Path $Build "main.bin")
}

# Find the program, and put the solution into a copy of it
$Source = Get-Program
if ($Answer) { $Source = Copy-Answer $Source }
$Build = New-Build (Join-Path $Source.FullName "build")

# Build it and check the frames
Push-Location $Source.FullName
try {
    Build-Program
    Write-Names
    Test-Frame
}
finally { Pop-Location }
Write-Host "Built: $($Build.FullName)\main.bin" -ForegroundColor Green

# Change bytes when asked
if ($At -ge 0) { Edit-Cartridge (Join-Path $Build.FullName "main.bin") }

# Start it when asked
if ($Run -or $Step) { Start-Program $Build.FullName }
