# Sets up Android SDK command-line tools and installs required packages without Android Studio
# Run in PowerShell as Administrator the first time if possible

$ErrorActionPreference = 'Stop'

# Ensure TLS 1.2 for downloads on older PowerShell
try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch {}
$ProgressPreference = 'SilentlyContinue'

Write-Host "== Android SDK CLI setup ==" -ForegroundColor Cyan

# 1) Determine SDK root
$defaultSdk = Join-Path $env:LOCALAPPDATA 'Android\Sdk'
if ($env:ANDROID_SDK_ROOT -and (Test-Path $env:ANDROID_SDK_ROOT)) {
  $sdkRoot = $env:ANDROID_SDK_ROOT
} else {
  $sdkRoot = $defaultSdk
}
$env:ANDROID_SDK_ROOT = $sdkRoot
$env:ANDROID_HOME = $sdkRoot

New-Item -ItemType Directory -Force -Path $env:ANDROID_SDK_ROOT | Out-Null

# 2) Ensure JDK 17 exists (required by recent Gradle)

Write-Host "Checking Java..." -ForegroundColor Yellow
try {
  $javaVer = (& java -version 2>&1)
  Write-Host "Java detected:`n$javaVer" -ForegroundColor Green
} catch {
  Write-Warning "Java not found on PATH. Install Microsoft OpenJDK 17 first:"
  Write-Host "winget install --id Microsoft.OpenJDK.17 -e" -ForegroundColor Magenta
}

# 3) Download Android cmdline-tools (latest) if missing
$cltDir = Join-Path $env:ANDROID_SDK_ROOT 'cmdline-tools\latest'
if (!(Test-Path $cltDir)) {
  Write-Host "Downloading Android cmdline-tools..." -ForegroundColor Yellow
  $zip = Join-Path $env:TEMP 'cmdline-tools.zip'
  $url = 'https://dl.google.com/android/repository/commandlinetools-win-11076708_latest.zip'
  Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing
  $tmpDir = Join-Path $env:TEMP 'cmdline-tools-extract'
  if (Test-Path $tmpDir) { Remove-Item -Recurse -Force $tmpDir }
  Expand-Archive -Path $zip -DestinationPath $tmpDir -Force
  New-Item -ItemType Directory -Force -Path $cltDir | Out-Null
  # Move contents so final layout is: cmdline-tools\latest\bin
  Get-ChildItem -Path (Join-Path $tmpDir 'cmdline-tools') | ForEach-Object { Move-Item -Force $_.FullName $cltDir }
  Remove-Item $zip -Force
  Remove-Item $tmpDir -Recurse -Force
}

# 4) Add tools to PATH for this session
$tools = @(
  (Join-Path $cltDir 'bin'),
  (Join-Path $env:ANDROID_SDK_ROOT 'platform-tools'),
  (Join-Path $env:ANDROID_SDK_ROOT 'emulator')
) -join ';'
$env:Path = "$tools;$env:Path"

# 5) Install core SDK packages
Write-Host "Installing platform-tools, emulator and platform images..." -ForegroundColor Yellow
try {
  & sdkmanager --sdk_root=$env:ANDROID_SDK_ROOT --install "platform-tools" "emulator" "platforms;android-34" "build-tools;34.0.0" "system-images;android-34;google_apis;x86_64"
} catch {
  Write-Warning "sdkmanager install failed: $($_.Exception.Message)"
}

# 6) Accept licenses (pipe many 'y' answers)
Write-Host "Accepting Android licenses..." -ForegroundColor Yellow
$yes = ("y`n" * 200)
try { $yes | & sdkmanager --sdk_root=$env:ANDROID_SDK_ROOT --licenses } catch { Write-Warning "Accepting licenses encountered an issue." }

Write-Host "Setup complete. You can now create an AVD with scripts/create_avd.ps1" -ForegroundColor Green
