# Project status

## Current phase

Phase 0 — Foundation and CI/CD.

## Completed functionality

- Flutter application shell, responsive navigation, experiment registry, placeholders, and safety messaging.
- Version 0.1.0+1 with permanent Android ID `com.vignesh.upipaymentlab`.
- GitHub Actions CI and signed Android release workflow templates.
- In-app update boundary (not network-enabled until a public release source is selected).

## Pending functionality

All payment experiments and backend work, beginning with Phase 1 only on instruction.

## Known issues

- APK installation, signing, Telegram delivery, and GitHub release have not been exercised.
- Update fetching/downloading/install adapters are intentionally not implemented.
- The workspace's `.git` directory is not writable, so local Git initialization could not be completed.
- Source has not been pushed to the remote `UPI_app` repository: this directory is not a usable Git checkout and has no configured remote.

## Required credentials

Android upload keystore and its credentials; GitHub Actions secrets listed in `docs/RELEASE_PROCESS.md`; Telegram bot token and chat ID if notifications are desired.

## External blockers

Owner must create/protect the signing key and configure GitHub Secrets. A public release source is required before in-app update checks can be enabled.

## Test results

`flutter analyze` passed. `flutter test` passed (1 widget test). Debug APK build was not run because Android/Gradle component download approval was declined. Release workflow validation has been strengthened but cannot be end-to-end tested without owner-managed signing secrets and the remote repository.

## Latest release

None.

## Recommended next task

Complete the manual setup, run CI, install a signed 0.1.0 APK, then authorize Phase 1 UPI Intent work.
