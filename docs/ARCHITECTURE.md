# Architecture

The Flutter client is organized by feature:

- `lib/src/features/experiments`: phase registry and future experiment modules.
- `lib/src/features/home`: responsive navigation and Phase 0 screens.
- `lib/src/features/updates`: update boundary; network, integrity, download, and installer adapters belong here when enabled.

The client has no payment authority. Future backends will own provider secrets, order/payment records, verification, webhook validation, audit history, and idempotency. A payment application's return value is always client-reported until independently checked through an authorized merchant/provider channel.

## Update design

The update flow will read a public GitHub Releases feed, compare version code, show release notes, download the compatible APK, verify a published SHA-256 checksum, then hand installation to Android's package installer. It will never silently install or contain a private GitHub token. Private repositories require a separate authenticated distribution solution.
