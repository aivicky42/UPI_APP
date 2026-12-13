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

## Phase 0 device acceptance for 0.1.1+2

The owner installed and explored 0.1.0+1. Keep that installation and its app data. For this test, use the signed Actions artifact from a validation-only run with tag input `v0.1.1`, build `2` and Telegram unchecked. Extract the ZIP if downloading from Actions.

1. On the same phone and Android profile, check About & Updates shows 0.1.0 (build 1). Record phone model and Android version.
2. Open the new APK and choose **Update**. Stop if Android asks for an uninstall, treats this as a separate install, or reports a conflict. Record the exact error without clearing storage. With ADB, the alternative is `adb install -r releases/v0.1.1/app-release.apk`. Before and after the update, `adb shell dumpsys package com.vignesh.upipaymentlab` should show the same firstInstallTime and versionCode increasing from 1 to 2.
3. Confirm one app remains. Check the dark green Local storage test card on Experiments and About & Updates both show Version 0.1.1 (build 2). Check navigation, safety messaging and experiment placeholders.
4. Open Local storage test, enter `Lab 02` and tap Save. Wait for confirmation. Close the dialog and force-stop the app in Android Settings. Reopen it, open the card and tap Load. Confirm the exact text returns.
5. Leave the saved value in place. Build 1 had no test field, so this checks persistence after restart. A later approved higher build can verify the same text survives an upgrade by loading before saving anything.

Record the device, update result, displayed version and loaded value result in PROJECT_STATUS.md. Keep Phase 1 on hold until the owner confirms the device checks and explicitly authorizes further work.

## In-app update acceptance

1. Keep the existing installation. If build 2 is installed, save sample text in Local storage test. Install the signed 0.1.2 build 3 Actions APK over the existing app using Android's Update prompt. Older builds lack the working updater.
2. Confirm Version 0.1.2 (build 3). Load the existing text before saving anything. If there is no sample yet, save one now.
3. Open About & Updates → Check for updates. Confirm the release notes and Version 0.1.3 (build 4). Choose Download APK, then Install. If Android requests permission, choose Open settings, allow installation from UPI Payment Lab, return and tap Install again.
4. Approve Update in the Android installer. Reopen the app, confirm build 4 and load the same text. A fresh check should show no newer published build. You can turn off the installation permission afterward.
5. If installation is blocked, record the exact error and installed version. Keep the app installed and its storage intact. Record the device result before further phases.

Publish a normal stable GitHub release for app visibility. For custom notes, add `docs/releases/vMAJOR.MINOR.PATCH.md` before tagging. Keep notes concise for the phone screen. A validation-only run does not change the feed.
