# Installs, runs, and removes every package in this bucket with Scoop.
# Usage: .\scripts\test-packages.ps1
$ErrorActionPreference = 'Stop'
$bucket = Split-Path $PSScriptRoot

foreach ($file in Get-ChildItem $bucket -Filter *.json) {
    $package = $file.BaseName
    $version = (Get-Content $file -Raw | ConvertFrom-Json).version
    $command = $package -replace '-beta$', ''
    Write-Output "== $package $version"
    scoop install $file.FullName

    if (-not (Get-Command $command -ErrorAction SilentlyContinue)) {
        throw "$package did not install $command"
    }
    # The terminal UI has no command that prints its version.
    if ($command -eq 'catnet') {
        $output = (catnet version | Out-String).Trim()
        Write-Output $output
        if (-not $output.StartsWith("catnet/$version ")) {
            throw "$package does not report version $version"
        }
    }
    scoop uninstall $package
}
Write-Output 'All packages work'
