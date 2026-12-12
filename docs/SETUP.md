# Setup

## Local development

1. Install stable Flutter with Android SDK tooling and accept Android licenses.
2. Run `flutter pub get`, `flutter analyze`, and `flutter test` at repository root.
3. Connect a device or start an emulator, then run `flutter run`.

## Signing identity (one-time, owner-controlled)

Create and securely back up a long-lived upload/release keystore. Do not rotate it after public distribution without a migration plan; Android updates require the same signing identity.

Create `android/key.properties` from `android/key.properties.example`, referencing `android/app/upload-keystore.jks`. Both are ignored by Git. Verify the first signed APK installs, then verify an APK with a higher version code upgrades it without uninstalling.

## GitHub configuration

Enable Actions and grant the release workflow `contents: write`. Configure the secrets in `docs/RELEASE_PROCESS.md`. Use a public repository/release feed before enabling in-app update checks; do not embed credentials for a private repository.
