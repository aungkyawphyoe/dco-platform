# Audit Log requirements

Both portal interactions are approved. The [implementation plan](audit-log-plan.md) lists delivery and verification steps.

## Who can see what

**Admin needs an Audit Log.** A system admin needs to answer who changed account access, suspended an organization, published prices, or adjusted a subscription. Those actions can affect customers without involving a vehicle.

| Viewer | Visible changes | Example |
| --- | --- | --- |
| System admin with the Admin audience and `admin` role | Platform actions only | An admin suspended North Fleet |
| Active `org_admin` with access to the selected organization | That organization's business activity only | A mechanic advanced a repair |
| Manager, mechanic, driver, personal owner | No general Audit Log access | Their authorized item histories keep their existing rules |

Use the [account and membership roles](user-organization-relationship.md) separately. A fleet admin can have the account role `owner`. Show the role used for the change. Recheck the viewer's current permission on every request.

**Confirmed scope.** Capture successful changes across portals, mobile, and integrations. Show their source and link related changes. Exclude personal garage activity, views, downloads, sign-ins, rejected requests, and failed writes. Record the business effect of an approved submission when it takes effect. A review decision is a separate change.

### Coverage at launch

Cover all fleet business changes. Use the [glossary](glossary.md), [portal guide catalog](fleet-portal-user-guides.md), and [fleet workflows](fleet-operations-staging.md) to check the inventory. The examples below do not limit coverage.

| Area | Items to trace |
| --- | --- |
| Access and configuration | Members, roles, drivers, assignments, workshops, settings, templates, and integration connections |
| Vehicles and operations | Vehicle profiles, imports, transfers, trips, routes, inspections, submissions, reviews, and incidents |
| Maintenance and costs | Work orders, service records, parts, maintenance plans, fuel logs, expenses, warranties, agreements, and documents |

Keep fuel logs distinct from expenses. Record trip creation, edits, and completion. Exclude individual GPS points. For an import, link each changed item to the batch. Exclude rejected rows.

**Organization status changes** create two entries in the same transaction. Admin retains the staff username and authorized details. Fleet sees only the time, organization, **System admin**, and status transition. After reactivation, the fleet can see both suspension and reactivation. Give the fleet entry its own ID. Omit staff IDs, reasons, internal links, and shared identifiers from the fleet response. Never duplicate other platform actions into Fleet by default.

**Earlier history** belongs in the new screens when the action and scope can be verified. Require an exact historical organization match for Fleet. Use a reviewed mapping per legacy action and show **Not recorded** for missing evidence. Exclude ambiguous events from both feeds. Preserve the original records. Show the earliest verified date and explain that earlier coverage varies by action.

## What an entry shows

One row represents one committed change to one business item. A save that changes three fields produces one row. A batch that changes three items produces three linked rows. The following examples use fictional data.

| Time · UTC | Username | Role | Vehicle and plate | Action | Item | Source | Detail |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 30 Dec 2026 09:42:18 | min.htet | Mechanic | Van 07 · 7A-1234 | Updated | Work order WO-42 | Fleet Portal | Status changed from Reported to In progress |
| 30 Dec 2026 09:39:02 | thida | Driver | Van 07 · 7A-1234 | Created | Incident IN-18 | Mobile | Breakdown reported |
| 30 Dec 2026 09:30:41 | may.admin | System admin | N/A | Suspended | Organization North Fleet | Admin | Status changed from Active to Suspended |

The first two rows belong to Fleet. The last belongs to Admin. Show organization or account context in the Admin item column. Hide the vehicle column in Admin when no result involves a vehicle.

| Field | API type | Display rule |
| --- | --- | --- |
| Event | `id: string`, `at: ISO 8601 UTC string` | Serialize the database bigint as text. Sort by server time then ID, newest first. Label the displayed time zone. |
| Scope | `scope: platform or fleet`, `orgId: UUID or null` | Require the event-time organization for fleet rows. A platform target organization grants no fleet access. |
| Actor | `kind: user, integration or system`, `id: string or null`, `username: string or null`, `role: string or null` | Save the acting username and effective role at the time. Show the connection or service label for automated work. Keep the affected user in Item. |
| Vehicle | Nullable object with UUID, name, and license plate | Save the event-time name and plate. For a plate edit show the previous plate in the sheet. Keep history with the original organization after transfer. |
| Action | Stable action code and localized verb | Use a specific verb such as Assigned, Approved, Archived, or Revoked when available. |
| Item | Type, stable ID, and readable label | Identify the target even after deletion. Use a short ID if no business number exists. |
| Source | Admin, Fleet Portal, Mobile, Workshop, Integration, System, or Unknown | Derive from trusted request or job context. Display Unknown as **Not recorded**. |
| Detail | Safe summary string | State the most useful change. Show the remaining field count when space is limited. |

Use **N/A** when a field does not apply, **Not recorded** for missing evidence, and **Hidden** for a protected value. Never fill historical gaps with today's membership or vehicle details.

## Right-side detail sheet

Select a row or press Enter to open the sheet from the right. Keep the list, filters, and scroll position in place. On narrow screens the sheet can occupy the full width. Contain focus, support Escape and **Close**, and return focus to the selected row.

For WO-42, show the actor, role, source, vehicle, item, and exact server timestamp above the changes.

| Field | Before | After |
| --- | --- | --- |
| Status | Reported | In progress |

Show changed fields only. For creation show initial values. For deletion show the last permitted values. Distinguish a cleared value from an unknown value. Keep currency codes and units with amounts and distances.

Show event ID, authorized item ID, a safe reason when available, and the original occurrence time if a mobile device supplied it. Label device time separately from server time. Display up to 50 related changes in time order. Prioritize changes from the same operation, then the most recent related entries. Include prior and later edits to the same item within the same scope. Link IN-18 to WO-42 only if a stored incident relationship proves the connection. A shared vehicle or close timestamp is insufficient.

Use a shared operation ID for changes from one command. Keep explicit business links for later follow-ups. Apply the same visibility rules to every linked row. Never reveal the count or identifiers of hidden events.

## Finding changes

Load the newest 50 entries on open. Offer date range, username, action, item type, and source filters. Fleet also supports vehicle name and plate search. Admin supports target account and organization search. Use server-side filters and a cursor based on time and ID.

**Refresh** keeps filters and returns to the newest page. Show the last successful load time. Do not poll, subscribe, or refresh on window focus. On a network failure keep the previous results and offer **Retry**. Clear cached results immediately on lost access or organization change. Distinguish an empty history from no filter matches.

## Backend evidence and proposed changes

Graphify indexed commit `06ecf517`. The baseline checkout at `e67c5890` matches the indexed [audit schema](../backend/src/db/schema.ts) and [work-order writer](../backend/src/modules/fleet.ts).

- The existing table stores a bigint ID, required actor UUID, action text, JSONB detail, and a timestamp with time zone. The column named `admin_user_id` also holds fleet actors. It cannot establish the actor's role.
- [Admin](../backend/src/modules/admin.ts) can record only an organization ID for an update. [Work orders](../backend/src/modules/fleet.ts) can include both snapshots. [Incident history](../backend/src/modules/fleet-incidents.ts) already uses an organization and incident ID. Preserve these readers.
- [Organization sync](../backend/src/modules/organization-sync.ts) accepts operation IDs. Record each applied change once across retries. Skip unchanged saves. Treat the [sync feed](glossary.md) as replication data. It cannot establish who made each change.
- The [ERP module](../backend/src/modules/erp.ts) exposes external reads. Key rotation is a portal action. An ERP fetch creates no business event. Attribute an actual integration write to its authenticated connection.
- [Subscriptions](subscription-management.md) can contain payment references and receipt links. Allowlist fields by action before storage and again before display. Exclude secrets, tokens, reset codes, raw payloads, attachments, private notes, payment references, and precise locations. Record password resets as actions only.

Use read-only list and detail routes under `/admin/audit-events` and `/organizations/:id/audit-events`. Enforce scope in the database query. Match typed identifiers exactly. Never search arbitrary JSON for a tenant ID. Keep events append-only through the application. Preserve all existing and new entries until a separate retention policy is approved. A date filter does not delete data.
