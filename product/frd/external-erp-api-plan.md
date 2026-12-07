# Implementation plan for the external ERP expense API

Draft for engineering review · 7 December 2026 · [Functional requirements](external-erp-api.md)

The first release serves an organization-wide, read-only finance integration. Deployment and production-volume verification are pending.

## 1. Trace expense ownership and amounts

Trace manual, fuel, service, and trip-related expense writes, corrections, and deletions to the stored expense. Inventory the source types actually emitted. Reconcile the results with the portal's itemized export for the same fleet and date range. Compare by expense ID and currency, including rows excluded from the portal total. Verify decimal precision from database to JSON. Export the stored currency code. The existing currency migration already assigned MMK to older rows, so the API cannot distinguish those assignments from explicitly entered MMK.

Inspect retained ownership periods, historical vehicle labels, and deletion records before designing the backfill. Exercise the showroom handover and retired vehicle cases. Record which legacy rows lack ownership evidence and omit them. The existing CSV conveys revisions and deletions in a filtered snapshot. Its date ordering cannot establish a durable checkpoint for concurrent writes. [Ownership migration](../../backend/drizzle/0050_analytics_ownership.sql) · [Existing CSV handler](../../backend/src/modules/fleet-analytics.ts) · [Derived expense uniqueness](../../backend/drizzle/0018_derived_expenses.sql)

## 2. Review the wire contract

Describe the following public GET operations in the [OpenAPI contract](../../architecture/openapi.yaml). Append the external paths to the configured API base, which includes `/v1`.

| Proposed operation | Input | Response |
|---|---|---|
| GET /v1/external/expenses | Optional initial incurred_from and bounded limit, then an opaque page cursor | Expense rows at a consistent snapshot. Return a next-page cursor or, on the final page, the starting change cursor. An empty snapshot also returns a change cursor. |
| GET /v1/external/expenses/changes | Change cursor and bounded limit | Ordered upsert and delete events and a resumable next cursor. An upsert carries the complete expense. A delete carries its ID. |

Example expense payload (illustrative values):

```json
{
  "id": "c406f663-6d87-47f8-b99a-20bb41972713",
  "incurred_on": "2026-12-01",
  "category": "maintenance",
  "amount": "185000.00",
  "currency": "MMK",
  "vehicle": {"id": "a75bc012-c9da-46e2-bef3-1096a198d999", "label": "Truck 07"},
  "source": {"type": "service_record", "id": "0685134c-707a-47b3-9acf-a260fa96bb29"}
}
```

Date semantics: the optional date bounds the snapshot only. Polling then delivers every subsequent attributable change, including backdated corrections. An ERP maintaining a date-limited report reapplies its date rule to each full upsert. Show this case in the integration guide.

Document invalid keys (401), invalid cursors (400), expired cursors (410), invalid input (422), and throttling (429 with Retry-After). Every v1 key has the same fixed expense-read scope. Provide a complete example covering an empty poll, a retried page, a deletion, and recovery. Confirm public category values, source values, decimal scale, and legacy label fallback against real fixtures in step 1.

## 3. Build a consistent snapshot and change feed

Use the expense as the financial source of truth. Project an exportable expense version or deletion marker in the same transaction as the underlying change. Partition by organization and order changes by committed position. One candidate is a per-organization counter protected by a row lock until commit. An ordinary sequence allocated before commit can let a slower transaction fall behind an issued cursor.

Retain enough versions to read every snapshot page as of its opening position. Page in stable expense-ID order and start the change feed immediately after that position. Include the organization, connection, snapshot position, pagination state, and applicable filter in validated opaque cursors. Bind them to the connection ID so rotation preserves progress. Verify authorization on every request.

Install change capture and seed eligible current expenses in one transaction under the same write lock. Reconcile counts and per-currency totals before enabling credentials. Define snapshot and change retention, storage cost, and expiry responses. On expiry, the ERP should stage a fresh snapshot, replace the corresponding imported dataset, and resume polling. This removes stale rows whose deletions aged out.

## 4. Implement credentials and the admin workflow

Use the [fleet portal UX plan](external-erp-api-ux.md) for connection management, one-time key display, and the in-portal API reference.

Store connection ownership and scope separately from key versions. Generate high-entropy secrets and store only a verifier, a lookup identifier, and lifecycle metadata. Serve the secret once over TLS with caching disabled. Redact the key header and issuance response from application, proxy, audit, and error logs.

Use the existing fleet portal session and organization admin authorization for creation, rotation, and revocation. Display the connection name, key identifier, expiry, last use, and revocation state. Enforce the rotation deadline server-side. Revoking an entire connection invalidates every key version, including both keys during overlap.

Authenticate the external request before reading finance data. Resolve its organization and scope from the credential and check organization activation. Apply organization restrictions in database reads for both feed operations. Enforce bounded pages, per-connection quotas, and abuse limits for invalid credentials. Reuse the shared limiter where suitable. Audit credential management actions and record request ID, connection ID, response status, and latency. [Rate limiting in the backend](../../docs/public-api-rate-limits.md)

## 5. Verify and release

- Exercise backfill while another transaction inserts, corrects, or deletes an expense. Interrupt the ERP between committing a page and saving its cursor. Confirm that replay converges and no committed change disappears.
- Test two organizations, personal expenses, showroom handover, retirement, null currency, and a correction across the initial date boundary. Compare both event replay and a fresh snapshot to the eligible source rows.
- Test foreign and altered cursors, external write attempts, revoked and expired keys, concurrent rotation, inactive organizations, excessive polling, and redaction on error paths. Verify that a replacement key resumes an existing cursor.
- Set the key expiry policy, maximum overlap, cursor retention, page limit, and request budget using expected fleet volume and measured backfill load. Publish these values with the contract.
- Pilot with one central finance connection. Have the ERP operator complete an import, replay a correction and deletion, and rotate a key. Compare itemized IDs and per-currency totals with the fleet's reporting data before wider rollout.
- If discrepancies appear, pause external access for the affected connection, retain the change history for diagnosis, and reconcile before resuming or issuing a fresh snapshot.


## Local implementation and pilot gates

The local implementation uses a transactional write lock on the expense table for the initial seed. Schedule the migration against measured production data volume before pilot access. The pilot defaults are 90-day keys, up to 24 hours of rotation overlap, seven-day cursors, 200 rows per page, and 120 requests per minute per connection.

The change table currently retains versions without automatic pruning. Confirm storage growth and snapshot query cost on representative fleet history before wider rollout. Any pruning implementation must retain the newest version at or before the earliest supported snapshot position for each expense.
