# ModernSix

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

## 0.5.0 dock styling
- Adds a translucent rounded glass-style backing to `SBDockView`.
- Adds a subtle light border and 15-point corner radius.
- iOS 6 has no public system blur API, so this is a translucent glass imitation, not a true live blur.

## Lock screen
- Attempts to bold digital-clock labels.
- Hides the stock `SBAwayLockBar` and adds a swipe-up gesture plus Russian prompt.
- The gesture uses private SpringBoard APIs and is experimental.

## Safety and testing
This project has **not** been compiled or tested on the target iPod touch. Keep a way to enter MobileSubstrate Safe Mode and uninstall the package. Test on a device with a known passcode before relying on the custom unlock gesture. Private class names and method availability must be verified on iOS 6.1.6.
