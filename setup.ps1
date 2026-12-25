# Jarvis 10 — Environment Setup & Build Script for Windows (10 1809+ & 11)
# Created by mushfiqtaowhid
# Supports low-end integrated/WARP PCs up to high-end NVIDIA/AMD gaming rigs.
#   .\setup.ps1                                 auto-detect hardware tier, build, add Start Menu shortcut
#   .\setup.ps1 -Tier low                       low-end mode (no MSAA, no bloom, 30 FPS, WARP software fallback)
#   .\setup.ps1 -Tier medium                    balanced mode (2x MSAA, 3-pass bloom, 60 FPS)
#   .\setup.ps1 -Tier high                      high-end Ultimate mode (4x MSAA, 5-pass HDR bloom, 120 FPS)
#   .\setup.ps1 -Arch x86                       build 32-bit Windows binary
#   .\setup.ps1 -SelfContained                  bundle .NET runtime so target PC needs zero installs
#   .\setup.ps1 -Desktop -StartWithWindows      also add Desktop and Startup shortcuts
#   .\setup.ps1 -Remove                         remove shortcuts (keeps your data folder)
param(
    [ValidateSet('auto', 'low', 'medium', 'high')]
    [string]$Tier = 'auto',
    [ValidateSet('x64', 'x86')]
    [string]$Arch = 'x64',
    [switch]$SelfContained,
    [switch]$Desktop,
    [switch]$StartWithWindows,
    [switch]$Models,
    [switch]$Remove,
    [string]$MenuFolder = [Environment]::GetFolderPath('Programs'),
    [string]$DesktopFolder = [Environment]::GetFolderPath('Desktop'),
    [string]$StartupFolder = [Environment]::GetFolderPath('Startup')
)

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$exe = Join-Path $root 'dist\v2\ItachiSpatial.exe'
$links = @{
    Menu    = Join-Path $MenuFolder 'Jarvis 10.lnk'
    Desktop = Join-Path $DesktopFolder 'Jarvis 10.lnk'
    Startup = Join-Path $StartupFolder 'Jarvis 10.lnk'
}

function Say($ok, $text) {
    Write-Host ("  {0}  {1}" -f ($(if ($ok) { 'ok  ' } else { 'info' })), $text) -ForegroundColor $(if ($ok) { 'Green' } else { 'Yellow' })
}

function Add-Link($path, $arguments = '') {
    $s = (New-Object -ComObject WScript.Shell).CreateShortcut($path)
    $s.TargetPath = $exe
    $s.Arguments = $arguments
    $s.WorkingDirectory = Split-Path $exe
    $s.Description = 'Jarvis 10 — Ben 10 Omnitrix & Ultimatrix AI Assistant'
    $s.Save()
    Say $true "shortcut: $path"
}

if ($Remove) {
    foreach ($l in $links.Values) {
        if (Test-Path $l) { Remove-Item $l; Say $true "removed $l" }
    }
    Write-Host "Your data is preserved in $root\data."
    return
}

Write-Host "=== Jarvis 10 Environment Check ===" -ForegroundColor Green
$build = [Environment]::OSVersion.Version.Build
Say ($build -ge 17763) "Windows 10 (1809+) or Windows 11 (detected build $build)"

$ramGb = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB, 1)
$cores = [Environment]::ProcessorCount
Say $true "CPU cores: $cores | RAM: $ramGb GB"

if ($Tier -eq 'auto') {
    if ($cores -le 2 -or $ramGb -le 4.5) { $Tier = 'low' }
    elseif ($cores -le 6 -or $ramGb -le 9.0) { $Tier = 'medium' }
    else { $Tier = 'high' }
}
Say $true "Selected hardware tier: $Tier (override anytime with -Tier low|medium|high)"

$sdk = (Get-Command dotnet -ErrorAction SilentlyContinue) -and ((dotnet --list-sdks) -match '^10\.')
$run = (Get-Command dotnet -ErrorAction SilentlyContinue) -and ((dotnet --list-runtimes) -match 'WindowsDesktop\.App 10\.')
Say ([bool]$sdk) ".NET 10 SDK (https://dotnet.microsoft.com/download/dotnet/10.0)"
Say ([bool]$run) ".NET 10 Windows Desktop Runtime"

$gpu = $false
if (Get-Command nvidia-smi -ErrorAction SilentlyContinue) {
    $vram = [int]((nvidia-smi --query-gpu=memory.total --format=csv,noheader,nounits | Select-Object -First 1))
    $gpu = $vram -ge 12000
    Say $gpu "NVIDIA GPU VRAM: $vram MB (offline 12B model optional; cloud AI works on ALL PCs!)"
} else {
    Say $true "No NVIDIA GPU detected -> Cloud AI mode (Gemini/Groq/OpenRouter free tiers) runs smoothly on any PC"
}

$tierArgs = switch ($Tier) {
    'low'    { '--low --warp' }
    'medium' { '--medium' }
    'high'   { '--high' }
    default  { '' }
}

if (-not (Test-Path $exe)) {
    if (-not $sdk) {
        throw 'Jarvis 10 is not built yet, and building needs the .NET 10 SDK (https://dotnet.microsoft.com/download/dotnet/10.0).'
    }
    $rid = "win-$Arch"
    $publishArgs = @('-c', 'Release', '-r', $rid, '-p:Platform=' + $Arch, '--nologo', '-v', 'q')
    if ($SelfContained) { $publishArgs += @('--self-contained', 'true') }
    else { $publishArgs += @('--self-contained', 'false') }

    Write-Host "Building Jarvis 10 ($rid, tier: $Tier, self-contained: $SelfContained)..." -ForegroundColor Green
    foreach ($p in 'Itachi.Shell', 'Itachi.Service', 'Itachi.Cli', 'Itachi.Control') {
        dotnet publish (Join-Path $root "src\$p") @publishArgs -o (Join-Path $root 'dist\app')
        if ($LASTEXITCODE) { throw "Building $p failed." }
    }
    dotnet publish (Join-Path $root 'src\Itachi.Spatial') @publishArgs -o (Join-Path $root 'dist\v2')
    if ($LASTEXITCODE) { throw 'Building Spatial HUD failed.' }
}

Add-Link $links.Menu $tierArgs
if ($Desktop) { Add-Link $links.Desktop $tierArgs }
if ($StartWithWindows) { Add-Link $links.Startup "$tierArgs --quiet-start --rest".Trim() }

Write-Host ""
Write-Host "Ready! Launch Jarvis 10 from Start Menu or Start-Jarvis10.cmd." -ForegroundColor Green
Write-Host "Low-end / older PC? Use Start-Jarvis10-LowEnd.cmd (--low --warp)." -ForegroundColor Gray
Write-Host "Hotkeys: Ctrl+Alt+Space (type) | Ctrl+Alt+V (talk) | Ctrl+Alt+H (cockpit) | Ctrl+Alt+End (stop)" -ForegroundColor Gray
