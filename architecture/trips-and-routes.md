# Trips and Routes technical design

**Status** · Planned design. The [Trips FRD](../product/frd/trips.md) and [Fleet Routes FRD](../product/frd/fleet-routes.md) define product behavior. This design describes planned contracts. The existing [OpenAPI reference](openapi.yaml) documents the implemented API.

## Implemented contracts

Migration `0053_trip_log.sql` adds completed trips and the organization change trigger. The mobile app stores the active trip locally in Drift schema 32. Finishing a trip writes the completed snapshot and outbox operation in the same local transaction. **Log past trip** uses the same completion contract.

- Personal and Fleet sync accept a `trip` upsert. The record routes create completed trips only. On the server, completion checks ownership, locks the vehicle, rejects overlaps, and updates mileage in the same transaction. The overlap check serializes by vehicle and driver. Fleet conflicts follow Submission Review.
- Drivers can pull their own accepted trips for currently assigned vehicles. Fleet Admins and Managers read the organization ledger through `GET /v1/organizations/:id/trips`. Platform Admins see the completed count on organization detail.
- The first slice returns the current vehicle mileage through the existing sync feed. It leaves trip edits, expense links, GPS batches, route runs, and route analytics to later phases.

## Record ownership

Use one trip domain module and shared mobile screens. Personal and Fleet repositories use their existing authenticated API and sync contexts. A dispatch-first design would require a route assignment for personal and ad hoc fleet trips. An independent trip record lets both log mileage and lets the dispatch module own scheduling, stops, and handoffs.

Drivvo documents manual odometer start and finish for both personal and fleet use. Routific caches a dispatched route after a driver opens it and syncs progress later. Samsara models a route as an assigned sequence of stops with planned and actual events. AutoX uses the manual log on its own and connects dispatch only when a trip follows a published route. [Drivvo route FAQ](https://www.drivvo.com/en-US/faq/) · [Routific driver app](https://help.routific.com/en/articles/16-using-the-routific-mobile-app) · [Samsara routing guide](https://developers.samsara.com/docs/routing-guide)

| Record | Fields and responsibility |
| --- | --- |
| `Trip` | Client-generated ID, vehicle ID, author and driver IDs, Personal or organization context, ownership period, optional Fleet assignment reference, optional route run ID, destination, purpose, billable state, start and end timestamps, start and end odometer, reading unit, lifecycle state, and revision. |
| `TripExpenseLink` | Trip ID and one typed source reference to a fuel log or direct expense. Store actor and link revision. Enforce one active trip link per source. Keep receipt and amount on the source transaction. |
| `TripTrackBatch` | Trip ID, stable batch ID, and timestamped points with accuracy metadata. Record completeness and GPS distance separately from trip mileage. Pilot only. |
| `RouteTemplate` | Organization, name, revision, ordered stops with stable IDs, expected distance in km, optional estimated duration, optional energy budget and currency, and archive state. |
| `RouteRun` | Organization and ownership period, template ID and revision, copied stops and expected values, scheduled start, vehicle, driver assignment, and dispatch state. One run has one or more trip segments. |
| `RouteStopEvent` | Stable operation ID, run and stop IDs, status, event time, server receipt time, actor, and optional reason. Accepted events determine current stop state. |

Keep operational timestamps in UTC. Capture the chosen timezone for entry and use the organization reporting timezone for Fleet report date filters. Store the odometer reading unit with each trip. Normalize analytical distance to km and convert display values to the user's unit. Convert to the vehicle's current mileage unit at the update boundary. If a unit changed after prefill, validate against the unit confirmed by the driver and convert under the same lock as the vehicle update.

## Commands and state

| Command | Commit behavior |
| --- | --- |
| `startTrip(context, tripId, operationId, input)` | Check eligibility, record start and assignment evidence, and return the active trip and revision. Reusing a trip or operation ID with changed input returns a conflict. |
| `finishTrip(context, tripId, operationId, expectedRevision, input)` | Check eligibility and revision, validate times and readings, and commit completion and the mileage update together. Replaying the operation returns the recorded result. |
| `logPastTrip(context, tripId, operationId, input)` | Validate both readings, both times, and overlap, then commit a completed trip and mileage in one transaction. |
| `cancelTrip` and `correctTrip` | Cancel an active trip or audit a correction to a completed trip, including a void. Use revision-bound operations. Preserve attribution, history, and the vehicle's highest accepted mileage. Recalculate eligible distance and spend after an accepted correction. |
| `linkTripExpense` and `unlinkTripExpense` | Check permission on both records and enforce vehicle, ownership period, and source uniqueness. Reconcile links through source corrections, deletion, and cancellation. |
| `publishRouteRun` and `recordStopEvent` | Bind publication to the reviewed template revision. Persist the published plan and assignment. Apply idempotent stop events to the addressed run revision and retain stale events for review where eligible. |

Trip lifecycle is `active`, `completed`, `cancelled`, or `voided`. Pending, review, and rejection belong to the submission. Only server acceptance changes accepted trip state. Bind operation IDs to the authenticated context, entity, and request content.

Use an atomic maximum update against the vehicle's current reading. Check all mileage writers for stale read-then-write updates. The monotonic guarantee requires compatible concurrency semantics in fuel, service, vehicle edit, and sync writers as well as Trips. Notify existing maintenance consumers after commit. For an accepted historical correction, keep the vehicle's maximum and recalculate trip projections from the corrected record.

## Offline queue and review

- Persist the local trip and its outbox operation in one Drift transaction. Restore pending state by account and organization after restart. Sync start before finish and wait for both source records before accepting an expense link. Retry through the existing outbox and preserve each operation ID.
- Fleet operations use the existing assignment manifest, revision checks, and Submission Review pattern. Verify the assignment and ownership period on push. Client timestamps describe the trip and cannot grant access. For an eligible historical assignee, preserve late work in review and allow ordinary access to the submission outcome only. Recheck all relevant rules at approval. A completed transfer prevents late writes from affecting the current owner's history or mileage.
- The proposed overlap policy allows one active trip per driver and one active trip per vehicle within a scope. Flag overlapping completed Fleet records for review. Serialize server checks across concurrent writers for the same driver or vehicle. Offline devices can create local records before the server checks overlap. Preserve the conflicting submission and show its outcome. Personal conflicts stay in the owner's queue for correction or discard.
- Scope Personal reads and changes to the owner account and the correct ownership period. A vehicle share does not grant trip access. For Fleet, apply the trip read policy separately from broad assigned-vehicle record feeds. Purge ordinary cached records when access ends, subject to existing submission retention.

## GPS capture and retention

Use a separate track upload and fetch contract. The normal trip feed carries the GPS distance and coverage state. Breadcrumb batches are resumable and deduplicated by trip and batch ID. Keep GPS points and coordinates out of generic vehicle change feeds, analytics exports, and application logs. Label incomplete tracks when gaps, permission changes, or missing batches affect coverage. The device pilot must validate both mobile platforms under background use, permission revocation, restart, and intermittent connectivity. Define the fleet consent policy, viewer roles, retention, and deletion before enabling server uploads. See the [Trips pilot scope](../product/frd/trips.md#optional-gps-pilot).

## Reporting inputs and projections

Resolve a fuel log to its existing accounting representation. When an organization expense mirrors a fuel or charging log, include the expense amount once. Direct expenses resolve to themselves. Existing expense corrections and deletions drive projection updates. Recorded spend never reclassifies a fuel purchase as fuel consumed on that drive.

Use accepted odometer trip distance for trip and route reporting. Compute energy allocation only against compatible, covered measurement intervals. Preserve original currency and use configured fleet reporting currency for eligible totals. Treat inadequate coverage as missing data. Add planned-versus-actual trip metrics alongside the existing [fleet analytics measures](fleet-analytics.md#measurements), which use dated service and fuel readings. Keep the existing fleet-wide measurements until the trip report's coverage is established.

## Delivery and verification

| Stage | Deliverable and gate |
| --- | --- |
| Manual Trip Log | Apply additive schema changes, wire scoped API and outbox operations, then release shared mobile screens and the Fleet Portal list with its User Guide. Verify stale odometers, concurrent existing writers, multi-device replay, account switching, revocation, transfer, and expense reconciliation. |
| GPS pilot | Add local recording and batch sync behind pilot controls. Verify capture and access on real devices. Approve retention and Fleet visibility before server capture. |
| Fleet Routes | Add versioned templates, publication, cached stop lists, in-app assignment delivery, linked inspections, and handoffs. Verify stale publication, idempotent offline stop events, and reassignment while offline. |
| Route analytics | Deliver recorded spend and planned-versus-actual distance. Reconcile totals against existing records before exposing cost allocation or alerts. |

Deploy compatible backend changes before enabling clients that send new operations. Older clients must retain access to supported entities and existing vehicle mileage synchronization. Add implemented HTTP contracts to OpenAPI during delivery. Ship the relevant Fleet Portal User Guides with each portal feature.
