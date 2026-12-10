# Release AutoX on the App Store

Google Play production baseline is 1.1.0 (11). The iOS release targets iPhone and iPad. Track acceptance in the [App Store release FRD](../product/frd/app-store-release.md).

## Developer account and signing

1. Confirm the Apple team owns `com.dco.dcoMobile`. Enable Sign in with Apple on the App ID and Runner target. Generate or refresh the App Store distribution profile and inspect the signed entitlements.
2. Have the Account Holder complete the Paid Apps Agreement, tax, and banking setup. Create or confirm the App Store Connect app record and give the release operator access to upload and submit it.
3. Match the production Play storefront list, including Myanmar where available. Confirm the same availability for the subscription group. Choose the closest supported App Store price points to the approved paid-plan prices for each launch storefront. The app displays the store's actual price.
4. Create one auto-renewable group. Place Standard above Lite and use the same level for both periods in a tier.

| Product ID | Tier | Period |
| --- | --- | --- |
| `autox_lite_monthly` | Lite | Month |
| `autox_lite_annual` | Lite | Year |
| `autox_standard_monthly` | Standard | Month |
| `autox_standard_annual` | Standard | Year |

5. Set subscription localizations, availability, and review screenshots. Use the standard Apple license and include its link in the listing description. [Apple standard license agreement](https://www.apple.com/legal/internet-services/itunes/dev/stdeula/) Add the subscription group and all four products to the first app submission. [Apple's first IAP submission guide](https://developer.apple.com/help/app-store-connect/manage-submissions-to-app-review/submit-an-in-app-purchase/)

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
