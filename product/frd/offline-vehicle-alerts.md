# Offline vehicle alerts

The product owner approved this order on 9 December 2026. The release applies to a Personal account's owned, active vehicles. The app uses locally saved records and the existing Notifications screen.

## 1. Monthly vehicle recap

- Add one recap per account and device to **Recent alerts** for the most recently closed local calendar month when at least one owned vehicle has an expense or dated odometer reading in that month.
- Show logged spending by vehicle and currency. Use the expense ledger once, including its linked refuel and service expenses. Show the latest dated odometer reading in the month when available. Label it with its date.
- Open the recap from the alert. Calculate the details from current local records so late entries and corrections appear. Skip empty months and suppress duplicate alerts for the same account and month.
- **Settings → Reminders → Monthly recap on phone** defaults to off. When enabled, schedule one generic phone alert at 9:00 a.m. local time on the first day of the next month if the current month has activity. The lock-screen copy has no spending totals.

## 2. Estimated next refuel

- Use the last four consecutive full liquid refuel logs for the same fuel type. Each log needs a positive amount and a dated, increasing odometer. Accept gaps of 2 to 60 calendar days when the longest gap is at most twice the shortest. Treat these thresholds as initial release rules.
- Estimate the next fill-up from the median gap. Alert at 9:00 a.m. local time one day before the estimated date. Send one alert for the latest fill-up. Skip an estimate more than seven calendar days past its expected date.
- A newer fill-up clears the previous reminder and starts a new evaluation. A partial fill or a record with insufficient data leaves the vehicle without an active estimate.
- Show the vehicle and estimated refill date in the notification details. The phone alert opens **Add refuel** for that vehicle. Fuel level and remaining range require different data. **Estimated refuel on phone** defaults to on and follows device permission.

## 3. Update odometer

- Show one prompt per vehicle and reading date after 30 days without a dated odometer reading, when an enabled mileage-based maintenance item still needs a future reading. Include fuel, charge, and service readings, including standalone odometer entries.
- Show the vehicle and reminder date in the notification details. The phone alert opens **Add odometer reading** for that vehicle. A new reading clears the previous prompt. **Odometer updates on phone** defaults to on and follows device permission.

## Delivery and scope

The dashboard bell includes unread alerts. Estimated refuel and odometer prompts appear in **Needs attention** while actionable. Reading or dismissing the alert affects **Recent alerts**. The source record determines when the item stops needing attention.

Keep preferences and alert state on the device. Reschedule alarms after local data, preferences, or account scope changes. Cancel obsolete alarms when a vehicle leaves scope. Opening the app offline still computes eligible alerts and the recap. System notification settings control phone banners and lock-screen presentation.

Manual refuel scheduling, recurring vehicle payments, and trip reminders are outside this release.

## Acceptance checks

- Cross a month boundary offline. Confirm one recap, a single count of linked expenses, currency separation, and dated odometer details.
- Confirm recap phone schedules require opt-in. Disable the preference and confirm the phone alarm is cancelled.
- Replay consistent and inconsistent fill-up histories. Confirm new or edited logs replace obsolete alarms. Confirm the notification row shows the vehicle and estimated refill date while preserving the selected vehicle.
- Save a fresh odometer reading. Confirm it clears the stale prompt and phone alarm.
- Check that account switches and Fleet access exclude Personal vehicle alerts. Confirm the scheduler preserves maintenance and document alarms.

## Implementation design

Use typed local alert candidates derived from the approved source records. Persist alert status and phone delivery by stable source key. The notification screen displays candidates and recorded events through the existing feed, and the app's reminder controller owns phone scheduling. The recap screen reads the same local data after navigation. A feed computed entirely on demand would lose read state and delivery history when source records changed.
