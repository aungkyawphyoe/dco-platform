# Trips

**Status** · Implemented locally. The [Fleet Routes FRD](fleet-routes.md) builds on Trip Log. The [technical design](../../architecture/trips-and-routes.md) defines sync and delivery.

## Implementation checkpoint

Personal and Fleet mobile accounts can log trips offline, attach existing records, start refuel, charge, or expense entry with a trip link, correct accepted trips, and void them with a reason. Active trips stay on the device where they started. Pending Fleet conflicts use Submission Review. Fleet Admins and Managers can inspect spend and GPS coverage. Fleet Admins can correct or void accepted trips from the portal.

GPS recording is opt-in and gated independently of manual trips. The server accepts GPS uploads with `TRIP_GPS_ENABLED=on`. The Android or iOS build exposes the control with `--dart-define=DCO_TRIP_GPS=true`. Physical-device acceptance remains pending.

The first redesign increment adds the full-screen form, a single Add trip entry point, editable timestamps, and a distance preview. Both endpoints have separate date and time controls. The form also supports origin, driver, reason, notes, and an estimated energy cost from compatible vehicle logs. Saved Places remains planned across Trips, Fuel, and Maintenance.

## Outcome

An owner can keep a mileage log for an owned vehicle. A fleet driver can record trips for assigned vehicles, and authorized Fleet Portal staff can review completed trips, distance, purpose, and linked spend. The core workflow works offline with confirmed odometer readings. An opt-in GPS pilot adds breadcrumbs when enabled.

## Access

| User | First-release access |
| --- | --- |
| Personal owner | Record and review trips for their owned vehicles on all Personal plans. |
| Personal vehicle sharee | Existing vehicle access carries no trip access. |
| Fleet driver | Record trips for an eligible assigned vehicle. The first slice limits trip detail to the author while the assignment is active. |
| Fleet Admin and Fleet Manager | Review trips for their organization in the Fleet Portal, within the relevant ownership period. |
| Fleet Mechanic and other users | The first release grants no trip access. |

The API enforces entitlement, role, account context, assignment, and ownership period. Drivers and Personal owners use separate account contexts. Transferring a vehicle preserves authorized prior-owner history and begins a separate trip history for the recipient.

### Access and GPS policy

- **Personal plan eligibility.** The first slice includes manual trip logging on every Personal plan, including Free. A pilot may restrict availability during rollout. If paid access is chosen, define the downgrade behavior for existing trip history before release.
- **Other drivers' trip details.** The first slice gives Fleet drivers access to their own trip details for currently assigned vehicles. Fleet Admins and Managers can review their organization's trips. Fleet Admins and Managers can see the organization ledger and GPS coverage, while the author can open the track.
- **GPS access and retention.** Only the author can open or remove a raw track while authorized for the trip. Fleet staff can see distance and coverage. Raw points expire after 30 days. Removing a track clears its points and summary. Voiding a trip clears its GPS data and expense links.

## Record and complete a trip

1. Open **Add trip** from the mobile Trip Log to use the full-screen form. Preselect the active vehicle if eligible. Keep **Start trip** on a dispatched route.
2. Confirm the departure date, time, and odometer. Enter the destination and choose a purpose. Use Personal or Business for Personal trips and Delivery, Client Visit, Inter-branch, or Other for Fleet trips. Record billable status separately for Fleet.
3. Select **Start trip** to save an active trip on the device. Restore it when the app reopens. Offer **End trip** and **Cancel Trip**. Cancellation leaves vehicle mileage and existing expenses intact.
4. Select **End trip** to confirm the arrival, date, time, and final odometer. Show the distance when both readings are valid. Save locally and show the sync status.
5. To enter a completed trip, open **Add trip**. Enter the actual departure and arrival times and both readings, then select **Save completed trip**.

Arrival must follow departure. The final reading must be at least the starting reading. Completed trips use the same ownership, overlap, and mileage rules regardless of when the driver enters them.

An accepted trip completion can advance the current vehicle mileage and affect mileage-based maintenance reminders through the existing reminder flow. A lower ending reading can still describe a valid past trip. It leaves the current vehicle mileage at the higher reading. Cancelling a trip or correcting its historical distance never lowers the current reading.

## Saved Places

**Status** · Planned for the Trips redesign.

- On mobile, open **Places** from **Features** in the hamburger menu. In the Fleet Portal, open **Places** from the **Trips** page.
- The Places screen lists saved places by name and lets authorized users search, add, rename, and archive them. A name is required. An address is optional and can be entered as text.
- Personal places belong to the Personal account. Fleet places belong to the organization. Fleet Admins and Managers manage the Fleet list. Users with access to a logging form can select places from the active account's list.
- Use the same Places picker for trip departure and arrival, [refuel and charge logs](fuel.md#saved-places), and [completed maintenance visits](maintenance.md#saved-places). Allow typed departure and arrival locations. A place is optional on a fuel log or maintenance visit.
- Save the selected place and its name with the record. Renaming a place updates the picker. Archiving a place removes it from the picker. Historical records keep the name recorded at the time.
- Schedule map display, pin selection, and offline map prompts for a later phase.

### Saved Places acceptance

- A Personal user can add a place through the mobile menu and select it in a trip, fuel log, and maintenance visit. An authorized Fleet user can add an organization place from Fleet Portal Trips and select it in the corresponding logging forms.
- Switching accounts switches the picker list. A renamed or archived place keeps its original name on historical records.

## History and corrections

- Mobile history shows the vehicle, dates, purpose, distance, linked expenses, and sync outcome for trips the user can read.
- The Fleet Portal **Trips** view lists completed trips and supports date, vehicle, driver, purpose, and billable filters. The in-page User Guide describes the filters, detail, and spend coverage. Fleet review for conflicting submissions uses the existing Submission Review workflow.
- The owner or driver may correct permitted fields on a trip they authored, subject to revision and ownership rules. Fleet corrections follow admin locking and review rules. An authorized correction can void a completed trip and exclude it from trip totals. Keep its recorded author and audit history. Account deletion continues to follow account policy.
- Show **Pending sync**, **Needs review**, and **Rejected** as submission outcomes. A driver who loses assignment access can see the outcome of their own pending submission without regaining access to vehicle history. Personal conflicts stay in the owner's local queue with the server reason and a way to revise or discard the submission. Pending and rejected entries contribute no fleet distance, trip spend, or accepted mileage changes.

## Link an expense

Open the existing **Refuel**, **Charge**, or expense form from a trip. Prefill the trip reference and allow the user to clear it. Allow an explicit link to an eligible record after the trip ends. Fuel and charging link to the original fuel log. Tolls and parking link to the existing expense. Receipts stay on those records.

An expense can appear on at most one trip at a time. The trip and expense must belong to the same vehicle and ownership period. The user needs access to both records. Dates alone cannot determine a link because existing records may contain only a calendar date. Removing a link leaves the transaction intact. Cancelling or voiding a trip stops its links from contributing trip spend and frees the sources for explicit relinking.

## Optional GPS pilot

With permission, the app records breadcrumbs while the driver has an active trip. The app stores points locally and uploads them in batches after reconnecting. Show when background recording is active. Stop capture when the trip ends or is cancelled, the driver signs out, or the system revokes permission. A gap can leave the GPS distance incomplete. The trip still uses confirmed odometer mileage. Show GPS distance as its own measurement and use a planned distance only when the trip has a published plan. If the operating system stops recording, reopen the active trip and resume GPS explicitly. The app reports interrupted coverage.

## Acceptance

- An owner and a Fleet driver can each start and end a trip in airplane mode with an eligible cached vehicle. Closing and reopening the app restores the active trip and its account context.
- Replaying start and finish operations creates one trip. A trip from 100 to 108 km synced after a 110 km fuel reading keeps its 8 km distance and leaves the vehicle at 110 km.
- An accepted newer ending reading refreshes mileage-based reminder calculations. A revoked assignment or overlapping offline Fleet trip enters review before live records change.
- A toll and a linked fuel purchase appear once each in trip spend. Pending links and deleted source records are excluded. The recorded receipts and existing accounting totals remain available through their existing features.
- A sharee, a different account on the same device, and a transferee cannot read the previous account's trip data. A driver whose assignment ends can see their submission outcome within the applicable account policy.
- Denying location permission, losing the signal, or syncing only part of a track leaves the odometer trip usable. GPS completeness is visible in the pilot.
