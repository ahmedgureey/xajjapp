# Runs every Phase gate check: dependencies, formatting, analysis, tests.
# Usage (from the project root):  powershell -File tool/check.ps1
$ErrorActionPreference = 'Stop'

function Invoke-Step($name, [scriptblock]$cmd) {
    Write-Host "==> $name"
    & $cmd
    if ($LASTEXITCODE -ne 0) { Write-Host "FAILED: $name" -ForegroundColor Red; exit $LASTEXITCODE }
}

Invoke-Step 'flutter pub get' { flutter pub get }
Invoke-Step 'dart format (check only)' { dart format --output=none --set-exit-if-changed . }
Invoke-Step 'flutter analyze' { flutter analyze }
Invoke-Step 'flutter test' { flutter test }
Write-Host 'All checks passed.' -ForegroundColor Green
