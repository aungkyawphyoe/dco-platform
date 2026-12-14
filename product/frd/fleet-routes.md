# Fleet Routes

**Status** · Implemented locally for Fleet Portal and the Driver app. See the manual [Trip Log](trips.md) for trip records and GPS rollout controls. The [technical design](../../architecture/trips-and-routes.md) defines the records, write rules, and delivery order.

## Outcome

A dispatcher can publish a recurring route as a dated assignment. Drivers can work through cached stops without a connection. Fleet staff can compare a completed route with the plan that the driver received.

## Access and templates

The access model lets a Fleet Admin or Fleet Manager manage templates, publish a route, and review runs and variances through the Fleet Portal. An assigned driver can read their published route and submit stop progress within their assignment. The backend checks organization, driver assignment, vehicle, and ownership period on every operation.

A template stores a name, ordered stops, and expected distance. A stop has a stable identifier and a display label. A template can include address or location details, expected duration, and an estimated fuel or charging budget with a currency. Archiving a template removes it from new assignments and preserves prior runs.

The portal accepts WGS84 latitude and longitude pairs, one per line. Each leg ends at a numbered stop and the last stop is the destination. Enter intermediate bends explicitly. Preview the line before publication. A draft may omit the path entirely. New assignments require 2–4,096 points. Existing stops-only assignments remain usable and are labeled accordingly.

Both clients draw the saved coordinates directly. Neither client contacts a map or routing provider. The driver can zoom and inspect the coordinate list offline after sync. The preview does not request GPS permission or provide turn-by-turn navigation.

## Publish and execute a route

The Fleet Portal opens **Routes** on **Route templates**. Open **Published runs** to review assignments, stop progress, and the cost report. Create or edit a template, publish a run, choose a new driver, and set a report date range in dialogs.

1. Select a template, eligible vehicle, driver, and scheduled start in the organization's timezone. Review the ordered stops and expected values. Publish a dated route run that copies the plan and records its template revision.
2. Show the route in the driver's in-app assignments. After the app downloads the route and its assignment, show the saved path and stops offline. An in-page **Routes** User Guide explains publishing, reassignment, and stop progress in the Fleet Portal.
3. Offer the existing pre-trip inspection alongside the route. An inspection remains a separate record and follows its own connectivity and permission rules. The driver starts a trip from the route to record the odometer and attach execution to the plan.
4. Let the driver mark a stop **Arrived**, **Completed**, or **Skipped**, with the event time. Require a reason for **Skipped**. A driver may complete a pending stop directly if arrival was missed. Preserve the published stop order for comparison even if work happens in another order.
5. Finish the run after the final trip segment is complete and each stop is completed or skipped. A completed trip segment alone does not finish a run with unfinished stops.

Before a run starts, a manager can reassign or cancel it. The app updates cached access after reconnecting. If incompatible offline progress arrives, preserve the submission for review. During a handoff, the outgoing driver ends their trip segment and the incoming driver starts a new segment. Both segments reference the same run. A manager authorizes the handoff before the incoming driver acts. Preserve completed stops, original actor attribution, and the published plan. Assignments and variance alerts appear in the app and portal. Drivers download each assignment before working offline.

## Spend and variance

Show recorded spend from accepted linked transactions. Show eligible totals in the fleet reporting currency. Keep other currencies visible on the underlying records. Mark coverage as incomplete when expenses or distance are missing. A zero total requires a complete measured set with zero spend.

Calculate distance variance as accepted odometer trip distance minus expected distance from the published snapshot. For multiple trip segments, sum verified, non-overlapping segment distances. Show the percentage only when expected distance is positive. Show the source of the measured distance. Route completion with missing segment distance leaves variance unavailable.

Report estimated operating cost separately from spend. Estimate energy cost only for measured distance covered by suitable fuel or charging data. Add directly linked tolls and parking once. Suppress unreliable rates when cost coverage, currency, or distance is insufficient. Calculate fleet-level cost per distance from total eligible cost divided by total eligible distance.

Show one portal alert per completed run and metric when verified distance or estimated energy exceeds its template threshold. Recompute after accepted corrections. Templates default to 15% for distance and 20% for energy. Leaving a threshold blank disables that alert. Energy variance requires a comparable quantity baseline and credible coverage. A budget is a money value. A purchase amount alone cannot establish consumption variance.

## Acceptance

- Editing or archiving a template leaves each published run's path, expected distance and stop order intact.
- A driver opens a route online, records stop progress offline, then reconnects. The portal shows each accepted event once with the correct actor and event time.
- Reassignment during an offline session preserves eligible conflicting work for review. A handoff keeps completed stops and attributes distance to the driver who recorded each segment.
- A skipped stop shows its reason. A route run with unfinished stops remains open even if its last trip segment ended.
- A run planned for 100 km with two accepted segments totaling 112 km reports 12 km and 12% over plan. A gap in verified segment distance suppresses variance.
- The portal shows the distinction between recorded spend and estimated cost. Repeated submits, linked fuel expense mirrors, and cross-currency records do not inflate the total.
