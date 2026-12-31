# =============================================================
# FILE: build.ps1
#
# DESCRIPTION:
# Build the C version of Lampkeeper and run it.
#
# BRIEF:
# Packs rooms.txt into tables, compiles every file in src with
# cc65 and links them into one cartridge. Then a test program
# checks that every frame has exactly 262 lines. The build stops
# at any warning, and if a C file is not formatted. With -Run
# the game starts in Stella.
#
#   .\build.ps1
#   .\build.ps1 -Run
#
# AUTHOR: Kevin Thomas
# CREATION DATE: December 25, 2026
# UPDATE DATE: December 27, 2026
# =============================================================

# Start the game after the build, and the command for Python
param([switch]$Run, [string]$Python = "python")

# Stop at the first failed command
$ErrorActionPreference = "Stop"

# The tools
$Compiler = Join-Path $PSScriptRoot "tools\cc65\bin\cl65.exe"
$Stella = Join-Path $PSScriptRoot "tools\stella\Stella.exe"
foreach ($Tool in $Compiler, $Stella) {
    if (-not (Test-Path $Tool)) { throw "$Tool is missing. Run .\setup.ps1 first." }
}

# Files of the finished game
$Rom = "build\lampkeeper.bin"
$Map = "build\lampkeeper.map"
$Labels = "build\lampkeeper.lbl"

# Stop if the last program failed
function Assert-Success([string]$Step) {
    if ($LASTEXITCODE) { throw "$Step failed. See the message above." }
}

# Compile one file and give back the name of its object file
function Build-File([string]$Name) {
    $Object = "build\$Name.o"
    $Options = if ($Name -like "*.c") { "-Oirs", "-Cl", "-I", "include", "-Wc", "-W,error" } else { @() }
    & $Compiler -t atari2600 -c -o $Object @Options "src\$Name" | Out-Host
    Assert-Success "Compiling $Name"
    return $Object
}

# Count the bytes of all segments in the ROM or in the RAM
function Measure-Bytes([bool]$InRom) {
    $Found = Select-String "^\w+\s+(\w{6})\s+\w{6}\s+(\w{6})\s+\w{5}$" $Map
    $Sizes = $Found | Where-Object { ([Convert]::ToInt32($_.Matches[0].Groups[1].Value, 16) -ge 0xF000) -eq $InRom } |
        ForEach-Object { [Convert]::ToInt32($_.Matches[0].Groups[2].Value, 16) }
    return ($Sizes | Measure-Object -Sum).Sum
}

# Build
Push-Location $PSScriptRoot
try {
    New-Item -ItemType Directory -Force build | Out-Null
    & $Python -B pack_rooms.py
    Assert-Success "Packing the rooms"
    clang-format -i src\room_data.c include\room_data.h
    clang-format --dry-run -Werror (Get-ChildItem src\*.c, include\*.h | Resolve-Path -Relative)
    Assert-Success "Checking the format of the C files"
    $Objects = Get-ChildItem src\*.c, src\*.s | ForEach-Object { Build-File $_.Name }
    & $Compiler -t atari2600 -o $Rom -m $Map -Ln $Labels @Objects
    Assert-Success "Linking"
    # The names for the debugger of Stella
    Select-String "^al 00(\w{4}) \.([_a-zA-Z]\w*)$" $Labels |
        ForEach-Object { "{0,-24} {1}" -f $_.Matches[0].Groups[2].Value, $_.Matches[0].Groups[1].Value } |
        Set-Content build\lampkeeper.sym
    # The size and the frames
    Write-Host "ROM: $(Measure-Bytes $true) of 4096 bytes"
    Write-Host "RAM: $(Measure-Bytes $false) of 112 bytes, plus 16 for the stack"
    & $Python -B check_frame.py $Rom
    Assert-Success "The frame check"
    Write-Host "Built: $Rom" -ForegroundColor Green
    # Start Stella with settings of its own, and with junk in all memory
    if ($Run) {
        $Options = "-basedir", "$PSScriptRoot\tools\stella\config", "-dev.settings", "1", "-dev.stats", "1", "-dev.tv.jitter", "0"
        & $Stella @Options -dev.ramrandom 1 -dev.tiarandom 1 $Rom
    }
}
finally { Pop-Location }
