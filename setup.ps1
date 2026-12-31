# =============================================================
# FILE: setup.ps1
#
# DESCRIPTION:
# Get the tools that build and run the games.
#
# BRIEF:
# Downloads the cc65 compiler and the Stella emulator into the
# folder tools. Nothing else on the computer is changed. A tool
# that is already there is skipped. Stella must have its known
# fingerprint. The makers of cc65 update it all the time, so its
# fingerprint is only shown.
#
#   .\setup.ps1
#
# AUTHOR: Kevin Thomas
# CREATION DATE: December 30, 2026
# UPDATE DATE: December 30, 2026
# =============================================================

# Folder for the tools
param([string]$ToolsDir = (Join-Path $PSScriptRoot "tools"))

# Stop at the first failed command, and show no slow progress bar
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

# Where the tools come from
$StellaUrl = "https://github.com/stella-emu/stella/releases/download/7.0/Stella-7.0c-windows.zip"
$Cc65Url = "https://sourceforge.net/projects/cc65/files/cc65-snapshot-win64.zip/download"

# Fingerprint of the download of Stella
$StellaHash = "44102CCF8AF74B021CF143DB346E561C5D6ED2A2E91D79EE6D3C99D7C42F4653"

# Programs that must be there at the end
$Stella = Join-Path $ToolsDir "stella\Stella.exe"
$Cc65 = Join-Path $ToolsDir "cc65\bin\cl65.exe"

# Folder for the downloads
$Temp = Join-Path ([IO.Path]::GetTempPath()) "atari-setup-$PID"

# Download one tool and unpack it
function Get-Tool([string]$Name, [string]$Url, [string]$Hash) {
    Write-Host "Downloading $Name..."
    $Zip = Join-Path $Temp "$Name.zip"
    Invoke-WebRequest $Url -OutFile $Zip -UserAgent "curl/8"
    $Found = (Get-FileHash $Zip).Hash
    if (-not $Hash) { Write-Host "SHA256: $Found" }
    elseif ($Found -ne $Hash) { throw "$Name download does not match its known hash." }
    Expand-Archive $Zip (Join-Path $Temp $Name) -Force
}

# Copy an unpacked tool to its place
function Copy-Tool([string]$From, [string]$To) {
    New-Item -ItemType Directory -Force (Join-Path $ToolsDir $To) | Out-Null
    Copy-Item (Join-Path $Temp $From) (Join-Path $ToolsDir $To) -Recurse -Force
}

# Get Stella, if it is missing
function Install-Stella {
    if (Test-Path $Stella) { return Write-Host "Stella is already there." }
    Get-Tool "stella" $StellaUrl $StellaHash
    Copy-Tool "stella\Stella-7.0c\*" "stella"
}

# Get cc65, if it is missing
function Install-Cc65 {
    if (Test-Path $Cc65) { return Write-Host "cc65 is already there." }
    Get-Tool "cc65" $Cc65Url ""
    Copy-Tool "cc65\*" "cc65"
}

# Get what is missing
New-Item -ItemType Directory -Force $Temp, $ToolsDir | Out-Null
try {
    Install-Stella
    Install-Cc65
}
finally { Remove-Item $Temp -Recurse -Force }

# Check that everything arrived
foreach ($File in $Stella, $Cc65) {
    if (-not (Test-Path $File)) { throw "$File is missing after unpacking." }
}
Write-Host "Tools are ready: $ToolsDir" -ForegroundColor Green
