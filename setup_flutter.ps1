<#
English Cultivation - Flutter Setup for Windows
Run as Administrator:
  Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
  .\setup_flutter.ps1
#>

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Flutter Setup for Windows" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

$FLUTTER_ROOT = "D:\flutter"
$FLUTTER_ZIP_URL = "https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.27.4-stable.zip"
$FLUTTER_ZIP_FILE = "$env:TEMP\flutter.zip"

Write-Host "[1/5] Checking dependencies..." -ForegroundColor Yellow
$has7z = Get-Command "7z" -ErrorAction SilentlyContinue
$hasGit = Get-Command "git" -ErrorAction SilentlyContinue
if (-not $hasGit) {
    Write-Host "  Git not found, install from: https://git-scm.com/download/win" -ForegroundColor DarkYellow
}
Write-Host "  Done" -ForegroundColor Green

Write-Host "[2/5] Downloading Flutter SDK..." -ForegroundColor Yellow
if (Test-Path "$FLUTTER_ROOT\bin\flutter.bat") {
    Write-Host "  Flutter SDK already exists, skipping" -ForegroundColor Green
} else {
    Write-Host "  Downloading ..." -ForegroundColor Gray
    try {
        Invoke-WebRequest -Uri $FLUTTER_ZIP_URL -OutFile $FLUTTER_ZIP_FILE -UseBasicParsing
        Write-Host "  Download complete" -ForegroundColor Green
    } catch {
        Write-Host "  Download failed: $_"
        Write-Host "  Please manually download to $FLUTTER_ROOT" -ForegroundColor Yellow
        exit 1
    }
    Write-Host "  Extracting ..." -ForegroundColor Gray
    if (Test-Path $FLUTTER_ROOT) {
        Remove-Item $FLUTTER_ROOT -Recurse -Force
    }
    if ($has7z) {
        & 7z x $FLUTTER_ZIP_FILE -o"D:\" -y -bso0 | Out-Null
    } else {
        Expand-Archive -Path $FLUTTER_ZIP_FILE -DestinationPath "D:\" -Force
    }
    Remove-Item $FLUTTER_ZIP_FILE -Force
    Write-Host "  Extract complete" -ForegroundColor Green
}

Write-Host "[3/5] Configuring environment variables..." -ForegroundColor Yellow
$currentPath = [Environment]::GetEnvironmentVariable("Path", "User")
$flutterBin = "$FLUTTER_ROOT\bin"
if ($currentPath -notlike "*$flutterBin*") {
    [Environment]::SetEnvironmentVariable("Path", "$currentPath;$flutterBin", "User")
    Write-Host "  Added $flutterBin to PATH" -ForegroundColor Green
}
[Environment]::SetEnvironmentVariable("FLUTTER_ROOT", $FLUTTER_ROOT, "User")
Write-Host "  Set FLUTTER_ROOT=$FLUTTER_ROOT" -ForegroundColor Green
$env:Path = [Environment]::GetEnvironmentVariable("Path", "User")
Write-Host "  Environment setup done" -ForegroundColor Green

Write-Host "[4/5] Checking Android environment..." -ForegroundColor Yellow
$androidSdkRoot = "$env:LOCALAPPDATA\Android\Sdk"
$androidCmdlineTools = "$androidSdkRoot\cmdline-tools\latest\bin\sdkmanager.bat"

if (-not (Test-Path $androidCmdlineTools)) {
    Write-Host "  Android SDK not found, installing commandline tools..." -ForegroundColor DarkYellow
    $cmdlineToolsUrl = "https://dl.google.com/android/repository/commandlinetools-win-latest.zip"
    $cmdlineZip = "$env:TEMP\cmdline-tools.zip"
    try {
        Invoke-WebRequest -Uri $cmdlineToolsUrl -OutFile $cmdlineZip -UseBasicParsing
        New-Item -ItemType Directory -Path "$androidSdkRoot\cmdline-tools" -Force | Out-Null
        Expand-Archive -Path $cmdlineZip -DestinationPath "$androidSdkRoot\cmdline-tools\temp" -Force
        Move-Item "$androidSdkRoot\cmdline-tools\temp\cmdline-tools\*" "$androidSdkRoot\cmdline-tools\latest\" -Force
        Remove-Item "$androidSdkRoot\cmdline-tools\temp" -Recurse -Force
        Remove-Item $cmdlineZip -Force
        Write-Host "  Commandline tools installed" -ForegroundColor Green
    } catch {
        Write-Host "  Auto install failed, please install Android Studio manually" -ForegroundColor Yellow
    }
}

$currentAndroidHome = [Environment]::GetEnvironmentVariable("ANDROID_HOME", "User")
if (-not $currentAndroidHome -and (Test-Path $androidSdkRoot)) {
    [Environment]::SetEnvironmentVariable("ANDROID_HOME", $androidSdkRoot, "User")
    $env:ANDROID_HOME = $androidSdkRoot
    Write-Host "  Set ANDROID_HOME=$androidSdkRoot" -ForegroundColor Green
}

if (Test-Path $androidCmdlineTools) {
    Write-Host "  Accepting Android licenses..." -ForegroundColor Gray
    try {
        & $androidCmdlineTools --licenses 2>&1 | Out-Null
        & $androidCmdlineTools "platforms;android-34" "build-tools;34.0.0" 2>&1 | Out-Null
        Write-Host "  Android SDK installed" -ForegroundColor Green
    } catch {
        Write-Host "  License acceptance failed, run flutter doctor manually" -ForegroundColor DarkYellow
    }
}
Write-Host "  Android check done" -ForegroundColor Green

Write-Host "[5/5] Running flutter doctor..." -ForegroundColor Yellow
$flutterBat = "$FLUTTER_ROOT\bin\flutter.bat"
if (Test-Path $flutterBat) {
    & $flutterBat doctor -v
} else {
    Write-Error "flutter.bat not found at $FLUTTER_ROOT\bin"
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Flutter Setup Complete!" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Next steps:" -ForegroundColor White
Write-Host "  1. Restart terminal to apply environment variables" -ForegroundColor Gray
Write-Host "  2. cd project && flutter pub get" -ForegroundColor Gray
Write-Host "  3. flutter run" -ForegroundColor Gray
