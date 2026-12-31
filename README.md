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

The package is written to `packages/`.

## Installation safety
Install only on a jailbroken test device. Keep a way to enter Safe Mode or uninstall the package before testing. This project has not yet been compiled or tested on the target iPod.

## Development status
- **0.1.0** — initial package scaffold and SpringBoard load check.
- **0.2.1** — iOS 6-only SpringBoard appearance pass.
- **0.3.0** — attempts to bold digital-clock UILabels inside the iOS 6 `SBAwayView` and changes the `SBAwayLockBar` prompt to “Смахните вверх, чтобы открыть”.

### Important limitation
The stock iOS 6 horizontal unlock control remains active in this version. Changing its prompt does **not** convert the unlock gesture to an upward swipe, and the slider graphics are not yet removed. A real upward-swipe replacement needs a separately implemented gesture and a verified call into the iOS 6 unlock path; hiding the original control before that works would risk leaving the device difficult to unlock.
