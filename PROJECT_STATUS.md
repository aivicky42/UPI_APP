# Project status

## Current phase

Phase 0 — Foundation and CI/CD.

## Completed functionality

- Flutter application shell, responsive navigation, experiment registry, placeholders, and safety messaging.
- Version 0.1.0+1 with permanent Android ID `com.vignesh.upipaymentlab`.
- GitHub Actions CI and signed Android release workflow.
- In-app update boundary (not network-enabled in Phase 0).

## Pending functionality

All payment experiments and backend work, beginning with Phase 1 only on instruction.

## Repository and signing

Source is on [aivicky42/UPI_APP](https://github.com/aivicky42/UPI_APP), branch `main`. The owner controls the permanent keystore and all four repository secrets listed in [the release process](docs/RELEASE_PROCESS.md). No additional secret is required.

The release workflow pins the SHA-256 fingerprint of the owner's configured public certificate, checks the signed APK against it and rejects changes from previous release metadata.

## Test results

- Local Flutter analysis and one widget test passed. Both workflows parsed and release scripts passed Bash syntax checks and nine release-input scenarios.
- GitHub CI passed on Flutter 3.44.6. Java 17 resolved the Gradle failure with the runner's Java 25 default.
- Installation and upgrade tests remain pending. The update service has no network or installer implementation.

## Latest release

[v0.1.0](https://github.com/aivicky42/UPI_APP/releases/tag/v0.1.0) published from `0e54344` with Android build 1. [CI](https://github.com/aivicky42/UPI_APP/actions/runs/49043963126) and the [signed release](https://github.com/aivicky42/UPI_APP/actions/runs/49043963093) passed. The workflow verified the Android package, version and signer, uploaded the artifact and skipped Telegram.

The extracted APK matches both the bundled checksum and the published GitHub asset. SHA-256 is `da351a3a6b1ceadb175994c29fee0aab6419883c0c99522abcb10efec568975f`.

## Phase gate

Install the signed APK on an Android test device, then test a separately approved higher build over it without uninstalling. Record the results before requesting explicit approval for Phase 1.
