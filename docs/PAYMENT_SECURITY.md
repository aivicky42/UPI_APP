# Payment security

- Never request, receive, or persist UPI PINs, banking passwords, or provider secrets in the app.
- A UPI Intent callback is client-reported information, not independent proof of payment.
- Independently verify merchant, amount, reference, and provider-confirmed status before marking a real payment verified.
- Keep payment state distinct from order state; use idempotency and duplicate-reference protection.
- Redact sensitive fields in logs and authenticate every webhook according to its provider specification.
- Clearly label simulator/sandbox transactions. No simulation is a real payment.
- Require affirmative user consent immediately before any real-payment launch.
