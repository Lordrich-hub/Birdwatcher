# Creates a Pixel 6 Android Virtual Device using the installed SDK CLI
$ErrorActionPreference = 'Stop'

if (-not $env:ANDROID_SDK_ROOT) {
  $env:ANDROID_SDK_ROOT = Join-Path $env:LOCALAPPDATA 'Android\Sdk'
}
$env:ANDROID_HOME = $env:ANDROID_SDK_ROOT

$cltBin = Join-Path $env:ANDROID_SDK_ROOT 'cmdline-tools\latest\bin'
$env:Path = "$cltBin;$env:ANDROID_SDK_ROOT\platform-tools;$env:ANDROID_SDK_ROOT\emulator;$env:Path"

$avdName = $args[0]
if (-not $avdName) { $avdName = 'birdy_avd' }

Write-Host "Creating AVD '$avdName'..." -ForegroundColor Cyan

# Ensure system image exists (idempotent)
try {
  & sdkmanager --sdk_root=$env:ANDROID_SDK_ROOT --install "system-images;android-34;google_apis;x86_64" | Out-Null
} catch { Write-Warning "Unable to ensure system image: $($_.Exception.Message)" }

# If AVD already exists, skip creation
$existing = & avdmanager list avd | Select-String -SimpleMatch "Name: $avdName"
if ($existing) {
  Write-Host "AVD '$avdName' already exists. Skipping creation." -ForegroundColor Yellow
} else {
  # Create AVD with Android 34 Google APIs x86_64 system image
  # Pipe 'no' to avoid interactive hardware profile prompt
  Write-Host "Running avdmanager create..." -ForegroundColor Yellow
  try {
    "no" | & avdmanager create avd -n $avdName -k "system-images;android-34;google_apis;x86_64" -d pixel_6
  } catch {
    throw "Failed to create AVD '$avdName': $($_.Exception.Message)"
  }
}

Write-Host "Done. Start it with scripts/run_avd.ps1 $avdName" -ForegroundColor Green
