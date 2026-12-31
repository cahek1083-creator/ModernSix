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

## 0.4.0 lock-screen changes
- Boldens clock labels that match a digital time pattern.
- Hides the legacy `SBAwayLockBar` slider.
- Adds an upward pan gesture to `SBAwayView`; an upward movement of at least 65 points calls `SBAwayController -attemptUnlock`, the iOS 6 unlock flow.

## Safety and testing
This is experimental and has **not** been compiled or tested on the target iPod touch. Keep a way to enter MobileSubstrate Safe Mode and uninstall the package. Test first with a known passcode and verify that the passcode screen still appears. If the gesture fails, reboot into Safe Mode and remove ModernSix.

The gesture implementation uses private iOS 6 SpringBoard classes and must be validated on iOS 6.1.6. It is not claimed to be production-safe yet.
