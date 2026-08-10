# OLED Blackout for Windows

OLED Blackout for Windows turns every connected display pure black while the computer remains awake. It is a portable application: there is no installer, account, or background service.

## Choose A Download

Both Windows versions are available on the [current OLED Blackout release](https://github.com/wcwishson/OLED-Blackout/releases/latest), alongside the macOS app.

### Self-contained build

Use `ScreenBlackoutApp-v1.2.2-Windows-x64-self-contained.exe` for the simplest setup. It includes the required .NET runtime and works without installing additional dependencies.

### Framework-dependent build

Use `ScreenBlackoutApp-v1.2.2-Windows-x64-framework-dependent.exe` only when the PC already has the .NET 9 Windows Desktop Runtime. This version is much smaller but cannot run without that runtime.

## Use The App

1. Double-click `ScreenBlackoutApp.exe`.
2. All connected monitors become black and the pointer disappears.
3. Click any mouse button once or press `Esc` to quit.

The app stays above ordinary windows and rejects accidental Alt+F4 or normal window-close requests. Windows shutdown and Task Manager can still end it normally.

## Compatibility And Notes

- Designed for 64-bit Windows 10 and Windows 11.
- Requires no administrator access.
- Currently unsigned, so Microsoft Defender SmartScreen may ask you to confirm the first launch.
- Secure-desktop prompts, including some administrator and sign-in screens, can appear above the blackout by design.
- Normal keyboard input other than `Esc` and the Windows keys may still reach the previously active application.

## Build From Source

Install the .NET 9 SDK, open PowerShell in this directory, and run:

```powershell
dotnet build .\ScreenBlackoutApp.sln -c Release
```

Create the lightweight single-file build:

```powershell
dotnet publish .\ScreenBlackoutApp.csproj -c Release -r win-x64 --self-contained false -p:PublishSingleFile=true -o .\publish
```

Create the self-contained single-file build:

```powershell
dotnet publish .\ScreenBlackoutApp.csproj -c Release -r win-x64 --self-contained true -p:PublishSingleFile=true -o .\publish_standalone
```

Generated folders such as `bin`, `obj`, `publish`, and `publish_standalone` are intentionally excluded from Git.
