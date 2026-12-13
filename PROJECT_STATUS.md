# Project status

## Current phase

Phase 0 — Foundation and CI/CD.

## Completed functionality

- Flutter application shell, responsive navigation, experiment registry, placeholders, and safety messaging.
- Published version 0.1.3+4 with permanent Android ID `com.vignesh.upipaymentlab`.
- GitHub Actions CI and signed Android release workflow.
- About & Updates checks the public GitHub feed, displays notes, verifies downloads and opens Android’s installer after approval.

## Pending functionality

All payment experiments and backend work, beginning with Phase 1 only on instruction.

## Repository and signing

Source is on [aivicky42/UPI_APP](https://github.com/aivicky42/UPI_APP), branch `main`. The owner controls the permanent keystore and all four repository secrets listed in [the release process](docs/RELEASE_PROCESS.md). No additional secret is required.

The release workflow pins the SHA-256 fingerprint of the owner's configured public certificate, checks the signed APK against it and rejects changes from previous release metadata.

## Test results

- Local Flutter analysis and six tests passed. Storage tests use an in-memory preference store. Both workflows parsed and release scripts passed Bash syntax checks and nine release-input scenarios.
- GitHub CI passed on Flutter 3.44.6. Java 17 resolved the Gradle failure with the runner's Java 25 default.
- The owner installed and explored 0.1.0+1 on Android. The in-place upgrade and restart persistence checks are pending.

## In-app upgrade test

- [0.1.2 build 3](https://github.com/aivicky42/UPI_APP/actions/runs/49049235940) is the one-time manual installation for existing users. Local file `releases/v0.1.2/app-release.apk` matches SHA-256 `2972d39dd42adaab2d19beddcda1fff421352619dad34be0a186b07ea333058b`.
- [0.1.3 build 4](https://github.com/aivicky42/UPI_APP/releases/tag/v0.1.3) is the latest published test release. [CI](https://github.com/aivicky42/UPI_APP/actions/runs/49050012907) and [release checks](https://github.com/aivicky42/UPI_APP/actions/runs/49050013099) passed. Both builds have the original signer and package. Telegram was skipped.
- The Dart client detected build 4 from build 3, read the notes and downloaded `releases/v0.1.3/app-release.apk`. SHA-256 `3a370ce9112c53046de100e84c08b3ed8934da9ae77f0f753497e8c0c3cb2c5c` matched GitHub. Build 4 reported no newer version.
- Android installation approval, permission flow and saved text continuity still require owner testing on the phone.

## Previous upgrade artifact

[CI](https://github.com/aivicky42/UPI_APP/actions/runs/49046017022) and [signed validation](https://github.com/aivicky42/UPI_APP/actions/runs/49046021532) passed for `3e341a8` after a Maven Central rate-limit retry. The APK manifest confirms `com.vignesh.upipaymentlab`, 0.1.1, build 2. The signer matches the pinned certificate and build 1. Publication and Telegram were skipped.

The [30-day artifact](https://github.com/aivicky42/UPI_APP/actions/runs/49046021532/artifacts/16647458275) expires 12 January 2027. The local file is `releases/v0.1.1/app-release.apk` (49,623,647 bytes). Both archive and APK checksums passed. APK SHA-256 is `504ba9f0ad782725fabf72bd8281398348b2235f11aed4a43e461e3a3c38f7b3`.

## Initial release

[v0.1.0](https://github.com/aivicky42/UPI_APP/releases/tag/v0.1.0) published from `0e54344` with Android build 1. [CI](https://github.com/aivicky42/UPI_APP/actions/runs/49043963126) and the [signed release](https://github.com/aivicky42/UPI_APP/actions/runs/49043963093) passed. The workflow verified the Android package, version and signer, uploaded the artifact and skipped Telegram.

The extracted APK matches both the bundled checksum and the published GitHub asset. SHA-256 is `da351a3a6b1ceadb175994c29fee0aab6419883c0c99522abcb10efec568975f`.

## Phase gate

Follow the [in-app test](docs/RELEASE_PROCESS.md#in-app-update-acceptance). Keep the existing app installed, install build 3, save a sample and use About & Updates for build 4. Verify the saved sample before approving Phase 1.
