# Release AutoX on the App Store

Google Play production baseline is 1.1.0 (11). The iOS release targets iPhone and iPad. Track acceptance in the [App Store release FRD](../product/frd/app-store-release.md).

## Developer account and signing

1. Confirm the Apple team owns `com.dco.dcoMobile`. Enable Sign in with Apple on the App ID and Runner target. Generate or refresh the App Store distribution profile and inspect the signed entitlements.
2. Have the Account Holder complete the Paid Apps Agreement, tax, and banking setup. Create or confirm the App Store Connect app record and give the release operator access to upload and submit it.
3. Match the production Play storefront list, including Myanmar where available. Confirm the same availability for the subscription group. Choose the closest supported App Store price points to the approved paid-plan prices for each launch storefront. The app displays the store's actual price.
4. In **Apps → AutoX → Monetization → Subscriptions**, create one auto-renewable group. Use **AutoX Personal** for the reference name and English (U.S.) group display name. Choose the existing app name for display. Add the four products below. Use the name column for both the reference name and English display name. Rank Standard first and stack both durations of each tier at the same level. [Apple subscription setup](https://developer.apple.com/help/app-store-connect/manage-subscriptions/offer-auto-renewable-subscriptions/)

| Level | Name | Apple product ID | Duration | Play product / base plan | AutoX catalog USD / MMK |
| --- | --- | --- | --- | --- | --- |
| 1 | AutoX Standard Monthly | `autox_standard_monthly` | 1 month | `autox_standard` / `monthly` | $2.99 / 9,000 |
| 1 | AutoX Standard Annual | `autox_standard_annual` | 1 year | `autox_standard` / `annual` | $29.99 / 90,000 |
| 2 | AutoX Lite Monthly | `autox_lite_monthly` | 1 month | `autox_lite` / `monthly` | $1.00 / 3,000 |
| 2 | AutoX Lite Annual | `autox_lite_annual` | 1 year | `autox_lite` / `annual` | $10.00 / 30,000 |

5. Add English (U.S.) descriptions for both durations. Use **Up to 3 vehicles, 3 shares and 150 MB** for Lite and **10 vehicles, unlimited sharing and 500 MB** for Standard. Compare the [AutoX catalog](https://api.autoxmm.com/v1/pricing) with the active Play base plans before saving regional prices and availability. Both apps display their store's localized checkout prices.
6. For this single-owner release, turn off Multiseat Purchases and leave Family Sharing off. Each purchase binds to one AutoX account. Vehicle sharing happens inside AutoX. Start with ordinary auto-renewal and no introductory offers. [Apple purchase options](https://developer.apple.com/help/app-store-connect/reference/in-app-purchases-and-subscriptions/auto-renewable-subscription-information/)
7. After sandbox setup, capture each selected tier and duration on **Settings → Plans & subscriptions** with the store price and purchase button visible. Attach the matching screenshot under each subscription's Review Information. Suggested review notes for each product, replacing the bracketed fields:

   > Sign in with the verified personal account supplied in App Review Information. Open Settings → Plans & subscriptions, select [Lite or Standard] and [Monthly or Annual], then tap Subscribe with the App Store. Use Restore purchases on this screen with the same AutoX and Apple accounts. Manage subscription opens Apple's subscription settings.

8. Include the [standard Apple license](https://www.apple.com/legal/internet-services/itunes/dev/stdeula/) link in the listing description and confirm the privacy policy URL. Once all four products are Ready to Submit, select all four under **In-App Purchases and Subscriptions** on the first iOS version and submit them with the build. [Apple's first IAP submission guide](https://developer.apple.com/help/app-store-connect/manage-submissions-to-app-review/submit-an-in-app-purchase/)

## API and device testing

1. Store the Sign in with Apple and In-App Purchase keys as separate backend secrets. Register the application mail sender with Apple's private relay and verify delivery. Keep the Apple browser Services ID separate from the native client identifier.
2. Set the production and sandbox App Store Server Notifications V2 URLs. Confirm a signed test notification reaches each endpoint. Schedule hourly App Store reconciliation and monitor failed runs. Keep sandbox transactions scoped to dedicated test and review accounts.
3. Deploy additive database and API changes using the [Azure API runbook](azure-deploy.md#step-3--deploy-to-container-apps). Verify Google sign-in and signed subscription access on the serving revision before and after rollout. Preserve the complete environment and secret references.
4. Archive on a supported Xcode and iOS SDK. Use production API configuration and real authentication. Upload a build with an unused version and build number. Verify iPhone and iPad on TestFlight and regress the shipped Android purchase path through Play Internal Testing. [Apple upload requirements](https://developer.apple.com/support/upcoming-requirements/)

## Permissions and submission

- Inspect the release archive for the Apple sign-in entitlement, appropriate camera and photo library usage strings, and privacy manifests. Trip GPS is disabled for the first iOS release. The archive must omit location permission strings and the background location mode.
- Test contextual camera, photo library, and local notification prompts, including denial. Files use the system picker. Local notifications use device authorization.
- Inventory collected data, required-reason APIs, and SDK behavior, including Firebase Analytics. Use the archive's privacy report to complete App Privacy. Verify the public `/privacy`, `/terms`, and `/docs` URLs. The support URL is `https://www.autoxmm.com/docs`, which lists the AutoX support email. Complete age rating and export compliance. [Apple privacy details](https://developer.apple.com/app-store/app-privacy-details/), [Required-reason APIs](https://developer.apple.com/documentation/BundleResources/describing-use-of-required-reason-api)
- Prepare iPhone and iPad screenshots and review notes with a working reviewer account and sign-in, purchase, restore, and deletion steps. Use manual release. Monitor verification failures, notification delivery, and reconciliation once the app is live.

## Backend configuration

- In **Users and Access → Integrations → Keys → In-App Purchase**, generate a dedicated key named **AutoX Subscriptions**. Download the private key once and record its Key ID and Issuer ID. Store the key's complete PEM in an Azure secret referenced by `APPLE_STORE_KEY`. The API accepts escaped newlines. Keep the existing Sign in with Apple key in `APPLE_PRIVATE_KEY`. [Apple IAP keys](https://developer.apple.com/help/app-store-connect/configure-in-app-purchase-settings/generate-keys-for-in-app-purchases/)
- In **Apps → AutoX → App Information**, copy the numeric Apple ID. Under App Store Server Notifications, choose Version 2 for both [server URLs](https://developer.apple.com/help/app-store-connect/configure-in-app-purchase-settings/enter-server-urls-for-app-store-server-notifications). Use `https://api.autoxmm.com` with the paths below.
- Prepare verified personal Free accounts for TestFlight and App Review. Use their AutoX user UUIDs in the sandbox allowlist. Existing gifts, direct terms and unresolved store subscriptions can block new checkout. Use a fresh eligible account for each first-purchase test. TestFlight exercises Apple's sandbox verification path. Local Xcode StoreKit transactions cannot pass the API's Sandbox/Production environment check.
- Set `APPLE_NATIVE_AUTH_ENABLED=on` with `APPLE_BUNDLE_ID`, `APPLE_TEAM_ID`, `APPLE_KEY_ID`, and `APPLE_PRIVATE_KEY`. Store a 32-byte random hex-encoded `APPLE_CREDENTIAL_KEY` as a secret and preserve it across revisions so the backend can revoke existing Apple credentials.
- Set `APPLE_APP_ID` to the numeric Apple ID shown in App Store Connect. Set `APPLE_STORE_KEY_ID`, `APPLE_STORE_ISSUER_ID`, and the separate `APPLE_STORE_KEY`. Set `APPLE_STORE_ROOT_CERTIFICATES` to comma-separated base64 DER certificates from [Apple PKI](https://www.apple.com/certificateauthority/). Set `APPLE_SANDBOX_USER_IDS` to the comma-separated AutoX UUIDs of dedicated TestFlight and review accounts.
- Use `/v1/billing/app-store/notifications/production` and `/v1/billing/app-store/notifications/sandbox` on the public API. Schedule `npm run billing:reconcile-apple` hourly, or `node dist/scripts/reconcile-apple.js` from the compiled deployment. Alert on command failure and account deletion cleanup retries.
- Set `APPLE_BILLING_ENABLED=on` after configuring products and the signed-license key. Pause sales with `APPLE_BILLING_ENABLED=off` while keeping verification credentials active. Confirm signed license refresh and both callback paths before release.
- The new app uses `POST /v1/users/me/erase` for permanent deletion. Older builds keep the deactivation behavior they describe to users. Permanent deletion clears private personal data and queues Apple revocation and file removal. Store payment and organization history keep references to a scrubbed account ID. Confirm the retention scope with the data owner before submission and reflect it in the privacy policy.

## Build with analytics advertising features disabled

From `mobile/`, build the signed upload with this command. Confirm the version and build number are available before uploading.

```sh
FIREBASE_ANALYTICS_WITHOUT_ADID=true flutter build ipa --release \
  --dart-define-from-file=config/prod.json --dart-define=DCO_MOCK_AUTH=false \
  --build-name=1.2.0 --build-number=12
```

Inspect the archive for the advertising ID variant of Firebase Analytics. Review the resulting SDK privacy report before entering the final privacy answers. Publish the updated account-deletion and privacy pages when the permanent deletion endpoint is deployed. [Firebase Analytics data collection settings](https://firebase.google.com/docs/analytics/ios/configure-data-collection)
