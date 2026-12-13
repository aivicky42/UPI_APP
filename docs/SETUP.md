# Setup

## Local development

1. Install Flutter 3.44.6 and JDK 17 with Android SDK tooling and accept Android licenses.
2. Run `flutter pub get`, `flutter analyze`, and `flutter test` at repository root.
3. Connect a device or start an emulator, then run `flutter run`.

## Signing identity (one-time, owner-controlled)

The owner has backed up the permanent signing keystore and configured the four GitHub secrets. Use Actions for signed builds. Local analysis and widget tests require no signing files. Preserve the signing identity for all updates and follow [release validation](RELEASE_PROCESS.md).

## GitHub configuration

Enable Actions and grant the release workflow `contents: write`. Configure the secrets in `docs/RELEASE_PROCESS.md`. Use a public repository/release feed before enabling in-app update checks; do not embed credentials for a private repository.
