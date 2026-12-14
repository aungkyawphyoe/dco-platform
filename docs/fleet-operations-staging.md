# Fleet Operations staging decision

Proposed 14 December 2026 against b30ab7b. This is a code review and release plan. No production data was inspected.

**Revamp the path from report to resolution. Keep the other four destinations and their existing records.** After migration the sidebar reads Work Orders, Inspections, Trips, Routes, Agreements. Incidents remains a shareable filter within Work Orders. Keep current role boundaries except for the requested manager access to checklist management.

## Confirmed decision on incident review

A collision needs bodywork and a separate electrical repair. Can the manager finish documenting the collision while both repairs remain open?

**Yes. The product owner confirmed independent sign-off on 14 December 2026**, consistent with the [existing case requirements](../product/frd/fleet-incidents.md). Put the review action inside Work Orders. Show “Reviewed · 2 open repairs” and keep both assignments visible until resolved. A report with no repair can leave the inbox with a recorded reason. Neither review creates a service record. There is one place to triage and one owner for each repair status.

Map the existing close and reopen actions to review and reopen in the shared workspace. Neither action changes linked repairs. Completing or cancelling a repair never signs off an incident. Keep closed cases with open repairs visible through the Incidents filter.

## Release slices and acceptance gates

### 1. Make Inspections independent first

**Implemented locally on 14 December 2026.** Drivers explicitly select OK or Not OK for every required item and may skip optional checks. The [Stage 1.5 baseline](database-baseline.md) includes the checklist schema. Use the fresh-instance release order in that guide. Verify the acceptance scenario below in staging before promoting the change.

At baseline the [completion handler](../backend/src/modules/fleet-operations.ts#L365) validated against the latest template and inserted a medium-urgency work order on failure. The [portal](<../fleet-portal/src/app/(fleet)/inspections/page.tsx>) offered admin-only create and delete. The API already supported editing. Driver history exists at `/drivers/my-inspections`.

- Remove the insert. Preserve failed results, item notes, identity, vehicle and timestamps. Keep existing work orders intact. Keep optional pre-trip links independent of submission.
- Give admins and managers create, edit and archive actions in the portal and API. Default existing templates to active. Offer only active templates for new runs. Snapshot the checklist when a run starts so edits and archiving cannot invalidate an in-progress submission. Retain existing submitted answers without inventing missing historical versions.
- Use Checklists first and History second. Replace the [driver failure message](../mobile/lib/l10n/app_en.arb#L1007) and [portal guidance](../fleet-portal/src/i18n/dictionaries/en.json#L1827) promising a repair. Ship neutral client copy before disabling automation. Align the [API description](../architecture/openapi.yaml#L4886), generated types and fleet requirements.

**Pass when** a driver starts a checklist, a manager changes it, and the driver submits the original with one failure. Both histories show the same result. Work order and incident counts stay unchanged, including after retry. A driver cannot edit templates or read another driver's history.

### 2. Unify intake and triage before removing navigation

Stage 2 uses one [driver form](../mobile/lib/features/fleet/presentation/screens/driver_report_issue_screen.dart) and [submission endpoint](../backend/src/modules/fleet-incidents.ts). Only driver breakdowns automatically create both an incident and a repair. Accident, damage and other event reports open a review. Wear, scheduled service and other repairs go straight to Work Orders. The manager can later create or link same-vehicle repairs. Changing a category during review never creates another record.

Apply `0001_unified_work_order_intake.sql` before the API, then release the portal and Driver App. Set `FLEET_UNIFIED_INBOX=off` on the portal to restore the separate pages. The default workspace keeps old incident URLs and repair links working. Existing mobile clients retain the old endpoints and their original routing until updated. No historical links are inferred. Legacy incidents default to medium severity and have no reconstructed original statement.

| Responsibility | Stage 2 contract |
| --- | --- |
| Driver report | One Report issue form and one retry-safe submission operation. Include submission ID, vehicle, category, severity, event time, description and optional evidence. Collect odometer for repairs. Keep original statements and event-time driver attribution. |
| Event evidence | Use existing incident ID and links for accident, breakdown, damage or other event. Ordinary defects go straight to work orders. Keep evidence access scoped to the existing roles. |
| Portal inbox | Return a server-paginated list keyed by record kind and ID. Show an unreviewed event once with its linked repairs. Deduplicate repair IDs across groups and counts. Include unlinked work orders. Keep resolved records searchable. |
| Triage | Allow correction of category, severity and details with original values retained. Track repair urgency separately. Link an existing repair or create one transactionally. Validate organization and vehicle. |
| Assignment | Permit assign, reassign and unassign without a status transition. Use active managers or mechanics within the organization. External vendor assignment is deferred by product decision. |
| Resolution | Keep reported → in progress → completed and cancellation with reason. Preserve cost, parts and exactly one service record per completed repair. Record actor, time, reason and changes for each edit, assignment, review, reopening and transition. Reject stale revisions. |

The default queue groups open reviews and unresolved repairs. The Incidents filter includes reviewed cases. Repairs shows each order once. History shows resolved groups. Search and pagination run on the server. Review and repair changes keep separate audit trails.

**Pass when** a retried breakdown produces one report, a damage report closes without financial activity, and a manager can sign off a collision with two repairs still open. Verify both repairs can be reassigned and completed independently with correct totals and a readable timeline. Test old clients, concurrent completion, cross-organization denial, driver scope and mechanic photo access after reassignment. Reconcile vehicle history, open counts and service costs before cutover.

### 3. Add exact paths to Routes and retain Trips

The [route schema](../backend/src/lib/route-plans.ts) now stores an ordered path alongside the stops and expected distance. Managers enter coordinates by leg. Both clients draw the saved line locally without external maps or routing requests.

- The final stop is the destination. Template drafts and legacy runs may contain stops alone. Publishing a new assignment requires a path. Editing the template does not affect a published revision or a driver handoff.
- Release the API before the portal so older servers cannot discard coordinates. The Driver App reads the path from the existing offline run cache. No schema migration, location permission, live rerouting or turn-by-turn navigation is involved.
- Keep [Trips](../backend/src/modules/fleet-trips.ts) as accepted driver actuals. Reuse the [existing run and revision references](../mobile/lib/features/trips/trip_repository.dart#L267) for multiple segments and handoffs. Standalone trips stay valid. Keep spend, estimates and missing coverage distinct.
- The [GPS pilot](../product/frd/trips.md) is optional and author-only for raw tracks. Managers review distance and coverage. Never substitute the planned line for missing actuals. Manager access to actual tracks or mandatory tracking requires a separate product decision.

**Pass when** two plans with identical stops but different roads display distinctly on the driver's device. Editing the template leaves a published run unchanged. A trip with GPS disabled still posts. Two accepted segments aggregate once. Verify opt-in recording on physical devices before advertising path capture.

### 4. Preserve Agreements and release safeguards

Keep Agreements in Operations with its current permissions and behavior. Smoke-test access and an existing agreement. Update localized in-page guides with each changed flow, regenerate API types after contract changes and exercise the portal, backend and mobile together in staging. Roll back new views independently while preserving submissions, links and audit history.

## Design review

Both pstack Arena proposals retained evidence and one inbox. Candidate 2 was selected for clear ownership, historical compatibility, workflow coverage and simpler rollback. Candidate 1 contributed explicit legacy-link reconciliation and the cutover sequence. Its mandatory primary order would add a second actionable record to events that need no repair. A category-only migration would also need to reproduce evidence permissions and multiple links. The cross-family judge was unavailable. Verification covered source paths and contracts only. The acceptance scenarios above remain to be run during implementation.
