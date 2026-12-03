# builds a release APK of WalkQuest that you can install on an Android phone
#
# usage (from the project folder):
#   powershell -ExecutionPolicy Bypass -File scripts\build_release.ps1           # live step tracking (default)
#   powershell -ExecutionPolicy Bypass -File scripts\build_release.ps1 -Demo     # always demo data, no switch
#   powershell -ExecutionPolicy Bypass -File scripts\build_release.ps1 -Install  # also install on a USB-connected phone
#
# signs with android/key.properties if it's there (scripts\create_keystore.ps1), otherwise
# with the debug key which is fine for a demo but not for the Play Store

param(
    [switch]$Demo,
    [switch]$Install
)

$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)

if (-not (Test-Path 'android\key.properties')) {
    Write-Warning 'No android\key.properties found: signing with the debug key. Run scripts\create_keystore.ps1 for a proper release key.'
}

flutter pub get
if ($LASTEXITCODE -ne 0) { throw 'flutter pub get failed.' }

flutter test
if ($LASTEXITCODE -ne 0) { throw 'Tests failed. Fix them before building a release.' }

$buildArgs = @('build', 'apk', '--release')
if ($Demo) { $buildArgs += '--dart-define=WALKQUEST_DEMO=true' }
flutter @buildArgs
if ($LASTEXITCODE -ne 0) { throw 'Build failed.' }

$apk = 'build\app\outputs\flutter-apk\app-release.apk'
Copy-Item $apk 'WalkQuest.apk' -Force
$size = [math]::Round((Get-Item 'WalkQuest.apk').Length / 1MB, 1)
Write-Host ''
Write-Host "APK ready: $(Resolve-Path 'WalkQuest.apk') ($size MB)"

if ($Install) {
    flutter install --release
    if ($LASTEXITCODE -ne 0) { throw 'Install failed. Is the phone connected with USB debugging on?' }
    Write-Host 'Installed on the connected phone.'
} else {
    Write-Host 'To install: connect the phone with USB debugging and run "flutter install --release",'
    Write-Host 'or send WalkQuest.apk to the phone and open it (allow "Install unknown apps").'
}
