# ModernSix

## 0.8.1 build preparation
- Fixes malformed escaped newline characters in `Tweak.xm`.
- Enables compiler support for Objective-C blocks used by the panel animation.
- Places the PreferenceLoader entry plist in the package layout so the Settings pane can be discovered after installation.
- Adds a GitHub Actions workflow to build a Debian package with Theos and publish it as a workflow artifact.
- A successful CI build and device test are still required before treating the package as install-ready.

## 0.8.0 Control Center prototype
- Adds an experimental bottom Control Center panel, opened with an upward swipe on the SpringBoard home screen.
- Includes a working screen-brightness slider and previous / play-pause / next controls for the system music player.
- Adds an enable/disable switch to the ModernSix Settings pane.
- Wi-Fi, Bluetooth, Airplane Mode, and rotation-lock switches are not included yet; these need verified iOS 6-specific system APIs.
- The panel is a custom dark translucent surface, not a true live blur.


## 0.7.0 Settings pane
- Adds a dedicated ModernSix page to the iOS Settings app through PreferenceLoader.
- Includes switches for flat icons, gloss removal, icon rounding, glass dock, bold lock-screen clock, and swipe-up unlock.
- SpringBoard reads the saved preferences when the corresponding views lay out.
- Requires PreferenceLoader in addition to MobileSubstrate.

A SpringBoard visual-modernization tweak for **iPod touch 4G / iOS 6.1.6 (10B500)**.

## Target
- Device: iPod touch 4G
- OS: iOS 6.1.6 (build 10B500)
- CPU: ARMv7, 32-bit
- Injection: Cydia Substrate / MobileSubstrate
- Build system: Theos

## Build
On a Mac or Linux machine with Theos and an iOS 6-compatible SDK:

```sh
make clean package
```

## 0.6.0 icon styling
- Hooks SpringBoard's `SBIconView` layout and reapplies styling to reused icon views.
- Attempts to hide the separate `_reflection` gloss overlay when present.
- Applies a modern rounded mask to the icon image view without replacing app icon artwork.
- Because SpringBoard private ivars can differ between builds, the icon treatment is defensive and still needs verification on iOS 6.1.6.

## Dock
- Adds a translucent rounded glass-style backing to `SBDockView`.
- Adds a subtle light border and 15-point corner radius.
- iOS 6 has no public system blur API, so this is a translucent glass imitation, not a true live blur.

## Lock screen
- Attempts to bold digital-clock labels.
- Hides the stock `SBAwayLockBar` and adds a swipe-up gesture plus Russian prompt.
- The gesture uses private SpringBoard APIs and is experimental.

## Safety and testing
This project has **not** been compiled or tested on the target iPod touch. Keep a way to enter MobileSubstrate Safe Mode and uninstall the package. Test on a device with a known passcode before relying on the custom unlock gesture. Private class names and ivar availability must be verified on iOS 6.1.6.
