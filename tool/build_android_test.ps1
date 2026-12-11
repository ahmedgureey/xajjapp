# Builds Android TEST APKs with the dev content channel, so the owner can
# try every screen on a phone before any content is approved.
#
# The dev channel shows draft (unreviewed) content with its draft mark.
# Do NOT publish these APKs to the public; release builds for users must use
# tool/build_android.ps1 (prod channel, approved content only). See RB-22.
#
# Output (build/app/outputs/flutter-apk/):
#   hagaha-test-<version>.apk          universal (all phones, ~65 MB)
#   hagaha-test-arm64-<version>.apk    most phones (~28 MB)
#   hagaha-test-armv7-<version>.apk    older 32-bit phones (~26 MB)
# All of them have the same versionCode (the pubspec build number):
# android/gradle.properties sets force-version-code-ignoring-abi=true, so any
# of them installs as an update over any older one. The owner wants the
# version kept as it is: rebuilding with the SAME versionCode still installs
# as an update (Android only refuses a LOWER one). Never lower it.
#
# Same local Windows/JDK 17 workaround as build_android.ps1 (TMP points to a
# short 8.3 path where the JDK cannot create its Unix-domain socket).
# Usage (from the project root):  powershell -File tool/build_android_test.ps1
$ErrorActionPreference = 'Stop'

$udsDir = Join-Path $env:USERPROFILE '.jdk-uds'
New-Item -ItemType Directory -Force $udsDir | Out-Null
$env:TMP = $env:TEMP
$env:JAVA_TOOL_OPTIONS = "-Djdk.net.unixdomain.tmpdir=$udsDir"

$version = ((Select-String -Path pubspec.yaml -Pattern '^version:\s*(.+)$').Matches[0].Groups[1].Value).Trim() -replace '\+', '-b'
$out = 'build\app\outputs\flutter-apk'

flutter build apk --release --dart-define=CONTENT_CHANNEL=dev
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
Copy-Item "$out\app-release.apk" "$out\hagaha-test-$version.apk" -Force

flutter build apk --release --split-per-abi --dart-define=CONTENT_CHANNEL=dev
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
Copy-Item "$out\app-arm64-v8a-release.apk" "$out\hagaha-test-arm64-$version.apk" -Force
Copy-Item "$out\app-armeabi-v7a-release.apk" "$out\hagaha-test-armv7-$version.apk" -Force

Write-Host "Test APKs:"
Get-ChildItem "$out\hagaha-test-*$version.apk" | ForEach-Object { Write-Host "  $($_.FullName)" }
