# Builds dist\release\Jarvis10-Setup-<version>-x64.exe: self-contained single-file Windows installer with startup enabled.
# Created by mushfiqtaowhid. Needs the .NET 10 SDK on Windows.
param(
    [ValidateSet('x64', 'x86')]
    [string]$Arch = 'x64'
)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$stage = Join-Path $root 'dist\stage'
$out = Join-Path $root 'dist\release'
$version = ([xml](Get-Content (Join-Path $root 'Directory.Build.props'))).Project.PropertyGroup.Version
$rid = "win-$Arch"

if (Test-Path $stage) { Remove-Item -Recurse -Force $stage }
New-Item -ItemType Directory -Force $stage, $out | Out-Null

# Publish self-contained apps (Control last so its WPF WindowsBase.dll is preserved).
foreach ($p in 'Itachi.Service', 'Itachi.Cli', 'Itachi.Spatial', 'Itachi.Control') {
    dotnet publish (Join-Path $root "src\$p") -c Release -r $rid -p:Platform=$Arch --self-contained true -v q --nologo -p:DebugType=none -p:GenerateDocumentationFile=false -o (Join-Path $stage 'app')
    if ($LASTEXITCODE) { throw "Publishing $p ($rid) failed." }
}

# Bundle fonts, sounds, guides, launchers, and optional small voice models.
New-Item -ItemType Directory -Force (Join-Path $stage 'assets'), (Join-Path $stage 'docs'), (Join-Path $stage 'models\audio') | Out-Null
Copy-Item (Join-Path $root 'assets\cues.json'), (Join-Path $root 'assets\itachi.ico') (Join-Path $stage 'assets')
Copy-Item -Recurse (Join-Path $root 'assets\fonts') (Join-Path $stage 'assets')
Copy-Item -Recurse (Join-Path $root 'assets\svg') (Join-Path $stage 'assets')
New-Item -ItemType Directory -Force (Join-Path $stage 'assets\sounds') | Out-Null
if (Test-Path (Join-Path $root 'assets\sounds\v2')) {
    Copy-Item -Recurse (Join-Path $root 'assets\sounds\v2') (Join-Path $stage 'assets\sounds')
}

$small = Join-Path $root 'models\audio'
if (Test-Path (Join-Path $small 'silero_vad.onnx')) {
    Copy-Item (Join-Path $small 'silero_vad.onnx') (Join-Path $stage 'models\audio')
}
if (Test-Path (Join-Path $small 'gtcrn_simple.onnx')) {
    Copy-Item (Join-Path $small 'gtcrn_simple.onnx') (Join-Path $stage 'models\audio')
}

foreach ($f in 'GUIDE.md', 'INTEGRATIONS.md', 'SECURITY.md', 'THIRD_PARTY_LICENSES.md') {
    $srcDoc = Join-Path $root "docs\$f"
    if (-not (Test-Path $srcDoc)) { $srcDoc = Join-Path $root $f }
    if (Test-Path $srcDoc) { Copy-Item $srcDoc (Join-Path $stage 'docs') }
}
Copy-Item (Join-Path $root 'LICENSE'), (Join-Path $root 'NOTICE.md'), (Join-Path $root 'README.md') $stage
if (Test-Path (Join-Path $root 'Start-Jarvis10.cmd')) { Copy-Item (Join-Path $root 'Start-Jarvis10.cmd'), (Join-Path $root 'Start-Jarvis10-LowEnd.cmd') $stage }

$csc = if ($Arch -eq 'x86') { Join-Path $env:WINDIR 'Microsoft.NET\Framework\v4.0.30319\csc.exe' } else { Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe' }
$src = Join-Path $root 'src\Itachi.Setup\Setup.cs'
$icon = Join-Path $root 'assets\itachi.ico'
$manifest = Join-Path $root 'src\Itachi.Setup\app.manifest'
$refs = '/r:System.IO.Compression.dll', '/r:System.IO.Compression.FileSystem.dll', '/r:System.Windows.Forms.dll', '/r:System.Drawing.dll', '/r:System.Core.dll'

& $csc /nologo /target:winexe /optimize+ "/platform:$Arch" "/win32icon:$icon" "/win32manifest:$manifest" $refs "/out:$(Join-Path $stage 'Uninstall.exe')" $src
if ($LASTEXITCODE) { throw 'Building the uninstaller failed.' }

$zip = Join-Path $root 'dist\payload.zip'
if (Test-Path $zip) { Remove-Item $zip }
Add-Type -AssemblyName System.IO.Compression.FileSystem
[IO.Compression.ZipFile]::CreateFromDirectory($stage, $zip, 'Optimal', $false)

$exe = Join-Path $out "Jarvis10-Setup-$version-$Arch.exe"
& $csc /nologo /target:winexe /optimize+ "/platform:$Arch" "/win32icon:$icon" "/win32manifest:$manifest" $refs "/resource:$zip,payload.zip" "/out:$exe" $src
if ($LASTEXITCODE) { throw 'Building the installer EXE failed.' }
Remove-Item $zip

"{0}  {1:0.0} MB (installed {2:0.0} MB)" -f $exe, ((Get-Item $exe).Length / 1MB), ((Get-ChildItem -Recurse $stage | Measure-Object Length -Sum).Sum / 1MB)
