# creates the release signing key for WalkQuest, you only run it once
#   android/app/upload-keystore.jks  - the key
#   android/key.properties           - tells Gradle where the key is
# both are git-ignored, back them up though since you need the same key to update the app later
#
# usage (from the project folder):  powershell -ExecutionPolicy Bypass -File scripts\create_keystore.ps1

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$keystore = Join-Path $root 'android\app\upload-keystore.jks'
$props = Join-Path $root 'android\key.properties'

if (Test-Path $keystore) {
    Write-Host "Keystore already exists: $keystore"
    exit 0
}

# keytool comes with Java; Android Studio bundles one
$keytool = (Get-Command keytool -ErrorAction SilentlyContinue).Source
if (-not $keytool) {
    $candidates = @(
        "$env:ProgramFiles\Android\Android Studio\jbr\bin\keytool.exe",
        "$env:ProgramFiles\Android\Android Studio\jre\bin\keytool.exe",
        "$env:LOCALAPPDATA\Programs\Android Studio\jbr\bin\keytool.exe"
    )
    $keytool = $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
}
if (-not $keytool) {
    throw "keytool not found. Install Android Studio (or a JDK), or run 'flutter doctor -v' to find Java, then try again."
}

$secure = Read-Host 'Choose a keystore password (at least 6 characters)' -AsSecureString
$bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
$password = [Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr)
[Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
if ($password.Length -lt 6) { throw 'Password must be at least 6 characters.' }

& $keytool -genkeypair -v `
    -keystore $keystore `
    -keyalg RSA -keysize 2048 -validity 10000 `
    -alias upload `
    -storepass $password -keypass $password `
    -dname "CN=WalkQuest, OU=Demo, O=WalkQuest, L=Manama, C=BH"
if ($LASTEXITCODE -ne 0) { throw 'keytool failed.' }

@"
storePassword=$password
keyPassword=$password
keyAlias=upload
storeFile=upload-keystore.jks
"@ | Set-Content -Encoding ASCII $props

Write-Host ''
Write-Host "Done. Created:"
Write-Host "  $keystore"
Write-Host "  $props"
Write-Host 'Keep a backup of both (and the password). Never commit or share them.'
