<#
    Builds Nightjar on Windows.

    Run from PowerShell (no need to be Administrator unless tools are missing):

        powershell -ExecutionPolicy Bypass -File build-windows.ps1            # build
        powershell -ExecutionPolicy Bypass -File build-windows.ps1 -Run       # build, then open Nightjar
        powershell -ExecutionPolicy Bypass -File build-windows.ps1 -InstallTools

    What it does:
      1. Checks for the tools the build needs, and installs any that are missing when -InstallTools is given
         (Git, Python, Rust, Visual Studio 2022 Build Tools with Clang, CMake and Ninja, and pkg-config).
      2. Downloads Ladybird's source at the exact version Nightjar's changes were made against, into .\nightjar-src.
      3. Applies Nightjar's changes from the patches folder next to this script.
      4. Builds with Ladybird's own build script inside the Visual Studio developer environment.

    The first build downloads and compiles all third-party libraries (Qt, Skia and others) and takes a few hours.
    Later builds only recompile what changed.

    Ladybird's native Windows build is experimental upstream. Expect build errors and Windows-specific bugs.
#>
param(
    [switch]$InstallTools,
    [switch]$Run,
    [string]$SourceDir = (Join-Path $PSScriptRoot "nightjar-src")
)

$ErrorActionPreference = "Stop"

# The Ladybird version that Nightjar's patches apply to. Update together with the patches.
$UpstreamRepo   = "https://github.com/LadybirdBrowser/ladybird.git"
$UpstreamCommit = "17201b00872f6bd1f92284b5e2795c11a152a973"
$PatchDir       = Join-Path $PSScriptRoot "patches"

function Write-Step($text) { Write-Host "`n==> $text" -ForegroundColor Cyan }
function Has-Command($name) { return [bool](Get-Command $name -ErrorAction SilentlyContinue) }

# Windows ships "python" and "python3" commands that only open the Microsoft Store, so a command being found is not
# enough: return the first one that actually runs Python 3.
function Find-Python {
    foreach ($candidate in @("py", "python", "python3")) {
        if (-not (Has-Command $candidate)) { continue }
        try {
            $version = & $candidate --version 2>&1 | Out-String
            if ($version -match "Python 3\.") { return $candidate }
        } catch { }
    }
    return $null
}

function Find-VisualStudio {
    $vswhere = Join-Path ${env:ProgramFiles(x86)} "Microsoft Visual Studio\Installer\vswhere.exe"
    if (-not (Test-Path $vswhere)) { return $null }
    $path = & $vswhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Llvm.Clang -property installationPath
    if ([string]::IsNullOrWhiteSpace($path)) { return $null }
    return $path.Trim()
}

function Install-WithWinget($id, $extra = @()) {
    if (-not (Has-Command winget)) { throw "winget is not available. Install '$id' by hand, then run this script again." }
    Write-Host "Installing $id..."
    winget install --id $id --exact --accept-package-agreements --accept-source-agreements @extra
}

# ---------------------------------------------------------------------------------------------------------------
Write-Step "Checking build tools"

$missing = @()
if (-not (Has-Command git))     { $missing += "Git.Git" }
if (-not (Find-Python)) { $missing += "Python.Python.3.12" }
if (-not (Has-Command rustup) -and -not (Has-Command cargo)) { $missing += "Rustlang.Rustup" }
if (-not (Find-VisualStudio)) { $missing += "Microsoft.VisualStudio.2022.BuildTools" }
if (-not (Has-Command pkg-config)) { $missing += "pkg-config" }

if ($missing.Count -gt 0) {
    if (-not $InstallTools) {
        Write-Host "Missing: $($missing -join ', ')" -ForegroundColor Yellow
        Write-Host "Run again with -InstallTools to install them (needs an Administrator PowerShell for Visual Studio)."
        exit 1
    }
    foreach ($tool in $missing) {
        switch ($tool) {
            "Microsoft.VisualStudio.2022.BuildTools" {
                # The C++ workload, Clang (clang-cl), and CMake with Ninja.
                Install-WithWinget $tool @("--override", "--quiet --wait --norestart --add Microsoft.VisualStudio.Workload.VCTools --add Microsoft.VisualStudio.Component.VC.Llvm.Clang --add Microsoft.VisualStudio.Component.VC.Llvm.ClangToolset --add Microsoft.VisualStudio.Component.VC.CMake.Project --includeRecommended")
            }
            "pkg-config" {
                # Ladybird's build instructions use Chocolatey's pkgconfiglite for vcpkg.
                if (-not (Has-Command choco)) {
                    throw "pkg-config is needed. Install Chocolatey (https://chocolatey.org/install), then run: choco install pkgconfiglite -y"
                }
                choco install pkgconfiglite -y
            }
            default { Install-WithWinget $tool }
        }
    }
    Write-Host "Tools installed. Open a new PowerShell window so PATH is refreshed, then run this script again." -ForegroundColor Green
    exit 0
}

$python = Find-Python
$vsPath = Find-VisualStudio
Write-Host "Visual Studio: $vsPath"

# ---------------------------------------------------------------------------------------------------------------
Write-Step "Getting the source"

if (-not (Test-Path (Join-Path $SourceDir ".git"))) {
    git clone --filter=blob:none $UpstreamRepo $SourceDir
    Push-Location $SourceDir
    try {
        git checkout -q $UpstreamCommit
        git switch -q -c nightjar
        git config user.name  "Nightjar"
        git config user.email "build@nightjar.local"

        Write-Step "Applying Nightjar's changes"
        $patches = Get-ChildItem $PatchDir -Filter *.patch | Sort-Object Name
        if ($patches.Count -eq 0) { throw "No patches found in $PatchDir" }
        git am --3way @($patches.FullName)
        if ($LASTEXITCODE -ne 0) { throw "A patch did not apply. Run 'git am --abort' in $SourceDir and check the patch." }
    } finally { Pop-Location }
} else {
    Write-Host "Using the existing source in $SourceDir"
}

# ---------------------------------------------------------------------------------------------------------------
Write-Step "Building (the first build takes a few hours)"

$devShell = Join-Path $vsPath "Common7\Tools\Launch-VsDevShell.ps1"
& $devShell -Arch amd64 -HostArch amd64 -SkipAutomaticLocation | Out-Null

Push-Location $SourceDir
try {
    & $python Meta\ladybird.py build
    if ($LASTEXITCODE -ne 0) { throw "The build failed. The error is shown above." }

    $exe = Get-ChildItem -Path (Join-Path $SourceDir "Build") -Recurse -Filter Nightjar.exe -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($exe) { Write-Host "`nBuilt: $($exe.FullName)" -ForegroundColor Green }

    if ($Run) {
        Write-Step "Opening Nightjar"
        & $python Meta\ladybird.py run
    }
} finally { Pop-Location }
