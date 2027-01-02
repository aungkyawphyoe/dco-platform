# Receipt scanning for AutoX

Drivers tap **+** beside the current tab bar, scan an English fuel receipt, review **Fuel type**, **Amount**, and **Cost**, then save a refuel log with the receipt attached. If recognition fails, drivers choose a log type and complete the ordinary form with the same attachment. This plan supersedes the earlier form-first proposal. [Production scope](../product/production-scope.md) still lists OCR as deferred.

## Release order

| Change | Depends on | Scope | Review |
| --- | --- | --- | --- |
| R1 | Trunk | Offline English fuel recognition trial | Technical |
| R2 | Trunk | Expense support for PDFs and existing vehicle documents | Technical |
| R3 | R2 | Tab bar action, local draft, and manual routing to all three forms | Product |
| R4 | R1 and R3 | Fuel suggestions, review, duplicate check, and release | Product |

R1 and R2 are independent. Prioritize R1 to validate fuel scanning early. Keep the new entry point behind a flag until R4. R1 also tests service and expense suggestions. Manual routing remains available for both. R1 does not change forms or save records.

## Driver flow

1. **Open Add.** Keep the four destinations and selected label in the [floating tab bar](../mobile/lib/core/widgets/custom_floating_nav_bar.dart). Place a separate round **+** button immediately to its right, aligned with the bar as in the reference. Use AutoX theme colors and the accessible name **Add**. Tapping it opens Camera, Gallery, PDF, and Documents directly in the action sheet. The sheet shows the active vehicle and receipt sharing notice. Dismissing it preserves the current tab and scroll position. Keep existing manual actions.
2. **Choose the source.** Offer **Camera**, **Gallery**, **PDF**, and **Documents**. Use the active vehicle and account or organization. If no vehicle is selected, choose one first. Offer only authorized documents on that vehicle. Explain who can see the saved attachment. A cloud-only document needs a download before offline scanning.
3. **Prepare the receipt.** Allow crop and rotation, with a skip option. For a PDF, let the driver choose a page to scan and retain the entire PDF. Run OCR on the picked photo or its latest lossless crop or rotation. Compress that same image using the standard attachment settings before duplicate checks and saving. Editing an existing image creates a new attachment and leaves the source document intact. A readable file remains attachable even if OCR fails.
4. **Read and review.** Run on-device English OCR. Prioritize the three fuel fields below and show available supporting fields with a pinned, zoomable receipt. Mark uncertain values **Check**. Allow corrections and **Choose log type** at any time. If nothing usable is recognized, skip the empty review and go straight to the chooser. Treat Burmese-only, handwritten, or unfamiliar layouts as manual entries when unsupported.
5. **Check for duplicates.** Warn on an existing vehicle document link or identical file fingerprint within the authorized vehicle scope. Offer **View existing** and **Continue anyway**. A new photo of the same paper can evade this check. Do not infer duplicates from cost alone. Run the check before leaving review, or before saving the manual form when review was skipped.
6. **Save a local draft and identify the log.** The first save is a private, temporary checkpoint. It preserves the attachment, reviewed values, and vehicle context. It creates no log, expense, upload, or sync operation. Label the action **Continue**. A reliable fuel match opens **Refuel** with the reviewed values. Otherwise show **Refuel**, **Service**, and **Expense**, subject to vehicle eligibility and write access. Always allow changing the destination. Preserve the attachment across changes. Pass fuel fields only to Refuel.
7. **Complete the existing form and save locally.** Show the same receipt already attached. Use normal required fields and validation. Confirm any extracted date and mileage before applying them. Keep the usual date default and manual mileage entry when missing. Service and Expense use ordinary manual entry. The final **Save** creates one source record with its attachment and queues normal sync. Reconnect to upload. No separate scanner-created expense.

## Recognition rules

| Field | Meaning | When uncertain |
| --- | --- | --- |
| Fuel type | Match printed grade or product to one eligible liquid fuel catalog ID. | Ask the driver to select a type. Never create a new catalog entry. |
| Amount | Fuel volume in the selected type's L or gal unit. | Leave blank or flag conflicting units. Never copy a monetary amount or assume a conversion. |
| Cost | Final amount paid for fuel. | Flag competing totals, cash tendered, change, or mixed purchases. Never substitute a unit price. |

For example, a slip showing **Diesel**, **20.00 L**, **2,850/L**, and **Total 57,000** should suggest Diesel, 20.00, and 57,000. If Diesel matches multiple catalog entries, require a choice. A total alone is insufficient to identify Refuel. A proposed routing rule requires a clear fuel product and a compatible volume, or an explicit driver choice. Test it against non-fuel slips before enabling automatic routing.

Use the [configured currency](../product/frd/multi-currency.md) in the existing form. The driver corrects the numeric cost. Do not extract, infer, convert, or store receipt currency. Keep normal input precision and validation. Ask for correction if separators are ambiguous. Extract numeric dates and day-month-year dates with abbreviated English months, labelled mileage and units, merchant, tax, unit price, and priced rows when available. Suggest service for workshop jobs and expense categories for recognizable purchases. Send conflicting evidence to manual review. Exclude charging, cloud OCR, and Burmese recognition. Keep the interface localized in English and Burmese.

## Ownership and integration

Choose one local draft shared between the [app shell](../mobile/lib/core/router/app_shell.dart) and [existing form routes](../mobile/lib/core/router/app_router.dart). A form-first design would require drivers to identify the log before capture. A server inbox would require connectivity before review. Neither fits this flow.

- **Media** stages a managed file or references an existing vehicle document. Reuse [draft cleanup](../mobile/lib/core/media/draft_attachment_files.dart), image compression, file validation, and [storage limits](../product/frd/documents.md). Strip photo location metadata. Keep PDFs unchanged. Remove temporary OCR images and text after use.
- **Recognition** accepts a page and returns positioned text locally. The [parser](../mobile/lib/features/receipts/domain/receipt_parser.dart) returns a typed ReceiptDraft with decimal strings, record suggestions and field-level review reasons. Keep source text transient. No new OCR API or permanent receipt-detail schema.
- **Draft** owns a stable ID, scope, vehicle, attachment reference, and reviewed fuel values. Store privately on device. Resume only in the same scope. Discard on confirmed cancellation. Never delete an existing document on discard. Recheck access at handoff and save. Consume the draft with the successful local write so retries cannot create a second record.
- **Forms** own final edits and validation. [Refuel](../mobile/lib/features/fuel/presentation/screens/fuel_log_form_screen.dart) and [Service](../mobile/lib/features/maintenance/presentation/screens/register_service_screen.dart) already save [document attachments](../mobile/lib/features/documents/presentation/widgets/log_attachments.dart) transactionally. Preserve their current reminder, mileage, and linked-expense behavior. Keep failed uploads local with visible retry or quota status.
- **Expense** currently accepts a [direct photo](../mobile/lib/features/expenses/presentation/screens/expense_form_screen.dart). [OpenAPI](../architecture/openapi.yaml) and the [owner API](../backend/src/modules/owner.ts) restrict document links to service and fuel. Extend links to independent expenses so PDFs and existing documents survive manual routing without duplication or conversion. Keep legacy photos readable. Never upload one file through both paths. Unlinking keeps the document. Authorized file deletion preserves the log and totals.

## Acceptance checklist

Proposed performance gates are targets, not measurements. Measure trunk first with the same fixtures and devices. Review R3 and R4 before merge in both languages, both themes, Personal and Driver contexts, and narrow layouts.

### R1. Validate English fuel receipts

- [x] Add native OCR adapters, a shared scanner and parser, and isolated tests.
- [ ] Use [bundled Latin recognition](https://developers.google.com/ml-kit/vision/text-recognition/v2/android) on Android and Apple Vision on iOS. This avoids the extra iOS resource bundle required by the [Flutter plugin](https://pub.dev/packages/google_mlkit_text_recognition). Check clean offline launch on physical devices.
- [x] Unit test grade aliases, multiple matches, decimal separators, quantity versus price, tender versus cost, incomplete scans, service jobs, and expense categories.
- [ ] Live test redacted English POS receipts from different stations, faded photos, and PDFs. Track correct, incorrect, and missing suggestions per field. Include non-fuel slips as negative examples. Fail on any unflagged wrong cost or amount, or automatic routing of a negative example. No Burmese accuracy target.
- [ ] Compare pick-to-preview on trunk with pick-to-suggestions in profile builds. Fail above 3 seconds added at p95 for one page.

### R2. Preserve expense attachments

- [ ] Start from trunk. Update architecture/openapi.yaml, backend database schema and migration, owner API, serializers, personal and organization sync, mobile document links, repositories, and viewers.
- [ ] Support one linked receipt on an independent expense. Preserve old direct photos. Guard in-flight legacy uploads against deleted or replaced receipts as the document path does in [sync_engine.dart](../mobile/lib/core/sync/sync_engine.dart).
- [ ] Unit test cross-vehicle denial, replacement during upload, old clients, and quota accounting.
- [ ] Live test linking a PDF to an expense offline, reconnecting, and reopening on a second device. Verify one billed file. Delete the file and confirm the expense remains.
- [ ] Compare document-list p95 with trunk on identical records. Fail above 10% regression.

### R3. Add capture and manual routing

- [ ] Wait for R2. Update app_shell.dart, custom_floating_nav_bar.dart, app_router.dart, draft storage, attachment controls, the three creation forms, localization, and docs/app-shell.md.
- [ ] Implement the separate Add action, four sources, preview controls, local checkpoint, and manual chooser behind the release flag.
- [ ] Unit test cancellation, permission denial, account changes, interrupted capture, and draft recovery after restart.
- [ ] Live test each source with every eligible destination and OCR unavailable. Require no second file pick, no premature sync, and one final record. Check no tab clipping or overlap at large text sizes.
- [ ] Measure tab switching in Flutter DevTools against trunk. Fail if slow frames increase by more than 5 percentage points.

### R4. Enable fuel scanning

- [ ] Wait for R1 and R3. Update receipt review, duplicate lookup, fuel form handoff, localization, tests, and product scope.
- [ ] Connect OCR, review of fuel and supporting fields, duplicate warning, and destination selection. Keep manual fallback available throughout.
- [ ] Unit test partial results, manual overrides, repeat taps, unsupported vehicle types, and late OCR responses.
- [ ] Live test an offline refuel with a corrected cost. Restart after Continue. Confirm there is no ledger entry yet. Enter mileage, save, reconnect, and verify one log and one attachment on another device. Repeat with an unreadable receipt routed to Service and Expense.
- [ ] Compare median time to a correct saved refuel with manual entry plus attachment on the same English POS set. Fail if scanning takes as long or longer.

## Running the R1 trial

Run these commands from `mobile/` after resolving dependencies. Run the last command once per device with airplane mode enabled after installation.

```sh
flutter test test/features/receipts
dart analyze lib/features/receipts test/features/receipts integration_test/receipt_ocr_test.dart
flutter test integration_test/receipt_ocr_test.dart -d <device-id>
```

The [scanner](../mobile/lib/features/receipts/data/receipt_scanner.dart) takes an upright local image path and the current fuel catalog. It groups fragments by row before parsing. The device test renders a synthetic fuel slip. Text fixtures cover additional layouts and fallback cases. Neither establishes accuracy on real receipts. Capture, PDF rasterization, review UI, persistence, and sync belong to later changes.

### R1 results

The iPhone 16 simulator on iOS 18 passed the generated-image test with Apple Vision. The test checked classification, catalog ID, volume, cost, date, unit price, odometer, tax, and merchant. The Android debug APK built and contained the Latin OCR model. Android image recognition remains unverified because the installed emulator lacked its system image. The receipt suite passed all 14 tests, including manual fallback after a 15-second timeout. Static analysis passed for the receipt code and tests.

The remaining gates are real POS samples, physical-device offline checks, Android runtime validation, and timing against manual entry. The supporting fields and service and expense suggestions remain transient. No record schema changes are part of R1.
