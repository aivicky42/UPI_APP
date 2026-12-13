# Phase 1 · UPI Intent

## Start safely

Choose Experiments → UPI Intent → Use sample data → Review request. Choose an outcome, tap Run simulation and inspect the decoded fields, raw text and timeline. Simulation uses fictional replies inside Flutter. It never queries or launches other apps. Use fictional inputs. The copied URI is a real link format and other apps may act on it.

## Request and handoff

UPI Payment Lab prepares a request. It does not authenticate a payee. The sender selects a trusted payment app that can handle `upi://pay`. The payment app, its payment service provider, UPI network and participating banks handle any actual transfer to the receiver. Verify the resolved receiver in the payment app. The name entered here is only a label.

| Field | Meaning |
|---|---|
| pa | Receiver VPA (UPI ID) |
| pn | Receiver name |
| am, cu | Positive amount in exact integer paise, serialized as a decimal INR amount |
| tr | Transaction reference. The lab generates one, or accepts 1–35 letters and digits |
| tn | Optional description, up to 80 characters |
| mc | Optional four-digit merchant category code. Use only the assigned value |

Fields are percent-encoded separately. Validation checks structure and precision locally. It cannot prove that the VPA exists or that a bank will accept the request. No merchant code, signature or provider credentials are invented.

Real payment mode clears sample fields. Enter the receiver VPA, name and INR amount. Tap **Make payment** to list compatible installed apps. Review the receiver, amount and selected app’s package. Tapping an app name confirms the handoff and immediately opens that app with the prepared URI. Real money can move. Cancel the picker to test discovery safely. Do not put PINs, bank passwords or secrets into this lab. No payment API key is needed to construct a link. Real use requires a provisioned UPI app and eligible account. Some receivers require merchant onboarding and some handlers reject unsigned requests. The lab does not bypass those restrictions.

## Reading the result

Android may return a result code, a response extra, a data URI, separate fields or no usable data. On return, the inspector expands the response text where available. The receiving app controls whether it accepts the amount, returns to the lab and provides a payload. Separate extras are reconstructed as query text. It shows normalized fields such as status, txnId, txnRef, responseCode and approvalRefNo when supplied. A missing response with Android cancellation is labeled cancelled. SUBMITTED maps to pending. Conflicting signals, mismatched returned details or malformed results can produce unknown. A client-reported success remains **unverified**. A cancellation does not establish whether a debit occurred.

The lab stores a SHA-256 digest of each reserved real reference in Android private preferences before attempting dispatch. Reuse on this installation is blocked, including after a lost response. A failed launch can consume a reference. This protection cannot prevent another device, a copied URI, cleared data or a new reference from duplicating a payment. Check the bank or provider before retrying. App termination can lose a callback. No automatic retries occur.

Request and response details are transient. The last 50 session events show time, mode, outcome and fixed stage labels. They omit receiver, amount, reference and raw response. Keep the clipboard and screenshots private.

## Verification and retail use

The lab has no settlement query, merchant backend or confirmed pricing arrangement. Confirm applicable fees and eligibility with the acquiring bank or provider. In a supermarket, treat this flow as a way to initiate checkout only. Before releasing goods, an independent merchant-side record must match the receiver, exact amount, currency, transaction reference and successful provider status. Production order handling also needs durable deduplication and reconciliation.

## Phone checks

1. Update over build 4. Confirm build 5 and load your saved sample before editing it.
2. In simulation, inspect the generated link and exercise success, failure, pending, cancellation and unavailable app. Confirm unverified labels and redacted session entries.
3. For an optional discovery test, enter a receiver you control in real mode. Tap Make payment, inspect the app names, then cancel without selecting one. No launch should occur.
4. Device-specific app returns require a separate owner-controlled test. Never initiate a real transfer solely to satisfy a software test. Record the Android version, handler package and outcome without private payloads.

## References

- [Google Pay India UPI Intent parameters and verification](https://developers.google.com/pay/india/api/android/in-app-payments)
- [Android scoped package visibility](https://developer.android.com/training/package-visibility/declaring)
- [Android activity results](https://developer.android.com/training/basics/intents/result)
