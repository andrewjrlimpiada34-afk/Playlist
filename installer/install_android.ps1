<#
.SYNOPSIS
    Automated setup, verification, and Android APK installer builder for Playlist.
.DESCRIPTION
    Checks the Flutter toolchain, fetches dependencies, optionally runs static
    analysis and automated tests, builds the Android APK, prints its SHA-256
    checksum, and optionally installs it onto a connected Android device.
.EXAMPLE
    .\installer\install_android.ps1
.EXAMPLE
    .\installer\install_android.ps1 -Mode release -Install
#>

[CmdletBinding()]
param(
    [ValidateSet('debug', 'release')]
    [string]$Mode = 'debug',

    [switch]$Install,
    [switch]$SkipChecks
)

$ErrorActionPreference = 'Stop'

$RepoRoot = Split-Path -Parent $PSScriptRoot
Push-Location $RepoRoot

try {
    Write-Host '=== Playlist Android Setup & Installer ===' -ForegroundColor Cyan

    if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
        throw 'Flutter SDK was not found on PATH. Install Flutter 3.44+ and try again.'
    }

    Write-Host '[1/5] Fetching Flutter dependencies...' -ForegroundColor Yellow
    flutter pub get
    if ($LASTEXITCODE -ne 0) { throw 'flutter pub get failed.' }

    if (-not $SkipChecks) {
        Write-Host '[2/5] Running static analysis...' -ForegroundColor Yellow
        flutter analyze
        if ($LASTEXITCODE -ne 0) { throw 'flutter analyze reported issues.' }

        Write-Host '[3/5] Running unit and widget tests...' -ForegroundColor Yellow
        flutter test
        if ($LASTEXITCODE -ne 0) { throw 'flutter test failed.' }
    } else {
        Write-Host '[2-3/5] Skipping static analysis and tests (-SkipChecks).' -ForegroundColor DarkGray
    }

    Write-Host "[4/5] Building Android APK ($Mode)..." -ForegroundColor Yellow
    flutter build apk "--$Mode"
    if ($LASTEXITCODE -ne 0) { throw "flutter build apk --$Mode failed." }

    $SourceApk = Join-Path $RepoRoot "build\app\outputs\flutter-apk\app-$Mode.apk"
    if (-not (Test-Path $SourceApk)) {
        throw "Expected APK not found at $SourceApk"
    }

    $OutputDir = Join-Path $PSScriptRoot 'output'
    New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null
    $DestApk = Join-Path $OutputDir "playlist-$Mode.apk"
    Copy-Item -Force $SourceApk $DestApk

    $Hash = (Get-FileHash $DestApk -Algorithm SHA256).Hash
    $SizeMB = [math]::Round((Get-Item $DestApk).Length / 1MB, 2)

    Write-Host ''
    Write-Host 'APK built successfully!' -ForegroundColor Green
    Write-Host "  Installer path : $DestApk"
    Write-Host "  Size           : $SizeMB MB"
    Write-Host "  SHA-256        : $Hash"

    if ($Install) {
        Write-Host ''
        Write-Host '[5/5] Installing APK onto connected Android device...' -ForegroundColor Yellow
        flutter install "--$Mode"
        if ($LASTEXITCODE -ne 0) {
            throw 'flutter install failed. Verify a single Android device/emulator is connected with USB debugging enabled.'
        }
        Write-Host 'Installed on device successfully!' -ForegroundColor Green
    } else {
        Write-Host ''
        Write-Host '[5/5] Next step: copy the APK above to your Android phone, or re-run with -Install.' -ForegroundColor Cyan
    }
} finally {
    Pop-Location
}
