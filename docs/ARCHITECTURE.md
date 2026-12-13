# Architecture

The Flutter client is organized by feature:

- `lib/src/features/experiments`: phase registry.
- `lib/src/features/home`: responsive navigation, session summaries and update controls.
- `lib/src/features/updates`: GitHub release lookup, download verification and installer controls.

The client has no payment authority. Future backends will own provider secrets, order/payment records, verification, webhook validation, audit history, and idempotency. A payment application's return value is always client-reported until independently checked through an authorized merchant/provider channel.

## Update design

About & Updates reads the installed version from Android. On request it checks the latest public stable release of aivicky42/UPI_APP. It verifies GitHub's asset digest for release-metadata.json, matches the release tag and pinned signing certificate, and offers only a strictly higher versionCode. The universal app-release.apk is streamed to private cache with a size limit and the GitHub SHA-256 digest is checked before and after staging. No GitHub credential is stored in the app.

MainActivity checks the archive’s package name, version, minimum SDK, installed signer and pinned SHA-256 certificate. The app shares the verified file with the Android installer via a temporary read grant from a restricted FileProvider. Android may require the owner to allow this app as an installation source. The user approves installation and Android enforces signature validation. Opening the installer never counts as a successful update.

The feed excludes Actions-only validation builds. Keep the release asset names, signing certificate and application ID stable. Future test and published builds must increment versionCode even when the previous build was artifact-only.

## UPI Intent

The Flutter feature in `lib/src/features/upi` validates exact INR inputs, encodes a payment request, simulates responses and inspects untrusted callbacks. Real handoff uses `upi_lab/intent` and Android's UpiIntentBridge. Only a user-selected package receives the intent after confirmation. No broad package access is requested. The native bridge checks handler availability and reserves a digest of the reference before launch. MainActivity forwards unrelated results to Flutter. See [the experiment guide](experiments/UPI_INTENT.md).
