# Project status

## Current phase

Phase 1 — UPI Intent implemented and released. Phase 2 remains out of scope.

## Latest release

[v0.2.1 build 6](https://github.com/aivicky42/UPI_APP/releases/tag/v0.2.1) from `2dcbaf1` passed [CI](https://github.com/aivicky42/UPI_APP/actions/runs/49053154310) and the [signed release workflow](https://github.com/aivicky42/UPI_APP/actions/runs/49053154547). Telegram was skipped.

Real payment → Make payment lists compatible installed apps by name and package. Tapping a row confirms handoff and opens the selected package with the reviewed amount. Returned response text expands automatically when provided. The result remains unverified.

The live updater offered build 6 to build 5 and no repeat update to build 6. Local `releases/v0.2.1/app-release.apk` matches GitHub SHA-256 `3a0a5ec72ed564366fdc261d3026938cd0305fa671d6881db4d7a737ba3ad8cb`.

## Previous release

[v0.2.0 build 5](https://github.com/aivicky42/UPI_APP/releases/tag/v0.2.0) from `050590b`. [CI](https://github.com/aivicky42/UPI_APP/actions/runs/49051607216) and [signed release](https://github.com/aivicky42/UPI_APP/actions/runs/49051607464) passed with the original certificate and application ID. GitHub retained the [artifact](https://github.com/aivicky42/UPI_APP/actions/runs/49051607464/artifacts/16648834571) for 30 days. Telegram was skipped.

The live update client offered build 5 to build 4, downloaded and verified `releases/v0.2.0/app-release.apk`, then correctly returned no update for build 5. The published APK is 51,855,675 bytes. SHA-256 is `a23a47be0c49d3d80193dad5dae8488eeda5f1fe37e30cd0282339d5b27299b8`.

## Completed functionality

- Flutter application shell, responsive navigation, experiment registry, placeholders, and safety messaging.
- Published version 0.2.1+6 with permanent Android ID `com.vignesh.upipaymentlab`.
- GitHub Actions CI and signed Android release workflow.
- About & Updates checks the public GitHub feed, displays notes, verifies downloads and opens Android’s installer after approval.

- [UPI Intent](docs/experiments/UPI_INTENT.md) includes simulation, explicit review before real launches, app discovery, request and response inspectors, reference reuse protection and session-only timelines.

## Pending functionality

Provider verification, backend work and all later experiments remain unimplemented. The lab never treats Intent results as independent confirmation.

## Repository and signing

Source is on [aivicky42/UPI_APP](https://github.com/aivicky42/UPI_APP), branch `main`. The owner controls the permanent keystore and all four repository secrets listed in [the release process](docs/RELEASE_PROCESS.md). No additional secret is required.

The release workflow pins the SHA-256 fingerprint of the owner's configured public certificate, checks the signed APK against it and rejects changes from previous release metadata.

## Test results

- Local Flutter analysis and 13 tests passed. Storage tests use an in-memory preference store. Both workflows parsed and release scripts passed Bash syntax checks and nine release-input scenarios.
- GitHub CI passed on Flutter 3.44.6. Java 17 resolved the Gradle failure with the runner's Java 25 default.
- The owner installed and explored 0.1.0+1 on Android. The owner also confirmed that the in-place upgrade succeeded and preserved saved text.

## Previous in-app upgrade test

- [0.1.2 build 3](https://github.com/aivicky42/UPI_APP/actions/runs/49049235940) is the one-time manual installation for existing users. Local file `releases/v0.1.2/app-release.apk` matches SHA-256 `2972d39dd42adaab2d19beddcda1fff421352619dad34be0a186b07ea333058b`.
- [0.1.3 build 4](https://github.com/aivicky42/UPI_APP/releases/tag/v0.1.3) was the Phase 0 update target. [CI](https://github.com/aivicky42/UPI_APP/actions/runs/49050012907) and [release checks](https://github.com/aivicky42/UPI_APP/actions/runs/49050013099) passed. Both builds have the original signer and package. Telegram was skipped.
- The Dart client detected build 4 from build 3, read the notes and downloaded `releases/v0.1.3/app-release.apk`. SHA-256 `3a370ce9112c53046de100e84c08b3ed8934da9ae77f0f753497e8c0c3cb2c5c` matched GitHub. Build 4 reported no newer version.
- Owner confirmed upgrade and data continuity before Phase 1.

## Previous upgrade artifact

[CI](https://github.com/aivicky42/UPI_APP/actions/runs/49046017022) and [signed validation](https://github.com/aivicky42/UPI_APP/actions/runs/49046021532) passed for `3e341a8` after a Maven Central rate-limit retry. The APK manifest confirms `com.vignesh.upipaymentlab`, 0.1.1, build 2. The signer matches the pinned certificate and build 1. Publication and Telegram were skipped.

The [30-day artifact](https://github.com/aivicky42/UPI_APP/actions/runs/49046021532/artifacts/16647458275) expires 12 January 2027. The local file is `releases/v0.1.1/app-release.apk` (49,623,647 bytes). Both archive and APK checksums passed. APK SHA-256 is `504ba9f0ad782725fabf72bd8281398348b2235f11aed4a43e461e3a3c38f7b3`.

## Initial release

[v0.1.0](https://github.com/aivicky42/UPI_APP/releases/tag/v0.1.0) published from `0e54344` with Android build 1. [CI](https://github.com/aivicky42/UPI_APP/actions/runs/49043963126) and the [signed release](https://github.com/aivicky42/UPI_APP/actions/runs/49043963093) passed. The workflow verified the Android package, version and signer, uploaded the artifact and skipped Telegram.

The extracted APK matches both the bundled checksum and the published GitHub asset. SHA-256 is `da351a3a6b1ceadb175994c29fee0aab6419883c0c99522abcb10efec568975f`.

## Next phone check

Update to build 6 through About & Updates. Verify the amount and receiver on the picker and cancel without selecting an app to test discovery safely. App selection and callbacks were exercised using a mocked channel. Device-specific handoff, amount handling and return behavior need physical testing. No real payment was initiated.
