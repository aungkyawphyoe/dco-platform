# External ERP expense API

Draft for product review · 7 December 2026 · [Implementation plan](external-erp-api-plan.md)

## Purpose and users

A fleet's central finance team needs to reconcile operating costs in its ERP. Its integration reads recorded expenses across the organization, groups them by vehicle and currency, and updates its reporting copy when a cost changes. Accounting approval, journal posting, and changes to DCO records are outside v1.

## Data available to the ERP

The unit of export is one recorded expense. Two fuel purchases and one repair produce three expenses. A work-order estimate enters the feed only if and when DCO records an actual expense. For a repair estimated at 200,000 MMK and recorded at 185,000 MMK, finance receives one expense for 185,000 MMK.

| Data | v1 requirement |
|---|---|
| Expense ID | Stable across corrections. The ERP uses the ID to replace its copy. |
| Incurred date and category | Supply the business date and recorded category for reconciliation. A late edit can change either value. |
| Amount and currency | Send the exact decimal amount as a string. Send the recorded currency code, or JSON null when unknown. Finance can reconcile the row and exclude it from currency totals until corrected. |
| Vehicle | Include a stable vehicle ID and a recognizable label. Use the ID for ERP asset mapping. |
| Source | Include the source type and ID when known, such as a fuel log or service record. For a standalone expense, allow an empty source. Source references explain an expense and add no second charge. |
| Change information | Distinguish an inserted or corrected expense from a deletion. Return the affected ID for either operation. |

Standalone vehicle and driver directories, fuel and work-order details, inspections, incidents, trips, routes, and agreements are deferred until a customer identifies a workflow and the fields it needs. Driver contact details, receipt files, free-text operational notes, and buyer data stay outside the expense response.

## Ownership and access

A named connection belongs to one fleet organization and can read that organization's attributable expenses across branches. Organization attribution follows the expense's ownership evidence. Current vehicle membership alone is insufficient. Omit historical rows whose organization cannot be established.

The supported handover is a showroom sale to a personal buyer. The showroom retains access to its attributable repair expenses after sale. Subsequent personal expenses stay private. Retiring a vehicle preserves its financial history. A vehicle retirement or handover alone generates no expense deletion.

## Import and ongoing reconciliation

1. The ERP starts a historical import. By default it can read all available attributable expense history. It may choose an inclusive incurred-date lower bound for the initial import.
2. The ERP reads each page and saves its progress after committing the data. Retrying a page must yield the same financial result.
3. After the last page, the ERP polls with a cursor for subsequent changes, including those committed during the import. A backdated expense or correction must be discoverable.
4. The ERP replaces an expense by ID after a correction. On deletion, it removes that ID from its reporting copy. It can safely ignore a deletion for an ID it never imported.

## Connection administration

A fleet admin creates a named connection for each external system in the authenticated fleet portal. Each key permits only expense reads. The ERP sends the key in the X-API-Key header over HTTPS and stores it server-side. All external operations use GET. The external key grants no portal administration rights.

DCO shows a new key's secret once. The admin can inspect its identifier, expiry, and last use. For planned rotation, the admin issues a replacement for the same connection, checks its first successful use, and retires the old key within a bounded overlap. For a compromise, the admin can revoke access immediately. Other connections keep working. Rotation preserves the connection's sync position.

## Acceptance examples

| Given | Expected result |
|---|---|
| Two organizations and a driver with personal spending | Each ERP sees only its organization's attributable rows during both historical import and polling. |
| A fuel log creates an expense and its amount later changes | The ERP sees one cost, then an update under the same expense ID. |
| A legacy repair has a recorded amount and unknown currency | The row imports with null currency. A later currency correction updates that row. |
| An expense changes during pagination and the ERP retries after a crash | After replay, its copy agrees with the organization's eligible expenses. |
| A showroom hands over a vehicle | The showroom can still reconcile its pre-sale expense. Buyer activity never appears in its feed. |
| Two ERPs have separate keys | Revoking one blocks its next request. The other can continue from its cursor. |

## Design references

MM Deli documents a one-time key display and an external request header. Fleetio distinguishes vehicle expenses from fuel and service details. Geotab documents how a consumer checkpoints a change feed. Samsara scopes credentials issued for direct integrations. [MM Deli external API](https://mmdeliapp.com/docs/integrations/external-api) · [Fleetio expense entries](https://developer.fleetio.com/docs/api/expense-entries) · [Geotab data feed](https://developers.geotab.com/myGeotab/guides/dataFeed/index.html) · [Samsara authentication](https://developers.samsara.com/docs/authentication)
