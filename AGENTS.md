# Engineering instructions

1. Start every task by reading this file and `PROJECT_STATUS.md`.
2. Implement only the phase explicitly authorized by the project owner; do not overwrite working experiments.
3. Preserve application ID `com.vignesh.upipaymentlab`, signing identity, and installed-user data. Android version codes must strictly increase for releases.
4. Never collect UPI PINs or bank passwords. Never treat a client Intent result as independently verified payment. Never put secrets in Flutter or commit credentials.
5. Use exact decimal or minor-unit amounts, redact logs, authenticate webhooks, and build idempotency before any provider integration.
6. Add focused tests, run relevant checks, and record unrun checks truthfully.
7. Update documentation, `PROJECT_STATUS.md`, and `CHANGELOG.md` with every implementation task.
8. Do not push, publish, tag, or release without explicit authorization.
