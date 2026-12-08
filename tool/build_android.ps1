# Builds the Android release APK with the prod content channel.
#
# Works around a local Windows/JDK 17 problem on this machine: the TMP
# variable points to a short 8.3 path where the JDK cannot create its
# Unix-domain socket, so Gradle fails with
# "Unable to establish loopback connection". Settings apply to this
# process only. See docs/PROJECT_SETUP_REPORT.md §6.
# Usage (from the project root):  powershell -File tool/build_android.ps1
$ErrorActionPreference = 'Stop'

$udsDir = Join-Path $env:USERPROFILE '.jdk-uds'
New-Item -ItemType Directory -Force $udsDir | Out-Null
$env:TMP = $env:TEMP
$env:JAVA_TOOL_OPTIONS = "-Djdk.net.unixdomain.tmpdir=$udsDir"

flutter build apk --release --dart-define=CONTENT_CHANNEL=prod
exit $LASTEXITCODE
