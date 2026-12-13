# Changelog

## 0.1.0 — 2026-12-13

- Created Phase 0 Flutter Android foundation using application ID `com.vignesh.upipaymentlab`.
- Added responsive main navigation and registry of coming-soon experiments.
- Added safety messaging, version/update architecture placeholder, CI, release, signing, and Telegram workflow foundations.
- Added project, security, setup, architecture, and release documentation.
- Hardened release automation: exact Flutter 3.44.6 pin; version/tag/build validation; quality gates; signing and certificate-continuity verification; immutable release assets; and explicit Telegram fallback reporting.
- Enabled AndroidX, pinned the build to Java 17, aligned Java and Kotlin compilation, and removed debug signing fallback.
- Added validation-only dispatch, APK manifest checks, binary certificate comparison against a pinned SHA-256 fingerprint, and Telegram API response checks.
- Retain verified APKs and checksums as Actions artifacts for 30 days. Telegram delivery requires explicit opt-in.
