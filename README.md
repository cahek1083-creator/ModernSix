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

On a Mac or Linux machine with Theos installed:

```sh
make clean package
```

The package is written to the `packages/` directory.

## Installation

Install the generated `.deb` on a jailbroken test device using Cydia or a trusted package installer, then respring.

Keep a way to enter Safe Mode or uninstall the package before testing. Do not install builds that have not been tested on iOS 6.1.6.

## Development status

**0.1.0 — project scaffold.** This initial commit establishes the Theos package and SpringBoard load check. Visual changes are not enabled yet; hooks will be introduced incrementally and tested against iOS 6 before being enabled by default.
