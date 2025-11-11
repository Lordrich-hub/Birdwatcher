 VS Code-only Android Emulator setup (no Android Studio)

These scripts let you install Android SDK command-line tools, create an AVD and run it — all from VS Code's terminal on Windows.

 1) One-time setup

Run PowerShell as normal (admin not strictly required, but may help the first time) and execute:

```powershell
# From the project root
./scripts/setup_android_cli.ps1
```

This will:
- Create `%LOCALAPPDATA%\Android\Sdk` if missing
- Download Android `cmdline-tools` (latest)
- Add tools to PATH for the current session
- Install: platform-tools, emulator, platform `android-34`, build-tools 34, a Google APIs x86_64 system image
- Accept licenses

If you don't have Java 17+, install it with:
```powershell
winget install --id Microsoft.OpenJDK.17 -e
```

 2) Create an emulator (AVD)

```powershell
./scripts/create_avd.ps1  # creates 'birdy_avd'
```

 3) Start the emulator

```powershell
./scripts/run_avd.ps1     # launches 'birdy_avd' and waits for boot
```

 4) Run your Flutter app on the emulator

```powershell
flutter devices            # verify the emulator is detected
flutter run                # run the app on the listed emulator
```

 Notes
- iOS emulators require macOS; not available on Windows.
- If you move the SDK path, set `ANDROID_SDK_ROOT` to the new location.
- If `sdkmanager`/`avdmanager` is not found, re-run step 1 to refresh PATH for the current session.
