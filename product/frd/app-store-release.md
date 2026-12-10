# App Store release

Approved requirements for the first iOS release. See the [release plan](../../docs/app-store-release-plan.md) for setup and submission.

## Accounts

- iOS users can sign in, sign up, and connect an existing account with Apple. Support returning sign-in and Hide My Email. Require explicit authentication before linking Apple to an existing account.
- An Apple user can connect Google or set up verified email and password and use that method to sign in to the same AutoX account on Android.
- An owner can initiate account deletion in Settings after reauthentication. Revoke active sessions and Apple credentials. Remove account data and files except for required retention. Explain how to stop store renewal and allow deletion with an active subscription.

## Subscriptions

- Personal accounts on iOS can buy Lite or Standard monthly or annually through StoreKit. Show the localized store price, period, renewal wording, Terms of Use, and Privacy Policy. Manage a subscription in its originating store.
- A verified Personal Free account is eligible for checkout when it has no conflicting access or unresolved store subscription. Restore remains available when checkout is blocked. The same AutoX account can use paid access on either platform.
- The server verifies transactions, binds them to their original account, and issues signed access. Pending payments grant no access. An App Store pending approval blocks new checkout for up to 24 hours or until the server verifies the completed transaction. Cancellation retains access through the paid term. Apply store grace, expiration, refunds, and revocation. Keep existing vehicles and records on expiry.
- If parallel store purchases occur, preserve both records and flag the overlap for support. Use the higher entitled tier, or the later entitlement end when tiers match.

## Restore Purchases

- Show Restore Purchases under Personal Plans & Subscriptions on iOS and Android. Verify the current store purchases and refresh the signed license before showing restored access.
- Report no active purchase, pending payment, account mismatch, and retryable failure distinctly. Restoring on a different AutoX account must never transfer ownership.
- Refresh store purchases on launch and resume without an Apple sign-in prompt. Explicit iOS restore may prompt the user to authenticate to the App Store.

## Permission and release acceptance

- Request camera and photo access at point of use for media and QR workflows. Request local notifications when the user enables reminders. Verify denial handling and keep manual trip entry available with trip GPS off.
- Verify Apple sign-up, returning sign-in, hidden email, linking, cross-platform access, and deletion with an active subscription.
- Verify each App Store product on TestFlight and the existing Play products on Internal Testing. Cover reinstall, account switches, pending payment, duplicate events, network loss, renewal, grace, cancellation, refund, and revocation.
- Verify English and Burmese screens and archive permissions on iPhone and iPad. Submit the first iOS version with its subscription group and all four product records.
