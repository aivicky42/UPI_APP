# Project status

## Current phase

Phase 0 — Foundation and CI/CD.

## Completed functionality

- Flutter application shell, responsive navigation, experiment registry, placeholders, and safety messaging.
- Upgrade test version 0.1.1+2 with permanent Android ID `com.vignesh.upipaymentlab`.
- GitHub Actions CI and signed Android release workflow.
- In-app update boundary (not network-enabled in Phase 0).

## Pending functionality

All payment experiments and backend work, beginning with Phase 1 only on instruction.

## Repository and signing

Source is on [aivicky42/UPI_APP](https://github.com/aivicky42/UPI_APP), branch `main`. The owner controls the permanent keystore and all four repository secrets listed in [the release process](docs/RELEASE_PROCESS.md). No additional secret is required.

The release workflow pins the SHA-256 fingerprint of the owner's configured public certificate, checks the signed APK against it and rejects changes from previous release metadata.

## Test results

- Local Flutter analysis and two widget tests passed. Storage tests use an in-memory preference store. Both workflows parsed and release scripts passed Bash syntax checks and nine release-input scenarios.
- GitHub CI passed on Flutter 3.44.6. Java 17 resolved the Gradle failure with the runner's Java 25 default.
- The owner installed and explored 0.1.0+1 on Android. The in-place upgrade and restart persistence checks are pending.

## Upgrade artifact

[CI](https://github.com/aivicky42/UPI_APP/actions/runs/49046017022) and [signed validation](https://github.com/aivicky42/UPI_APP/actions/runs/49046021532) passed for `3e341a8` after a Maven Central rate-limit retry. The APK manifest confirms `com.vignesh.upipaymentlab`, 0.1.1, build 2. The signer matches the pinned certificate and build 1. Publication and Telegram were skipped.

The [30-day artifact](https://github.com/aivicky42/UPI_APP/actions/runs/49046021532/artifacts/16647458275) expires 12 January 2027. The local file is `releases/v0.1.1/app-release.apk` (49,623,647 bytes). Both archive and APK checksums passed. APK SHA-256 is `504ba9f0ad782725fabf72bd8281398348b2235f11aed4a43e461e3a3c38f7b3`.

## Latest release

[v0.1.0](https://github.com/aivicky42/UPI_APP/releases/tag/v0.1.0) published from `0e54344` with Android build 1. [CI](https://github.com/aivicky42/UPI_APP/actions/runs/49043963126) and the [signed release](https://github.com/aivicky42/UPI_APP/actions/runs/49043963093) passed. The workflow verified the Android package, version and signer, uploaded the artifact and skipped Telegram.

The extracted APK matches both the bundled checksum and the published GitHub asset. SHA-256 is `da351a3a6b1ceadb175994c29fee0aab6419883c0c99522abcb10efec568975f`.

## Phase gate

Follow the [phone test](docs/RELEASE_PROCESS.md) without uninstalling build 1. The dark green Local storage test card first appears in build 2. Check Save and Load across a force-stop and leave the sample in place for a later upgrade. Phase 1 remains on hold.
