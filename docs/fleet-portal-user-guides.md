# Fleet Portal User Guides

Every new user-facing Fleet Portal feature must ship with a User Guide beside its primary heading. Update an existing guide in the same change whenever its workflow, control labels, or permissions change.

## Current coverage

| Portal section | Guided pages |
| --- | --- |
| Overview | Dashboard, Analytics |
| Fleet | Vehicles, Maintenance Catalog, Work Orders, Incidents, Agreements, Inspections, Driver Assignments, Trips, Routes |
| Submissions | Submission Review |
| Configuration | Members, Workshops, Warranty Templates, Organization Settings |
| Data | Reports, Transferred, Audit Log |

## How the guides work

The [English guide catalog](../fleet-portal/src/i18n/dictionaries/en.json) holds the content keyed by feature. Each guide has an overview, one or more tasks with ordered steps, and an optional note.

The [shared guide components](../fleet-portal/src/components/guides/fleet-guide-header.tsx) render the info button and dialog. `FleetGuideHeader` adds the button to the shared `PageHeader` through its `titleAccessory` prop. `FleetGuideButton` is available for custom headings such as Analytics. The guide uses the portal's native dialog component for focus containment and keyboard dismissal. It restores focus to the info button when closed. Guide content is bundled with the portal.

## Add or update a guide

1. Add a key under `guides` in both the English and [Burmese catalogs](../fleet-portal/src/i18n/dictionaries/my.json) and describe what the feature helps the reader do.
2. Add task headings and numbered steps. Use the exact labels on screen. Mention a role or prerequisite before a step that depends on it, and tell the reader what to check after important actions.
3. Use `FleetGuideHeader` in place of `PageHeader` and pass the guide key. If the feature uses a custom heading, place `FleetGuideButton` immediately beside its `h1` and pass the same title.

For a standard page header, use this pattern.

```tsx
import { FleetGuideHeader } from "@/components/guides/fleet-guide-header";

<FleetGuideHeader guide="workOrders" title="Work Orders" />
```

## Acceptance checks

- The info button sits beside the feature title and has a feature-specific accessible name.
- The guide explains the purpose and primary tasks. The steps match the current controls and role permissions.
- The dialog opens from the keyboard. Longer instructions scroll on a narrow screen.
- Close and Escape dismiss the dialog and return focus to the info button.
