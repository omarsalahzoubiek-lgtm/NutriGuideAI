# Windows PowerShell 5.1 or PowerShell 7. Use only a server you control.
[CmdletBinding()]
param(
    [string] $ServerUrl,
    [string] $OutputDirectory = [Environment]::GetFolderPath('DesktopDirectory'),
    [int] $BuildNumber = [int]([DateTimeOffset]::UtcNow.ToUnixTimeSeconds() / 60)
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
if (-not $ServerUrl) { $ServerUrl = Read-Host 'Paste the HTTPS address of your NutriGuide website' }
$uri = $null
if (-not [Uri]::TryCreate($ServerUrl.Trim(), [UriKind]::Absolute, [ref]$uri) -or
    $uri.Scheme -ne 'https' -or $uri.UserInfo -or $uri.Query -or $uri.Fragment -or
    $uri.AbsolutePath -ne '/' -or $uri.IsLoopback -or $uri.Host -eq '10.0.2.2') {
    throw 'Enter the HTTPS origin only, without credentials, extra paths, or /api/v1.'
}
if ($BuildNumber -le 0 -or $BuildNumber -gt 2100000000) { throw 'Invalid Android build number.' }
$origin = $uri.GetLeftPart([UriPartial]::Authority)
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
Write-Host "Checking $origin ..."
$health = Invoke-RestMethod -Uri "$origin/api/v1/health" -TimeoutSec 150 -MaximumRedirection 0
if ($health.status -ne 'ok' -or $health.database -ne 'ok' -or
    -not $health.dataset_version -or $health.api_version -notmatch '^1\.3\.') {
    throw 'Check the database, API version and catalog before building.'
}
$manifest = Invoke-RestMethod -Uri "$origin/manifest.json" -TimeoutSec 30 -MaximumRedirection 0
if ($manifest -is [string]) { $manifest = $manifest | ConvertFrom-Json }
if ($manifest.short_name -ne 'NutriGuide') { throw 'NutriGuide Web is missing at this address.' }
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$studioJdk = Join-Path $env:ProgramFiles 'Android\Android Studio\jbr'
$jdk = if (Test-Path "$studioJdk\bin\keytool.exe") { $studioJdk } else { $env:JAVA_HOME }
if (-not $jdk -or -not (Test-Path "$jdk\bin\keytool.exe")) {
    throw 'Install the Android Studio JDK or set JAVA_HOME.'
}
$sdk = if ($env:ANDROID_HOME) { $env:ANDROID_HOME } elseif ($env:ANDROID_SDK_ROOT) {
    $env:ANDROID_SDK_ROOT
} else { Join-Path $env:LOCALAPPDATA 'Android\Sdk' }
$signer = Get-ChildItem -Path "$sdk\build-tools\*\apksigner.bat" -File |
    Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $signer) { throw 'Install Android SDK Build-Tools from Android Studio SDK Manager.' }
if (-not (Test-Path "$sdk\platforms\android-37*\android.jar")) {
    throw 'Install Android SDK Platform 37 in Android Studio, then run the command again.'
}
$flutter = (Get-Command flutter.bat -ErrorAction Stop).Source
$previousJava = $env:JAVA_HOME
$previousSdk = $env:ANDROID_HOME
$previousStore = $env:NG_RELEASE_STORE
$previousPassword = $env:NG_RELEASE_PASSWORD
$env:JAVA_HOME = $jdk
$env:ANDROID_HOME = $sdk
Push-Location $root
try {
    & $flutter pub get --enforce-lockfile
    if ($LASTEXITCODE -ne 0) { throw 'Flutter package restore failed.' }
    if (-not (Test-Path 'android\key.properties')) {
        $keyDir = Join-Path $env:USERPROFILE '.nutriguide'
        $store = Join-Path $keyDir 'release.p12'
        $create = -not (Test-Path $store)
        if ($create) {
            Write-Host 'First release only. If updating a signed APK, configure the ORIGINAL key in android/key.properties instead.'
            Write-Host "Back up this file and your password securely: $store"
        }
        $password = Read-Host 'Release key password (at least 12 characters for a new key)' -AsSecureString
        if ($create -and $password.Length -lt 12) { throw 'Choose a longer password.' }
        $env:NG_RELEASE_PASSWORD = [Net.NetworkCredential]::new('', $password).Password
        $env:NG_RELEASE_STORE = $store
        if ($create) {
            $repeat = Read-Host 'Confirm new password' -AsSecureString
            if ([Net.NetworkCredential]::new('', $repeat).Password -cne $env:NG_RELEASE_PASSWORD) {
                throw 'Passwords do not match.'
            }
            New-Item -ItemType Directory -Path $keyDir -Force | Out-Null
            & "$jdk\bin\keytool.exe" -genkeypair -alias nutriguide -keyalg RSA -keysize 3072 -validity 10000 -storetype PKCS12 -keystore $store -storepass:env NG_RELEASE_PASSWORD -keypass:env NG_RELEASE_PASSWORD -dname 'CN=NutriGuide' -noprompt
            if ($LASTEXITCODE -ne 0) { throw 'Release key generation failed.' }
        }
        & "$jdk\bin\keytool.exe" -list -keystore $store -storepass:env NG_RELEASE_PASSWORD -alias nutriguide | Out-Null
        if ($LASTEXITCODE -ne 0) { throw 'Check your signing password and key.' }
    }
    & $flutter build apk --release --no-pub "--build-number=$BuildNumber" "--dart-define=API_BASE_URL=$origin"
    if ($LASTEXITCODE -ne 0) { throw 'Android release build failed.' }
    $apk = (Resolve-Path 'build\app\outputs\flutter-apk\app-release.apk').Path
    $certificate = & $signer.FullName verify --print-certs $apk
    if ($LASTEXITCODE -ne 0 -or -not $certificate -or ($certificate -match 'Android Debug')) {
        throw 'APK signature verification failed or the APK uses the Android debug key.'
    }
    New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null
    $target = Join-Path $OutputDirectory "NutriGuide-$BuildNumber.apk"
    Copy-Item -LiteralPath $apk -Destination $target
    $hash = (Get-FileHash -Algorithm SHA256 -LiteralPath $target).Hash
    Set-Content -Encoding Ascii -Path "$target.sha256" -Value "$hash  NutriGuide-$BuildNumber.apk"
    Write-Host "Signed APK: $target"
    Write-Host "SHA256: $hash"
} finally {
    $env:NG_RELEASE_STORE = $previousStore
    $env:NG_RELEASE_PASSWORD = $previousPassword
    $env:JAVA_HOME = $previousJava
    $env:ANDROID_HOME = $previousSdk
    Pop-Location
}
