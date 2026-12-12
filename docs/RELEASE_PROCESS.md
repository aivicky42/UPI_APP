# Release process

## Required GitHub Secrets

| Secret | Purpose |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | Base64 encoding of the persistent upload keystore. |
| `ANDROID_KEY_PROPERTIES` | Complete `key.properties` content; its store path must be `upload-keystore.jks`. |
| `TELEGRAM_BOT_TOKEN` | Optional Telegram bot token for release notification/delivery. |
| `TELEGRAM_CHAT_ID` | Optional recipient chat/channel ID. |

Keep all secrets out of source control and rotate Telegram credentials if exposed. `GITHUB_TOKEN` is supplied by Actions; no personal GitHub token is needed for this public-release workflow.

## Release checklist

1. Run analysis and tests; update changelog and project status.
2. Set `pubspec.yaml` to exact `MAJOR.MINOR.PATCH+BUILD`. The tag must be `vMAJOR.MINOR.PATCH`, and a manually entered build number must equal `BUILD`. Build numbers are positive and strictly increasing.
3. Commit, tag `v<version>`, and push only after owner approval; or manually dispatch **Android release** with exactly matching values.
4. The workflow runs dependency install, static analysis, and tests before building. It verifies the APK signature against the configured keystore and prior release certificate metadata.
5. Confirm the workflow produces a signed APK, checksum, immutable GitHub Release, and Telegram release-link notification. A failed Telegram APK upload is reported as a warning; the GitHub Release link remains the fallback.
6. Install the APK on a test device and then install a newer build over it, confirming data remains intact.

The workflow intentionally fails before building if signing secrets are absent. It must never distribute a debug or unsigned release APK.
