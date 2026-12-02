$ErrorActionPreference = "Stop"

$ProjectPath = $PSScriptRoot
if ([string]::IsNullOrEmpty($ProjectPath)) {
    $ProjectPath = Split-Path -Parent $MyInvocation.MyCommand.Path
}
$LogPath = Join-Path $ProjectPath "build-log.txt"
Start-Transcript -Path $LogPath -Force | Out-Null

try {
    Write-Host ""
    Write-Host "======================================" -ForegroundColor Cyan
    Write-Host "   MIDI CHORDS - ANDROID APK BUILDER"
    Write-Host "======================================" -ForegroundColor Cyan
    Write-Host "Project folder: $ProjectPath"
    Set-Location $ProjectPath

    foreach ($File in @("package.json", "capacitor.config.json", "www\index.html", "android-res")) {
        if (!(Test-Path (Join-Path $ProjectPath $File))) {
            throw "Missing: $File . Extract the whole zip into a NEW empty folder and run the script from inside it."
        }
    }

    # Node.js
    if (!(Get-Command node -ErrorAction SilentlyContinue)) { throw "Node.js is not installed. Install LTS from https://nodejs.org" }
    if (!(Get-Command npm  -ErrorAction SilentlyContinue)) { throw "npm was not found. Reinstall Node.js." }

    # Java (JDK 17 needed)
    if (!(Get-Command java -ErrorAction SilentlyContinue)) {
        throw "Java JDK 17 is not installed. Install it from https://adoptium.net (Temurin 17) and run again. (Android Studio also includes it.)"
    }

    # Android SDK
    $Sdk = $env:ANDROID_HOME
    if (!$Sdk) { $Sdk = $env:ANDROID_SDK_ROOT }
    if (!$Sdk) { $Sdk = Join-Path $env:LOCALAPPDATA "Android\Sdk" }
    if (!(Test-Path (Join-Path $Sdk "platform-tools"))) {
        throw "Android SDK not found at $Sdk . Install Android Studio once (https://developer.android.com/studio), open it, let it download the SDK, then run again."
    }
    $env:ANDROID_HOME = $Sdk
    Write-Host "Android SDK: $Sdk"

    Write-Host "`n[1/5] Installing dependencies..." -ForegroundColor Yellow
    npm install --no-audit --no-fund
    if ($LASTEXITCODE -ne 0) { throw "npm install failed. Check your internet connection." }

    Write-Host "`n[2/5] Creating Android project..." -ForegroundColor Yellow
    if (!(Test-Path (Join-Path $ProjectPath "android"))) {
        npx cap add android
        if ($LASTEXITCODE -ne 0) { throw "cap add android failed." }
    }

    Write-Host "`n[3/5] Applying app icon and syncing files..." -ForegroundColor Yellow
    $Res = Join-Path $ProjectPath "android\app\src\main\res"
    Copy-Item (Join-Path $ProjectPath "android-res\*") $Res -Recurse -Force
    $Bg = '<?xml version="1.0" encoding="utf-8"?>' + "`n" + '<resources>' + "`n" + '    <color name="ic_launcher_background">#000000</color>' + "`n" + '</resources>'
    Set-Content -Path (Join-Path $Res "values\ic_launcher_background.xml") -Value $Bg -Encoding UTF8
    $SdkEsc = $Sdk -replace '\\', '/'
    Set-Content -Path (Join-Path $ProjectPath "android\local.properties") -Value "sdk.dir=$SdkEsc" -Encoding ASCII
    npx cap sync android
    if ($LASTEXITCODE -ne 0) { throw "cap sync failed." }

    Write-Host "`n[4/5] Building APK (first run downloads Gradle, can take several minutes)..." -ForegroundColor Yellow
    Push-Location (Join-Path $ProjectPath "android")
    .\gradlew.bat assembleDebug
    $Code = $LASTEXITCODE
    Pop-Location
    if ($Code -ne 0) { throw "Gradle build failed. If it mentions the Java version, install JDK 17. Details: build-log.txt" }

    Write-Host "`n[5/5] Collecting APK..." -ForegroundColor Yellow
    $Version = (Get-Content (Join-Path $ProjectPath "package.json") -Raw | ConvertFrom-Json).version
    $Apk = Join-Path $ProjectPath "android\app\build\outputs\apk\debug\app-debug.apk"
    if (!(Test-Path $Apk)) { throw "APK was not found after the build." }
    $Out = Join-Path $ProjectPath ("Midi-Chords-" + $Version + ".apk")
    Copy-Item $Apk $Out -Force

    Write-Host "`n======================================" -ForegroundColor Green
    Write-Host "       BUILD COMPLETED SUCCESSFULLY"
    Write-Host "======================================" -ForegroundColor Green
    Write-Host "`nAPK:`n$Out" -ForegroundColor Cyan
    Start-Process explorer.exe -ArgumentList "/select,`"$Out`""
}
catch {
    Write-Host "`nBUILD ERROR:" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    Write-Host "`nSee build-log.txt for details." -ForegroundColor Yellow
}
finally {
    Stop-Transcript | Out-Null
    Write-Host "`nPress Enter to close..."
    Read-Host
}
