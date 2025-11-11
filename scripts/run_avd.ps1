# Launches an Android emulator (AVD) by name and waits for boot completion
$ErrorActionPreference = 'Stop'

if (-not $env:ANDROID_SDK_ROOT) {
  $env:ANDROID_SDK_ROOT = Join-Path $env:LOCALAPPDATA 'Android\Sdk'
}
$env:ANDROID_HOME = $env:ANDROID_SDK_ROOT

# Ensure CLI tools are on PATH for this session
$cltBin = Join-Path $env:ANDROID_SDK_ROOT 'cmdline-tools\latest\bin'
$platformTools = Join-Path $env:ANDROID_SDK_ROOT 'platform-tools'
$emulatorDir = Join-Path $env:ANDROID_SDK_ROOT 'emulator'
$env:Path = "$cltBin;$platformTools;$emulatorDir;$env:Path"

$avdName = $args[0]
if (-not $avdName) { $avdName = 'birdy_avd' }

$emulatorExe = Join-Path $env:ANDROID_SDK_ROOT 'emulator\emulator.exe'
if (!(Test-Path $emulatorExe)) { throw "Android Emulator not found. Run scripts/setup_android_cli.ps1 first." }

Write-Host "Starting emulator '$avdName'..." -ForegroundColor Cyan

# If an emulator is already running, don't start a duplicate
$running = & adb devices | Select-String -Pattern 'emulator-\d+\s+device'
if (-not $running) {
  # Start without snapshot save to avoid occasional corruption; use writable-system off
  $argsList = "-avd $avdName -no-snapshot -no-boot-anim"
  Start-Process -FilePath $emulatorExe -ArgumentList $argsList | Out-Null
} else {
  Write-Host "An emulator is already running. Reusing it." -ForegroundColor Yellow
}

Write-Host "Waiting for device to boot (this can take a few minutes)..." -ForegroundColor Yellow

# Determine emulator serial
$serial = $null
$maxWait = 600
$waited = 0
while ($waited -lt $maxWait) {
  $list = & adb devices
  $m = [Regex]::Match($list, 'emulator-\d+\s+device')
  if ($m.Success) {
    $serial = $m.Value.Split()[0]
    break
  }
  Start-Sleep -Seconds 3
  $waited += 3
}

if (-not $serial) {
  Write-Warning "No emulator device detected within timeout. Continuing."
} else {
  # Wait for boot completed properties
  $bootWait = 600
  $elapsed = 0
  while ($elapsed -lt $bootWait) {
    try {
      $boot = & adb -s $serial shell getprop sys.boot_completed 2>$null
      $anim = & adb -s $serial shell getprop init.svc.bootanim 2>$null
      if ($boot.Trim() -eq '1' -and $anim.Trim() -eq 'stopped') { break }
    } catch {}
    Start-Sleep -Seconds 3
    $elapsed += 3
  }
}

Write-Host "Emulator is up (or timeout reached)." -ForegroundColor Green
Write-Host "Run: flutter devices  and then  flutter run" -ForegroundColor Green
