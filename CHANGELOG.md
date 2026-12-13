# Changelog

## 0.2.1+6 — Direct UPI app selection

- Make payment opens a chooser with the amount, receiver and installed app names. Tapping a listed app confirms handoff and launches the selected package directly.
- Expand the returned response in real mode. Keep unknown, cancelled and unverified results distinct.
- Test exact amount forwarding, selecting the second app, dismissing the chooser and empty results.

## 0.2.0+5 — UPI Intent

- Added a simulation-first UPI playground, exact INR validation, encoded URI preview, clipboard copy and selectable response scenarios.
- Added Android handler discovery, explicit real-payment review, local duplicate-reference blocking and unverified response inspection.
- Added session-only transaction summaries, redacted event timelines and payment safety tests. Existing Android updates and local storage remain available.

## 0.1.3+4 — Phase 0 update test

- Publish the higher build for a user-approved in-app upgrade with release notes and a saved-text continuity check.

## 0.1.2+3 — Updater installation

- Added GitHub version checks, release notes, download progress, SHA-256 verification, package and signer checks, and Android installation with user approval.
- Added coverage for version comparison, corrupted downloads, release metadata and download confirmation.

## 0.1.1+2 — Phase 0 upgrade test

- Added a dark green Local storage test card on Experiments. The card and About & Updates display the installed Android version and build.
- Added Save and Load for a single non-sensitive test value of up to 100 characters using shared_preferences. The test uses the same package and signing identity as build 1.
- Added a phone-sized widget test covering empty storage, blank input, saving, retrieval after widget recreation, and the version display.
- Distributed as a validation artifact only. No payment features or Telegram delivery.

## 0.1.0 — 2026-12-13

- Created Phase 0 Flutter Android foundation using application ID `com.vignesh.upipaymentlab`.
- Added responsive main navigation and registry of coming-soon experiments.
- Added safety messaging, version/update architecture placeholder, CI, release, signing, and Telegram workflow foundations.
- Added project, security, setup, architecture, and release documentation.
- Hardened release automation: exact Flutter 3.44.6 pin; version/tag/build validation; quality gates; signing and certificate-continuity verification; immutable release assets; and explicit Telegram fallback reporting.
- Enabled AndroidX, pinned the build to Java 17, aligned Java and Kotlin compilation, and removed debug signing fallback.
- Added validation-only dispatch, APK manifest checks, binary certificate comparison against a pinned SHA-256 fingerprint, and Telegram API response checks.
- Retain verified APKs and checksums as Actions artifacts for 30 days. Telegram delivery requires explicit opt-in.
