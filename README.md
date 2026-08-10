# OLED Blackout for macOS and Windows

OLED Blackout covers every connected display with pure black while your computer stays awake and running. Launch it when you want to reduce OLED wear, hide bright windows, or leave the computer running without illuminated screens.

The app displays black pixels. It does not power off the monitors or put the computer to sleep.

## Download

[Open the current release](https://github.com/wcwishson/OLED-Blackout/releases/latest) to choose a macOS or Windows download.

| Platform | Current version | File |
| --- | --- | --- |
| macOS | 1.2.2 | `OLEDBlackout-v1.2.2-macOS-universal.zip` |
| Windows | 1.2.2 | `ScreenBlackoutApp-v1.2.2-Windows-x64-self-contained.exe` |
| Windows with .NET 9 already installed | 1.2.2 | `ScreenBlackoutApp-v1.2.2-Windows-x64-framework-dependent.exe` |

Both platforms use the same release number. When an update mainly affects one platform, the other platform still receives the matching version number so there is only one current version to choose.

For Windows, the self-contained download is recommended. It includes everything needed to run the app. A much smaller download is also available for PCs that already have the .NET 9 Windows Desktop Runtime.

## How To Use It

1. Launch OLED Blackout.
2. Every connected display becomes fully black.
3. Move the mouse normally if needed; the pointer remains hidden over the blackout.
4. Click any mouse button once or press `Esc` to quit.

## What It Does

- Covers all connected displays at the same time
- Uses pure black, borderless full-screen windows
- Keeps the blackout above normal application windows
- Hides the mouse pointer while active
- Quits immediately with one mouse click or the `Esc` key
- Requires no account, network connection, or background service

## Install On macOS

1. Download `OLEDBlackout-v1.2.2-macOS-universal.zip`.
2. Unzip it and move `OLEDBlackout.app` to `/Applications`.
3. If macOS warns that the app is from an unidentified developer, right-click the app and choose `Open` the first time.

The macOS app is currently unsigned and not notarized.

## Install On Windows

1. Download `ScreenBlackoutApp-v1.2.2-Windows-x64-self-contained.exe`.
2. Place it anywhere convenient, such as the Desktop.
3. Double-click it whenever you want to black out the displays.

The Windows app requires no installer or administrator access. It is currently unsigned, so Microsoft Defender SmartScreen may ask you to confirm the first launch.

## Platform Notes

- macOS security alerts and Windows secure-desktop prompts can appear above third-party blackout windows by design.
- On Windows, `Esc` and the Windows keys are handled by the blackout app. Other keyboard input may still reach the application that was active before blackout mode.
- Connecting or disconnecting a monitor while blackout mode is already active may require restarting the app.

## Source Code

- macOS app, Xcode project, and tests: [`macos/`](macos/)
- Windows app and solution: [`windows/`](windows/)
- Release history: [`RELEASE_NOTES.md`](RELEASE_NOTES.md)

The [Windows README](windows/ScreenBlackoutApp/README.md) includes build commands and details about the two Windows packages.
