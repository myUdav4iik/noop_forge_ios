# Android

NOOP Forge no longer builds an Android app. The Android app, its build and release workflows and the bridge
that ran the shared Swift core on Android (`Packages/NoopCoreJNI`) were removed on 2026-12-15
([`fork/decisions.md`](fork/decisions.md)). New releases carry no APK; the APKs already attached to earlier
releases stay where they are, but they receive no fixes.

For an Android app for WHOOP straps, see [RyanBR's upstream NOOP](https://github.com/ryanbr/noop).

## History

The cross-platform parity contract was retired on 2026-07-23, and the upstream-derived `android/` tree
with its Gradle and GitHub Actions jobs was first removed on 2026-08-14, when the fork shipped Apple
platforms only. Phase D of the shared-core plan restored `android/` from the upstream merge base on
2026-10-25 and wired the core into every build; from 13.0 (28 November 2026) Android shipped as a released
platform, a Kotlin shell around the shared Swift core. It was removed again on 2026-12-15. Older commits,
release notes and protocol investigations that describe Android refer to that code or to upstream's.
