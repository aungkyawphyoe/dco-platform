# Fleet portal UX plan for ERP integrations

Design proposal for review · 7 December 2026

A fleet admin has two jobs here. Before issuing a key, they need to know exactly which records finance will receive. During rotation, they need to know whether the ERP has started using the replacement. Design the page around those two decisions. [Expense API requirements](external-erp-api.md) · [Implementation plan](external-erp-api-plan.md)

## Entry and permissions

Add **ERP integrations** to the existing Fleet Settings page. Link to a dedicated workspace at the proposed route `/settings/integrations`. Keep Settings selected in the sidebar. Give the workspace a back link to Settings and a **User guide** beside the heading. The guide covers storing a key on the ERP server, importing expenses, rotating keys, and recovering after a lost secret.

Open **Connections** by default. Give **API reference** its own linkable view so an admin can return directly to the field definitions. Both views should work before the fleet creates its first key.

| Viewer | Proposed access |
|---|---|
| Fleet admin | Read the reference and manage connections belonging to the active organization. |
| Fleet manager with Settings access | Read the reference and synthetic examples. Hide the connection list, key identifiers, and management actions. Open the reference directly. |
| Other fleet roles | Keep this Settings entry hidden and enforce the same restrictions on direct routes and data requests. |
| ERP operator outside DCO | The admin can copy a setup example with a placeholder credential. Portal sign-in is unnecessary for using a provisioned key from the ERP server. |

Manager access to the reference is a design proposal. Admin-only credential management is part of the agreed product scope.

## Layout choice

Considered two arrangements inside the existing portal shell.

```text
A. Connections and reference side by side
Connections                  Expense API
Finance ERP   Manage         GET /.../expenses
Warehouse     Manage         Fields | Example
```

```text
B. Separate views in one workspace (selected)
Settings
ERP integrations                                  User guide
Connections    API reference

Connections                                      Create connection
System             Status      Last key use         Expires    Action
Finance ERP        Active      7 Dec, 09:42 MMT     15 Dec     Manage
Warehouse          Active      Never used           20 Dec     Manage
```

Layout A helps initial setup but squeezes key status and expiry into the same width as a request example. Choose B. Give the handoff between the old and replacement keys the full width of the detail view. The reference can use that width to pair a fleet expense with its JSON representation.

Use the shared ASCII Garage tokens in both themes. The light palette uses canvas #F7F7F5, panel #EEEEEA, row surface #FFFFFF, ink #000000, caption #555550, and primary action #FFA31A. Apply the existing danger and warning tokens to revocation and expiry. Use Barlow 24/30 semibold for the heading, IBM Plex Sans 16/24 for instructions and 14/20 for table text, and IBM Plex Mono for request paths, identifiers, and JSON. Left-align labels and data. Keep explanatory paragraphs within 72 characters per line. Reserve the strongest action color for the next step in the current view. [Portal theme](../../fleet-portal/src/app/globals.css) · [Fleet portal conventions](../../fleet-portal/AGENTS.md)

## Create a connection

1. In the shared empty state, show **No ERP connections** with **Create connection** and **View API reference**. With existing connections, place Create connection above the table.
2. Open a shared modal titled **Create connection**. Ask for **System name** with the example “Finance ERP”. Show the active fleet, effective expiry, and the fixed access summary: “Can read recorded fleet expenses across all branches, including vehicle IDs and labels.” Link to the field list. The primary action is **Generate API key**.
3. On success, change the modal heading to **Save your API key**. Show the secret once in a selectable field with **Copy key**. Display “Save this key in your ERP server’s secret store before closing.” Show **Done** and return focus to the new connection. A failed clipboard write leaves the value selectable with instructions for manual copy.
4. The new connection shows **Never used** until its first successful authenticated call. Link to the initial import example. If the secret was lost or the browser closed, offer **Replace key** from connection details.

Keep the one-time secret in transient dialog state. Clear it on close, navigation, or organization switch. Exclude it from URLs, browser storage, cached queries, telemetry, and copyable setup examples. Disable duplicate submission while issuance is pending. If the outcome is uncertain after a timeout, refresh connection metadata before offering another issuance.

## Manage, rotate, and revoke

**Manage** opens connection details with the system name, fleet, access summary, and one row per relevant key version. Show the public key identifier, creation time, expiry, and last successful use for each version. Label timestamps with the portal timezone and give exact dates for deadlines. Last key use indicates that DCO accepted a request. Only the ERP can confirm it imported the data.

```text
Finance ERP                                          Revoke connection
Expense access across all branches

Key                  Last successful use       Valid until
Replacement  …K82F   Today, 09:42 MMT           7 Mar, 10:00 MMT
Previous     …A41D   Today, 09:35 MMT           8 Dec, 10:00 MMT

Replacement key used at 09:42 MMT.                Retire previous key
```

- **Replace key** shows the overlap deadline before issuance. Reveal the replacement once using the same save dialog. Keep both version rows visible. While overlap is active, offer actions for the existing versions and prevent a second overlapping rotation.
- **Retire previous key** identifies the old key by suffix and confirms the effect on ERP requests still using it. If the replacement has never been used, state that explicitly before confirmation. The old key expires automatically at the displayed deadline. Rotation keeps the ERP cursor valid.
- **Revoke connection** names the system and explains that all its keys stop working immediately. Use **Cancel** and **Revoke connection** in the confirmation. Show **Revoked** after the server confirms and keep the metadata readable. Other ERP connections continue independently.
- **Expired** details explain that requests have stopped and offer a replacement for an eligible connection. A revoked connection requires a new connection. Refresh metadata after every action. If a second admin has already changed the state, show the current state before offering another action.

## Show the available API and data

Show only operations available in the active release. Read the operation names, paths, example shape, and allowed parameters from the published contract. The paths below are proposals pending the API review. The reference uses synthetic examples throughout and works without a credential.

```text
Connections    API reference

Recorded expenses
Initial import       GET /v1/external/expenses
Subsequent changes   GET /v1/external/expenses/changes

Example fleet expense              Returned fields
Truck 07 · repair                  vehicle.id       Stable asset reference
185,000 MMK                        amount           "185000.00"
1 Dec 2026                         currency         "MMK"

Request    Response                                      Copy example
```

| Reference section | What the ERP operator needs |
|---|---|
| Access and request | Display the environment's public base URL, GET method, and X-API-Key header. Copy a server-side request example using a secret variable placeholder. |
| Initial import | Explain the optional incurred-date lower bound, page cursor, empty snapshot, and final change cursor. Show a full response envelope alongside the request. |
| Expense fields | List each field's path, type, meaning, nullability, and example. Cover expense ID, incurred date, category, exact decimal amount, nullable currency, vehicle ID and label, and nullable source reference. Show a manual expense with an empty source and a repair with unknown currency. |
| Subsequent changes | Show one correction under the original expense ID and one deletion by ID. Explain when to save the cursor and how a backdated correction reaches the ERP. |
| Recovery | Show the published status codes, when to retry, how to respect Retry-After, and when to restart the historical import. Display actual page limits and retention once published. |

Show the access boundary beside the examples: organization-attributed recorded expenses across all branches. The two GET operations form the entire v1 catalog. A source reference identifies a fuel log or service record and implies no permission to open that record. Keep real fleet data on its existing authorized reporting screens.

## Responsive behavior and acceptance

On narrow screens, stack each connection's name, status, last use, expiry, and Manage action in that order. Stack the reference example above its field definitions. Confine horizontal scrolling to code samples. Dialogs must allow selecting a long key and reaching Done at 320 CSS pixels and at 200% zoom. Use visible focus, named buttons, text status labels, and keyboard-operable navigation. Announce copy results and errors without announcing the secret. Respect reduced motion and verify contrast in both themes.

Review the implementation with these tasks:

- Starting with no connections, an admin identifies the data scope, generates one key, saves it, and finds the first request example.
- With two systems connected, the admin identifies which key the ERP last used and retires the intended version. Revocation names the affected system even during rotation.
- A manager opens the field list from Settings. Direct links to credential details and credential requests deny access. Switching organizations clears prior data.
- A slow request shows loading feedback. A failed list request offers Retry. Only a successful empty response shows the first-connection prompt.
- An ERP operator can tell from the reference how to map a vehicle, handle null currency, resume an import, and apply a deletion.
- Keyboard and narrow-screen reviews cover creation, clipboard failure, expiry, rotation, revocation, and returning focus. Verify the one-time secret disappears after navigation and never appears in examples or activity metadata.
