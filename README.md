# ModernSix

A SpringBoard visual-modernization tweak for **iPod touch 4G / iOS 6.1.6 (10B500)**.

The goal is a flatter, cleaner interface inspired by later iOS releases while retaining the speed and layout conventions of iOS 6.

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

The package is written to the `packages/` directory.

## Installation

Install the generated `.deb` on a jailbroken test device using Cydia or a trusted package installer, then respring.

Keep a way to enter Safe Mode or uninstall the package before testing. Do not install builds that have not been tested on iOS 6.1.6.

## Development status

- **0.1.0** — initial package scaffold and SpringBoard load check.
- **0.2.0** — adds a conservative blue accent appearance pass for UIKit navigation bars, toolbars, tab bars, and segmented controls in SpringBoard.

This is an early test build. It does not yet replace icon artwork, redesign the dock, or change folder layout. Those require separate SpringBoard-specific work and device testing.
