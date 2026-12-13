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

1. Use Flutter 3.44.6 and Java 17. Set `pubspec.yaml` to `MAJOR.MINOR.PATCH+BUILD`. Use a new tag and a strictly increasing Android version code between 1 and 2100000000.
2. Push approved changes to main and check Continuous integration. In Actions, select Android release → Run workflow on main. For the first build enter `v0.1.0` and `1`. Leave **Verify signed build without publishing** checked for validation.
3. Check the analysis, tests, and verified signer digest against the owner’s offline certificate fingerprint. Both validation and release runs keep the verified APK, checksum and metadata in a downloadable Actions artifact for 30 days. Open the run summary and download the ZIP under Artifacts. Extract it before installing. Keep a copy of the verified fingerprint independently.
4. To publish, push an approved new version tag pointing at the validated commit. The tag push starts the workflow automatically. Manual publication requires the matching tag on the same main commit and the validation checkbox cleared. Never move a published tag. Inspect any draft and its assets after a partial failure.
5. The job checks the APK manifest and certificate, compares prior release metadata, and creates a new release with the APK, SHA-256 file and metadata. It has no asset replacement step. Download the APK and checksum together and run `sha256sum -c app-release.apk.sha256`.
6. Telegram is off by default and never used on tag pushes. Only select **Also send the published release to Telegram** for an explicitly approved manual publication. If selected, check both Telegram status lines. An accepted link provides a fallback if the document upload fails. If both fail, the job fails after publication. Share the existing release link after correcting configuration. Do not republish.

## Phase 0 device acceptance

Install the verified APK on a test device. Open it and check navigation and the safety message. Record the device model, Android version and installed version using `adb shell dumpsys package com.vignesh.upipaymentlab`. Keep the app installed.

For a separately approved test build with a higher version code and the same application ID and signer, run `adb install -r path/to/newer.apk`. Confirm success, the increased version code, unchanged first install time and preservation of any existing app data. Record both results in PROJECT_STATUS.md before requesting Phase 1 approval.
