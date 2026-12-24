<p align="center"><img src=".github/icon.png" width="128" alt="MenuBarSwitch icon"></p>
<h1 align="center">MenuBarSwitch</h1>

<p align="center">
  Hide the Mac menu bar automatically when an external display is connected, and bring it back when it isn't.
</p>

<p align="center"><img src=".github/window.png" width="400" alt="MenuBarSwitch window"></p>

## Why
macOS has one setting for hiding the menu bar, and it applies everywhere. On a big monitor you may want the menu bar out of the way, while on the laptop screen, where it sits next to the notch anyway, you want it visible outside full screen. Without this app that means a trip to System Settings every time you plug in or unplug.

MenuBarSwitch keeps two settings instead of one: with an external display and without one. Each can be any of the four macOS modes: Always, On Desktop Only, In Full Screen Only, Never.

## Install
1. Download `MenuBarSwitch.dmg` from the [latest release](https://github.com/CrashSystemZ/MenuBarSwitch/releases/latest) and drag the app to Applications. It is signed and notarized.
2. Open it, choose the modes and turn on **Launch at login**.

The app has no Dock or menu bar icon. Close the window and it keeps working; open the app again to get the window back.

Requires macOS 26 or later and Apple Silicon. Tested on macOS 27.3.

## How it works
- macOS tells the app when the displays change. There is no polling.
- If any display in use isn't built in, the "with an external display" mode applies. AirPlay and Sidecar displays count too. A connected display that is turned off in software, for example with [displayctl](https://github.com/CrashSystemZ/displayctl), doesn't.
- The app writes the same preferences and posts the same notifications as System Settings: `_HIHideMenuBar` and `AppleMenuBarVisibleInFullscreen` in the global domain, `AutoHideMenuBarOption` in `com.apple.controlcenter`. These are undocumented, so a macOS update can change them.
- No special permissions, no network access.

While the app runs, change the modes in its window: a change made in System Settings lasts only until the displays change. After you quit or delete the app, the last mode stays, and System Settings controls it again.

## Build
Needs Xcode 26 or later.

```bash
make app    # build/MenuBarSwitch.app, signed ad hoc
make test
```

`make release IDENTITY="Developer ID Application: …" NOTARY_PROFILE=…` makes the signed and notarized DMG.

## License
[MIT](LICENSE)
