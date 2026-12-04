# Trips

**Status** · Initial manual logging implemented locally. The first slice uses all Personal plans and author-only Fleet driver access as working defaults. The [Fleet Routes FRD](fleet-routes.md) builds on this feature. The [technical design](../../architecture/trips-and-routes.md) defines sync and delivery.

## Implementation checkpoint

The mobile Trip Log opens from dashboard Quick Actions. It supports offline start, end, cancellation of an active local trip, past trip entry, and history. A trip syncs as a completed record. Personal owners and Fleet drivers use their matching outboxes. Fleet Admins and Managers can filter the portal ledger. Fleet Admins can review late or overlapping submissions. The platform Admin sees a completed trip count for the organization.

An active trip stays on the device where it started. Cancelling that trip discards the local draft. Rejected local submissions can be discarded and logged again. Accepted-trip editing and voids, explicit expense links, and the GPS pilot are planned follow-up work. The product requirements below describe the intended full Trip Log.

## Outcome

An owner can keep a mileage log for an owned vehicle. A fleet driver can record trips for assigned vehicles, and authorized Fleet Portal staff can review completed trips, distance, purpose, and linked spend. The core workflow works offline with confirmed odometer readings. A later pilot adds optional GPS breadcrumbs.

## Access

| User | First-release access |
| --- | --- |
| Personal owner | Record and review trips for their owned vehicles on all Personal plans. |
| Personal vehicle sharee | Existing vehicle access carries no trip access. |
| Fleet driver | Record trips for an eligible assigned vehicle. The first slice limits trip detail to the author while the assignment is active. |
| Fleet Admin and Fleet Manager | Review trips for their organization in the Fleet Portal, within the relevant ownership period. |
| Fleet Mechanic and other users | The first release grants no trip access. |

The API enforces entitlement, role, account context, assignment, and ownership period. Drivers and Personal owners use separate account contexts. Transferring a vehicle preserves authorized prior-owner history and begins a separate trip history for the recipient.

### Working defaults and pilot decisions

- **Personal plan eligibility.** The first slice includes manual trip logging on every Personal plan, including Free. A pilot may restrict availability during rollout. If paid access is chosen, define the downgrade behavior for existing trip history before release.
- **Other drivers' trip details.** The first slice gives Fleet drivers access to their own trip details for currently assigned vehicles. Fleet Admins and Managers can review their organization's trips. Review this boundary explicitly because the existing Driver product grants broader access to assigned-vehicle costs and history.
- **GPS access and retention.** Before the pilot, decide who can read raw tracks, how long AutoX keeps them, and how a user can remove a track. The manual Trip Log does not depend on these decisions.

## Record and complete a trip

1. Open **Start Trip** from the mobile dashboard. Preselect the active vehicle if it is eligible. Offer a picker when multiple eligible vehicles are available.
2. Confirm the prefilled last known odometer, with its unit. Show when the prefill came from local data. Enter a destination or route name and choose a purpose. Use Personal or Business for owner trips and Delivery, Client Visit, Inter-branch, or Other for Fleet trips. Record billable status separately for Fleet. Allow an unset billable status until the driver classifies it. Ship the mobile flow in English and Burmese and use the app's existing unit preferences.
3. Save the active trip on the device. Restore it when the app reopens. Provide **End Trip** and **Cancel Trip**. Cancellation records the outcome and leaves the vehicle mileage and existing expenses intact.
4. Confirm the ending odometer and show the distance. The ending reading must be at least the starting reading. Save the trip locally and display its sync status. Show the server outcome when connectivity returns.

**Log Past Trip** records a missed trip with both odometer readings, start and end times, and the same destination and purpose. The end time must follow the start time. Past trip entry uses the same ownership, overlap, and mileage rules as the live flow.

An accepted trip completion can advance the current vehicle mileage and affect mileage-based maintenance reminders through the existing reminder flow. A lower ending reading can still describe a valid past trip. It leaves the current vehicle mileage at the higher reading. Cancelling a trip or correcting its historical distance never lowers the current reading.

## History and corrections

- Mobile history shows the vehicle, dates, purpose, distance, linked expenses, and sync outcome for trips the user can read.
- The Fleet Portal **Trips** view lists completed trips and supports date, vehicle, driver, purpose, and billable filters. The in-page User Guide describes the filters, detail, and spend coverage. Fleet review for conflicting submissions uses the existing Submission Review workflow.
- The owner or driver may correct permitted fields on a trip they authored, subject to revision and ownership rules. Fleet corrections follow admin locking and review rules. An authorized correction can void a completed trip and exclude it from trip totals. Keep its recorded author and audit history. Account deletion continues to follow account policy.
- Show **Pending sync**, **Needs review**, and **Rejected** as submission outcomes. A driver who loses assignment access can see the outcome of their own pending submission without regaining access to vehicle history. Personal conflicts stay in the owner's local queue with the server reason and a way to revise or discard the submission. Pending and rejected entries contribute no fleet distance, trip spend, or accepted mileage changes.

## Link an expense

Open the existing **Refuel**, **Charge**, or expense form from a trip. Prefill the trip reference and allow the user to clear it. Allow an explicit link to an eligible record after the trip ends. Fuel and charging link to the original fuel log. Tolls and parking link to the existing expense. Receipts stay on those records.

An expense can appear on at most one trip at a time. The trip and expense must belong to the same vehicle and ownership period. The user needs access to both records. Dates alone cannot determine a link because existing records may contain only a calendar date. Removing a link leaves the transaction intact. Cancelling or voiding a trip stops its links from contributing trip spend and frees the sources for explicit relinking.

## Optional GPS pilot

With permission, the app records breadcrumbs while the driver has an active trip. The app stores points locally and uploads them in batches after reconnecting. Show when background recording is active. Stop capture when the trip ends or is cancelled, the driver signs out, or the system revokes permission. A gap can leave the GPS distance incomplete. The trip still uses confirmed odometer mileage. Show GPS distance as its own measurement and use a planned distance only when the trip has a published plan. The pilot requires an agreed access and retention policy before storing GPS data on the server.

## Acceptance

- An owner and a Fleet driver can each start and end a trip in airplane mode with an eligible cached vehicle. Closing and reopening the app restores the active trip and its account context.
- Replaying start and finish operations creates one trip. A trip from 100 to 108 km synced after a 110 km fuel reading keeps its 8 km distance and leaves the vehicle at 110 km.
- An accepted newer ending reading refreshes mileage-based reminder calculations. A revoked assignment or overlapping offline Fleet trip enters review before live records change.
- A toll and a linked fuel purchase appear once each in trip spend. Pending links and deleted source records are excluded. The recorded receipts and existing accounting totals remain available through their existing features.
- A sharee, a different account on the same device, and a transferee cannot read the previous account's trip data. A driver whose assignment ends can see their submission outcome within the applicable account policy.
- Denying location permission, losing the signal, or syncing only part of a track leaves the odometer trip usable. GPS completeness is visible in the pilot.
