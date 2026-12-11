# Builds an Android TEST APK with the dev content channel, so the owner can
# try every screen on a phone before any content is approved.
#
# The dev channel shows draft (unreviewed) content with its draft mark.
# Do NOT publish this APK to the public; release builds for users must use
# tool/build_android.ps1 (prod channel, approved content only). See RB-22.
#
# Same local Windows/JDK 17 workaround as build_android.ps1 (TMP points to a
# short 8.3 path where the JDK cannot create its Unix-domain socket).
# Usage (from the project root):  powershell -File tool/build_android_test.ps1
$ErrorActionPreference = 'Stop'

$udsDir = Join-Path $env:USERPROFILE '.jdk-uds'
New-Item -ItemType Directory -Force $udsDir | Out-Null
$env:TMP = $env:TEMP
$env:JAVA_TOOL_OPTIONS = "-Djdk.net.unixdomain.tmpdir=$udsDir"

flutter build apk --release --dart-define=CONTENT_CHANNEL=dev
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$version = ((Select-String -Path pubspec.yaml -Pattern '^version:\s*(.+)$').Matches[0].Groups[1].Value).Trim() -replace '\+', '-b'
$out = 'build\app\outputs\flutter-apk'
Copy-Item "$out\app-release.apk" "$out\hagaha-test-$version.apk" -Force
Write-Host "Test APK: $out\hagaha-test-$version.apk"
