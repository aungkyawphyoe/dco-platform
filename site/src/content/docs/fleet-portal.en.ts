import type { DocArticle } from "./types";

export default [
  {
    "title": "Sign in to your fleet",
    "blocks": [
      {
        "kind": "paragraph",
        "text": "Your administrator account opens the organization’s fleet workspace. The dashboard brings together today’s priorities, fleet status, and operating costs for the month. Start here at the beginning of a shift, then open the relevant record to act on it."
      },
      {
        "kind": "steps",
        "items": [
          "Open the Fleet Portal address supplied by your organization in a browser with an internet connection.",
          "Enter your fleet administrator email and password and sign in.",
          "If prompted, enter your temporary password under Current password. Enter and confirm your new password, then submit the form.",
          "Open Vehicles and check the inventory before adding your first vehicle."
        ]
      },
      {
        "kind": "paragraph",
        "text": "Use Appearance in the top bar to select light, dark, or system mode. Open User account to see your details or sign out. Under Configuration, open Org for your fleet profile and subscription or Settings for currency and cost thresholds."
      }
    ],
    "slug": "sign-in-to-your-fleet"
  },
  {
    "title": "Add a vehicle",
    "blocks": [
      {
        "kind": "paragraph",
        "text": "The vehicle record connects its drivers, inspections, service history, and costs. Its class, fuel, and lifecycle also determine which maintenance items apply. Use the plate to distinguish vehicles with similar names."
      },
      {
        "kind": "steps",
        "items": [
          "In Vehicles, search for the license plate to check whether the vehicle already exists.",
          "Click Add vehicle. Enter a recognizable name, make, model, year, and license plate. Use the vehicle’s own records to fill in its details. VIN means the 17-character vehicle identification number.",
          "Select the fuel, vehicle class, and lifecycle that match the vehicle. Enter its current odometer reading in kilometers.",
          "Click Add vehicle. Find the vehicle in the inventory and check the plate and distance."
        ]
      }
    ],
    "slug": "add-a-vehicle"
  },
  {
    "title": "Users and roles",
    "updatedOn": "2026-12-02",
    "blocks": [
      {
        "kind": "paragraph",
        "text": "Each Fleet Portal member has an organization role. The role determines where they sign in and what they can do. Choose the role that matches the person's work. AutoX sets up the initial Org Admin account when it provisions your fleet."
      },
      {
        "kind": "table",
        "heading": "Fleet roles",
        "headers": [
          "Role",
          "What they can do"
        ],
        "rows": [
          [
            "Org Admin",
            "Uses the Fleet Portal. Manages members, organization settings, fleet operations, and reporting."
          ],
          [
            "Manager",
            "Uses the Fleet Portal to manage vehicles, driver assignments, and work orders. Can view analytics and reports and update driver license details. Adding members, changing roles, and editing organization settings are reserved for the Org Admin."
          ],
          [
            "Mechanic",
            "Uses the Fleet Portal to view fleet vehicles, review maintenance history, and log service work. Vehicle creation and driver assignment are handled by an Org Admin or Manager."
          ],
          [
            "Driver",
            "Uses the AutoX mobile app in Driver mode. Can run inspections, log fuel, and report issues for assigned vehicles. Fleet Portal sign-in is restricted to the three roles above."
          ]
        ]
      },
      {
        "kind": "steps",
        "heading": "Add a member",
        "items": [
          "As Org Admin, open Members and select Add member.",
          "Enter an email address that is not already used for an AutoX account. Under Role, choose Manager, Mechanic, or Driver.",
          "Enter a temporary password or leave the field blank to generate one. Select Add member.",
          "Copy the temporary password from Member added before selecting Done. Share the sign-in email and password privately with the member. AutoX displays the password once and does not send it by email.",
          "Ask the member to sign in and change the temporary password. For a Driver, assign a vehicle in Driver Assignments so it appears in their mobile app."
        ]
      },
      {
        "kind": "note",
        "text": "To change a member’s access, open their record in Members and review Organization access. Use Reset password if an active member needs a new temporary password. Use Remove member when someone leaves the fleet. Removing a member revokes fleet access and ends any active driver assignments for that member."
      }
    ],
    "slug": "users-and-roles"
  },
  {
    "title": "Give a driver access",
    "blocks": [
      {
        "kind": "paragraph",
        "text": "A member account identifies the person signing in. Its role controls what that person can do. Choose the driver role for someone who needs the mobile workflows. Vehicle access comes from a separate assignment."
      },
      {
        "kind": "steps",
        "items": [
          "Open Members and click Add member.",
          "Enter a new email address for the driver’s dedicated organization account. Select the driver role.",
          "Enter a temporary password or leave the field blank to generate one. Click Add member.",
          "Copy the password from the Member added before clicking Done. Give the driver their sign-in email and temporary password through your organization’s private channel.",
          "Ask the driver to sign in to the mobile app and change the temporary password."
        ]
      },
      {
        "kind": "warning",
        "text": "The portal shows the temporary password once. It does not send a welcome email."
      }
    ],
    "slug": "give-a-driver-access"
  },
  {
    "title": "Assign the vehicle",
    "blocks": [
      {
        "kind": "paragraph",
        "text": "An assignment links one driver to one vehicle. A driver can have several assignments, and several drivers can share a vehicle. Ending one pair lets you change the shift roster while keeping its assignment history."
      },
      {
        "kind": "steps",
        "items": [
          "Open Driver Assignments and click Assign driver.",
          "Select the vehicle by name and plate. Select the driver, then click Assign.",
          "Check that the pair appears under Active assignments. Ask the driver to select the vehicle in their mobile garage and confirm the plate.",
          "When the assignment ends, locate that exact vehicle and driver pair and click Unassign. Check History for the end assignment."
        ]
      },
      {
        "kind": "screenshot",
        "src": "/docs/fleet-driver-assignment.webp",
        "alt": "Assign driver dialog",
        "width": 440,
        "height": 292
      },
      {
        "kind": "paragraph",
        "text": "Driver assignment."
      }
    ],
    "slug": "assign-the-vehicle"
  },
  {
    "title": "Prepare an inspection checklist",
    "blocks": [
      {
        "kind": "paragraph",
        "text": "A checklist template is a reusable set of questions. Each driver inspection creates a separate result from that checklist, so you can review checks across shifts without creating a new template each time."
      },
      {
        "kind": "steps",
        "items": [
          "Open Inspections and click New template.",
          "Enter a Template name the driver will recognize, such as “Van pre-trip check.”",
          "Enter one check per line under Checklist items. For example, put “Headlights work” and “Brake lights work” on separate lines.",
          "Click Create and find the checklist under Checklist templates. Give its name to the driver so they can select it when they start an inspection.",
          "After the driver submits the checklist, open Inspection history to check the result. For a failed inspection, open Work Orders to follow up."
        ]
      },
      {
        "kind": "screenshot",
        "src": "/docs/fleet-inspection-templates.webp",
        "alt": "Inspection history and checklist templates",
        "width": 1450,
        "height": 406
      },
      {
        "kind": "paragraph",
        "text": "Inspection Checklist."
      }
    ],
    "slug": "prepare-an-inspection-checklist"
  },
  {
    "title": "Take a repair from report to completion",
    "blocks": [
      {
        "kind": "paragraph",
        "text": "A work order tracks one repair from the initial report to the recorded cost. Drivers can report issues directly, and a failed inspection can also create an order. Read the existing order before arranging the work."
      },
      {
        "kind": "steps",
        "items": [
          "Open Work Orders. Under Reported, find the correct vehicle and read the driver’s description.",
          "Click Start work, select the person taking the job under Assign to, and click Start. Check that the order moves to In progress.",
          "After the repair, click Mark completed. Enter the completion cost in the currency shown and add resolution notes, such as the part replaced.",
          "Click Complete. Check the order under Completed."
        ]
      },
      {
        "kind": "note",
        "text": "The portal does not convert repair costs. If the invoice uses another currency, enter the equivalent in the displayed currency. You can record the original amount in the notes."
      }
    ],
    "slug": "take-a-repair-from-report-to-completion"
  },
  {
    "title": "Decide whether to accept a submitted change",
    "blocks": [
      {
        "kind": "paragraph",
        "text": "Submissions Review is where you resolve offline entries or corrections that need a decision. Comparing the proposed and current values helps you catch cases such as a mileage correction that would replace a newer reading."
      },
      {
        "kind": "steps",
        "items": [
          "Open Submissions Review. Find the pending entry and check the vehicle and submitter.",
          "Click Compare with current record. Read the proposed change alongside the saved values. For a new entry, the portal explains that there is no current record.",
          "Click Accept submission to apply a correct change. If the proposal is a deletion, check the record carefully before clicking Accept deletion. Click Reject to decline the proposal instead.",
          "Check the entry’s updated status."
        ]
      }
    ],
    "slug": "decide-whether-to-accept-a-submitted-change"
  },
  {
    "title": "Download a fleet report",
    "blocks": [
      {
        "kind": "paragraph",
        "text": "Download a report when you need a snapshot to share or analyze outside the portal. Choose the inventory for vehicle details, the cost report for spending, or the flagged list to investigate high running costs."
      },
      {
        "kind": "steps",
        "items": [
          "Open Reports and choose the report that answers your question."
        ]
      },
      {
        "kind": "table",
        "headers": [
          "To find",
          "Choose"
        ],
        "rows": [
          [
            "Vehicles in your fleet",
            "Vehicle inventory"
          ],
          [
            "Fleet costs",
            "Fleet cost report"
          ],
          [
            "Vehicles flagged for high costs",
            "Lemon flags"
          ]
        ]
      },
      {
        "kind": "steps",
        "items": [
          "Click Download beside that report.",
          "Open the downloaded CSV file (a table of values) in your spreadsheet application."
        ]
      }
    ],
    "slug": "download-a-fleet-report"
  },
  {
    "title": "Build a maintenance plan for a vehicle",
    "blocks": [
      {
        "kind": "paragraph",
        "text": "The Maintenance Catalog holds reusable service intervals. A vehicle’s Maintenance plan holds the actual items you want its driver to follow. This lets you use the same oil-change interval across similar vehicles and still leave out work that does not apply to a particular one."
      },
      {
        "kind": "steps",
        "items": [
          "Open Maintenance Catalog. Filter by vehicle class and fuel type. Find the service and check its time and distance intervals.",
          "If your fleet uses a different interval, click Copy to org on the global item. Set the interval and create the organization copy. Use Edit for an existing organization copy.",
          "Open Vehicles, find the vehicle by plate, and click View. Under the Maintenance template set, select the set for its class and click Assign.",
          "Review Items in this set. Clear the checkbox for any service you want to skip. Already in plan identifies existing items.",
          "Click Generate plan and confirm. Check the number added, then review the vehicle’s Maintenance plan. Use Service history to see completed work."
        ]
      },
      {
        "kind": "screenshot",
        "src": "/docs/fleet-maintenance-reminder.webp",
        "alt": "Create reminder dialog",
        "width": 677,
        "height": 581
      },
      {
        "kind": "screenshot",
        "src": "/docs/fleet-suggested-maintenance.webp",
        "alt": "Suggested maintenance items",
        "width": 683,
        "height": 449
      },
      {
        "kind": "paragraph",
        "text": "Generate a plan and Add Suggested Item"
      }
    ],
    "slug": "build-a-maintenance-plan-for-a-vehicle"
  },
  {
    "title": "Investigate high operating costs",
    "blocks": [
      {
        "kind": "steps",
        "items": [
          "Start on Dashboard to see this month’s operating costs. Open Analytics when you need to understand a change or compare vehicles.",
          "Choose Cost overview to see spending by category and over time. Open the underlying expense records where available to find what contributed to a total.",
          "Choose Efficiency to examine fuel and charging use. A gap in a monthly chart means the month lacks data. Choose Vehicle comparison to compare vehicles side by side.",
          "To change which vehicles count as unusually costly, open Lemon threshold under Configuration → Settings. Choose Multiplier of fleet average for a limit relative to your fleet, or enter a fixed cost per kilometer in Myanmar kyat (MMK).",
          "Click Save threshold and check the current threshold. Open Reports → Lemon flags to download the list for investigation."
        ]
      },
      {
        "kind": "note",
        "text": "A “lemon flag” identifies a vehicle that crosses the cost threshold. Check its expense and service records to understand the cause.\n\nAnalytic Dashboard"
      },
      {
        "kind": "screenshot",
        "src": "/docs/fleet-cost-analytics.webp",
        "alt": "Fleet cost analytics",
        "width": 1450,
        "height": 816
      }
    ],
    "slug": "investigate-high-operating-costs"
  },
  {
    "title": "Set up warranty coverage and check transferred vehicles",
    "blocks": [
      {
        "kind": "paragraph",
        "text": "A warranty template records the terms your organization uses when transferring a vehicle to a buyer. Approved workshops identify service partners covered by those terms."
      },
      {
        "kind": "steps",
        "items": [
          "Open Workshops and click Approve workshop. Enter the verified partner’s workshop ID, the unique identifier supplied for that partner, then click Approve. Check the approved list.",
          "Open Warranty Templates and click New template. Give the terms a recognizable name. Enter the duration in years and the mileage limit in kilometers.",
          "Enter the covered categories, exclusions, and applicable workshop IDs. Separate multiple categories or IDs with commas. Click Create and check the limits on the saved template.",
          "After a showroom vehicle transfers to a buyer, open Transfers. Use this read-only log to check the transfer and its linked warranty."
        ]
      }
    ],
    "slug": "set-up-warranty-coverage-and-check-transferred-vehicles"
  },
  {
    "slug": "review-completed-trips",
    "title": "Review completed trips",
    "updatedOn": "2026-12-04",
    "blocks": [
      {
        "kind": "paragraph",
        "text": "Fleet Admins and Managers can see completed trips after the driver’s app syncs. Distance is the difference between the two confirmed odometer readings."
      },
      {
        "kind": "steps",
        "items": [
          "Open Fleet and choose Trips.",
          "Choose any vehicle, driver, purpose, billable status, or dates and select Apply filters. Before excludes the date you enter.",
          "Read Distance for the trip mileage and the two readings. Use Previous and Next to browse results."
        ]
      },
      {
        "kind": "note",
        "text": "Fleet Admins can check flagged trip submissions in Submissions Review. The Trips list contains accepted trips."
      },
      {
        "kind": "steps",
        "items": [
          "Select a destination in Trips to review the linked transactions. Fleet Admins can save an audited correction or void a trip with a reason.",
          "Open Routes. On Route templates, choose New template and enter the stops in order and the expected distance. Choose Publish, select the vehicle and its assigned driver, and enter the start time.",
          "Open Published runs and choose View run to check stops, variance alerts, and linked spend. Estimated operating cost appears when energy measurements cover the recorded distance. Choose Compare completed runs to set a date range for the report.",
          "To hand off a started run, wait for the outgoing driver's trip to sync. Select Hand off, choose the next assigned driver, and confirm. Review conflicting offline submissions in the run details."
        ]
      }
    ]
  },
  {
    "slug": "erp-expense-api",
    "updatedOn": "2026-12-07",
    "title": "Connect your ERP to fleet expenses",
    "blocks": [
      {
        "kind": "paragraph",
        "text": "Use the read-only AutoX ERP API to reconcile fleet costs in your finance system. The API returns one record per expense attributed to your organization, across all branches. This includes recorded fuel, maintenance, and manually entered expenses. Personal expenses stay private."
      },
      {
        "kind": "steps",
        "heading": "Create an API key",
        "items": [
          "Sign in to Fleet Portal as a fleet admin. Open Settings, then ERP integrations.",
          "On Connections, select Create connection. Enter a name for the system, such as Finance ERP, and select Generate API key.",
          "Copy the key before closing the dialog. Store it in your ERP server’s secret store. AutoX displays the full key once.",
          "Open API reference for the request and response examples, available fields, and request limits. Fleet managers can view this reference. Fleet admins manage connections."
        ]
      },
      {
        "kind": "note",
        "text": "Send the key from your ERP server over HTTPS in the X-API-Key header. Keep it out of browser code, mobile apps, and URLs."
      },
      {
        "kind": "table",
        "heading": "Available endpoints",
        "headers": [
          "GET endpoint",
          "What it returns"
        ],
        "rows": [
          [
            "https://api.autoxmm.com/v1/external/expenses",
            "A historical snapshot. Use incurred_from on the first request to set an inclusive start date, or omit it for all available history."
          ],
          [
            "https://api.autoxmm.com/v1/external/expenses/changes",
            "New expenses, corrections, and deletions since the supplied cursor. Changes can affect dates before the initial start date."
          ]
        ]
      },
      {
        "kind": "paragraph",
        "text": "Each expense includes an ID, incurred date, category, amount as a decimal string, currency, vehicle ID and label, and the source reference when available. Use the vehicle ID to map assets. Keep rows with null currency out of currency totals until finance knows the currency. Use the expense ID to apply corrections and deletions."
      },
      {
        "kind": "paragraph",
        "text": "Save each cursor after applying its response. The final snapshot page returns the first change cursor. If the API returns 410 for an expired cursor, run a fresh snapshot, replace the corresponding imported data, then resume from the new change cursor."
      },
      {
        "kind": "paragraph",
        "text": "To rotate a key, open the connection and select Replace key. Update the ERP server, then check the replacement’s last successful use before selecting Retire previous key. A key expires after 90 days. During rotation, the previous key remains eligible until its original expiry or for up to 24 hours. Use Revoke connection if the secret might be compromised."
      }
    ]
  },
  {
    "title": "Troubleshooting",
    "blocks": [
      {
        "kind": "table",
        "headers": [
          "What you see",
          "What to do"
        ],
        "rows": [
          [
            "A driver expects an invitation email",
            "Give them the account email and temporary password you copied when adding the member."
          ],
          [
            "A driver cannot see the vehicle",
            "Match their sign-in email to Members, then check the plate and driver together under Active assignments."
          ],
          [
            "A driver sees no inspection checklist",
            "Open Inspections, create a checklist with at least one item, and ask the driver to reopen the inspection."
          ],
          [
            "A repair cost will not save",
            "Check the displayed currency. Enter a nonnegative whole amount for Myanmar kyat (MMK), or up to two decimal places for other currencies. If the currency changed, select the current currency and re-enter the cost."
          ],
          [
            "You see Fleet Admin access required",
            "Check that you signed in with your fleet administrator account before opening the Submissions Review."
          ]
        ]
      }
    ],
    "slug": "troubleshooting"
  }

] satisfies DocArticle[];
