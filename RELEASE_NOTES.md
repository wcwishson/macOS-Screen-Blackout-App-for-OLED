# Release Notes

The [current release](https://github.com/wcwishson/OLED-Blackout/releases/latest) includes OLED Blackout 1.2.2 for both macOS and Windows.

## OLED Blackout 1.2.2 - 2026-08-10

This update makes the Mac app more dependable when displays sleep, wake, connect, or disconnect. Both platform downloads use version 1.2.2, so there is only one current version to choose.

### What Changed

- Improved Mac reliability during display sleep, wake, and monitor changes.
- Preserved the always-on-top blackout and hidden pointer after displays become ready again.
- Reduced the risk of an overnight crash while the Mac is changing its display setup.
- Windows blackout behavior is unchanged; its version now matches macOS at 1.2.2.

### Included Downloads

- `OLEDBlackout-v1.2.2-macOS-universal.zip` works on Apple Silicon and Intel Macs.
- `ScreenBlackoutApp-v1.2.2-Windows-x64-self-contained.exe` is the recommended all-in-one Windows build.
- `ScreenBlackoutApp-v1.2.2-Windows-x64-framework-dependent.exe` is the smaller Windows build for PCs with the .NET 9 Windows Desktop Runtime.

## OLED Blackout 1.2.1 - 2026-08-10

Both platform apps now use the same version number and are available from one download page.

### Included Downloads

- `OLEDBlackout-v1.2.1-macOS-universal.zip` works on Apple Silicon and Intel Macs.
- `ScreenBlackoutApp-v1.2.1-Windows-x64-self-contained.exe` is the recommended all-in-one Windows build.
- `ScreenBlackoutApp-v1.2.1-Windows-x64-framework-dependent.exe` is the smaller Windows build for PCs with the .NET 9 Windows Desktop Runtime.

The Windows version is now 1.2.1 to match macOS. Its blackout behavior is unchanged. Source code is grouped into matching `macos/` and `windows/` directories.

Earlier platform-specific releases remain available in the [release history](https://github.com/wcwishson/OLED-Blackout/releases).

## Windows 1.0.0 - 2026-08-10

This is the first Windows release in the shared OLED Blackout repository.

### Highlights

- Covers every connected monitor with a pure-black, borderless window.
- Keeps the blackout above normal application windows.
- Hides the mouse pointer without creating an unsafe native cursor resource.
- Quits with any mouse click or the `Esc` key.
- Prevents Alt+F4 and ordinary external close messages from dismissing the blackout accidentally.
- Includes a dedicated multi-monitor application icon.

### Downloads

- `ScreenBlackoutApp-v1.0.0-Windows-x64-self-contained.exe` is the recommended all-in-one build.
- `ScreenBlackoutApp-v1.0.0-Windows-x64-framework-dependent.exe` is the smaller build for PCs with the .NET 9 Windows Desktop Runtime.

### Notes

- Both downloads are portable single-file applications and require no installer.
- The Windows app is currently unsigned, so Microsoft Defender SmartScreen may show a warning on first launch.

## macOS 1.2.1 - 2026-05-16

This update improves reliability for people who leave OLED Blackout running for a long time, especially overnight on newer macOS versions.

### What Changed

- Improved long-session stability after updating to macOS 26.5.
- Preserved topmost blackout reinforcement while the app is active.
- Preserved reliable cursor hiding during long sessions.
- Continued support for both one-click and `Esc` exit controls.

### Download

- `OLEDBlackout-v1.2.1-macOS-universal.zip`

### Notes

- The macOS app is unsigned and not notarized.
- Some macOS system alerts can appear above any third-party app.

## Earlier macOS Releases

- [macOS 1.2.0](https://github.com/wcwishson/OLED-Blackout/releases/tag/v1.2.0) added `Esc` exit and keyboard-safe blackout controls.
- [macOS 1.1.0](https://github.com/wcwishson/OLED-Blackout/releases/tag/v1.1.0) improved cursor suppression and topmost reinforcement.
- [macOS 1.0.0](https://github.com/wcwishson/OLED-Blackout/releases/tag/v1.0.0) was the initial Apple Silicon release.
