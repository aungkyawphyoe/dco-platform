import type { DocArticle } from "./types";

export default [
  {
    "title": "Sign in and find your vehicle",
    "blocks": [
      {
        "kind": "paragraph",
        "text": "The fleet administrator gives your account access to specific vehicles. Your selected assignment determines which vehicle receives your inspection, fuel entry, or issue report. Check the plate each time you switch vehicles."
      },
      {
        "kind": "screenshot",
        "src": "/docs/driver-garage-en.webp",
        "alt": "Driver Garage with an assigned vehicle and quick actions",
        "width": 670,
        "height": 1450
      },
      {
        "kind": "steps",
        "items": [
          "Ask your fleet administrator for your fleet email address and temporary password.",
          "Connect to the internet, open AutoX, and sign in with those details.",
          "At the first sign-in prompt, enter your temporary password as the current password. Enter and confirm your new password.",
          "Open Garage. If you drive more than one vehicle, use the vehicle selector to choose today’s assignment.",
          "Open Vehicle details and match the plate to the vehicle in front of you."
        ]
      },
      {
        "kind": "paragraph",
        "text": "Dashboard — Start of shift."
      }
    ],
    "slug": "sign-in-and-find-your-vehicle"
  },
  {
    "title": "Complete a trip inspection",
    "blocks": [
      {
        "kind": "paragraph",
        "text": "An inspection is a set of checks your fleet asks you to perform before or after a trip. Each answer records the condition you actually observed. A failed check gives the repair team a work order to follow up."
      },
      {
        "kind": "steps",
        "items": [
          "Park safely. With the correct vehicle selected, tap Start Inspection.",
          "Choose Pre-trip before the journey or Post-trip afterward. Select the checklist your fleet uses, then tap Start inspection to open its items.",
          "Check each listed item on the vehicle. Mark OK if it passes or Not OK if you find a fault. Complete all required items.",
          "Add notes that help someone locate the fault, then tap Submit inspection."
        ]
      },
      {
        "kind": "screenshot",
        "src": "/docs/driver-inspection-en.webp",
        "alt": "Trip inspection checklist",
        "width": 670,
        "height": 1450
      },
      {
        "kind": "steps",
        "items": [
          "Check the result in Reports under Inspections. A failed inspection creates a work order, the fleet’s record for tracking a repair."
        ]
      },
      {
        "kind": "warning",
        "text": "If you find a fault that makes the vehicle unsafe, keep it parked and contact your fleet supervisor before driving."
      },
      {
        "kind": "paragraph",
        "text": "Inspection."
      }
    ],
    "slug": "complete-a-trip-inspection"
  },
  {
    "title": "Record a fuel stop",
    "blocks": [
      {
        "kind": "paragraph",
        "text": "The fuel log pairs the amount bought with the price paid and the vehicle’s distance reading. Use the figures from the same stop so your fleet can relate fuel use to distance traveled."
      },
      {
        "kind": "steps",
        "items": [
          "Select the vehicle you filled and tap Refuel.",
          "Use your receipt to select the fuel type and check the date.",
          "Enter the quantity and cost in the units shown. Check the odometer field against the vehicle’s total distance reading.",
          "Save the entry and check the vehicle’s fuel logs."
        ]
      }
    ],
    "slug": "record-a-fuel-stop"
  },
  {
    "title": "Report a problem and track the repair",
    "blocks": [
      {
        "kind": "paragraph",
        "text": "Use an issue report when you notice a problem between inspections. The description tells the repair team what you observed, the odometer places it in the vehicle’s history, and urgency helps the team prioritize."
      },
      {
        "kind": "steps",
        "items": [
          "Select the vehicle and tap Report Issue.",
          "Check the vehicle name. Enter the odometer reading in kilometers and select the issue type.",
          "Describe what happened in at least 10 characters. For example, write “Left headlight stays off.” Select the urgency.",
          "Tap Submit report. Open Reports, then Work orders, to check the report and follow its status."
        ]
      },
      {
        "kind": "note",
        "text": "Use Report Issue to tell the fleet about a problem. Entries in Notes are private to your account on this phone."
      }
    ],
    "slug": "report-a-problem-and-track-the-repair"
  },
  {
    "title": "Record maintenance",
    "blocks": [
      {
        "kind": "paragraph",
        "text": "Use a service record when work has already taken place. It gives the fleet a dated history of what was done, at what mileage, and at what cost."
      },
      {
        "kind": "steps",
        "items": [
          "Open Maintenance for the selected vehicle and choose Register service.",
          "Identify the service you completed. If you opened the form from a plan item, check that it matches the work.",
          "Enter the service date and mileage. Add the total cost, notes, and any parts used.",
          "Tap Save and check the service history. If a problem still needs a repair, use Report Issue to alert the fleet."
        ]
      }
    ],
    "slug": "record-maintenance"
  },
  {
    "title": "Read your reports after a shift",
    "blocks": [
      {
        "kind": "steps",
        "items": [
          "Open Reports → Inspections to find a submitted checklist. Passed or Failed describes the inspection result at the time of the check.",
          "Open Reports → Work orders to follow a reported fault. Reported means the issue is logged, In progress means the fleet has started work, and Completed means the fleet has recorded completion.",
          "If a completed repair develops the same fault again, check the vehicle plate and report your new observation with the current odometer reading."
        ]
      }
    ],
    "slug": "read-your-reports-after-a-shift"
  },
  {
    "title": "Find vehicle records during a shift",
    "blocks": [
      {
        "kind": "table",
        "headers": [
          "When you need…",
          "Where to look and what it tells you"
        ],
        "rows": [
          [
            "Upcoming work",
            "Open Maintenance Plan for the selected vehicle. Use its due information to coordinate servicing with your supervisor. Your organization manages the plan."
          ],
          [
            "A receipt or vehicle paper",
            "Open Documents and select the named document to view its file. Connect to the internet if the file is stored in the cloud."
          ],
          [
            "A replacement part number",
            "Open Parts and look for the component name. Check its brand and part number before using it in a service record."
          ],
          [
            "A summary of costs",
            "Open Refuel Stats, Maintenance Stats, or Expense Stats in the app menu. Check the selected vehicle and time period before comparing totals."
          ],
          [
            "A private reminder",
            "Tap Notes. Notes stay on your phone. To tell the repair team about a fault, submit an issue report."
          ]
        ]
      }
    ],
    "slug": "find-vehicle-records-during-a-shift"
  },
  {
    "title": "Check whether a saved entry reached the fleet",
    "blocks": [
      {
        "kind": "steps",
        "items": [
          "Open the app menu and tap Sync. Pending Items lists changes still waiting on your phone.",
          "Reconnect to the internet and tap Sync Now. All changes synced means the queue is empty.",
          "Check Submission review if your entry needs an administrator’s decision. Waiting for Fleet Admin means it awaits review. Accepted by Fleet Admin or Declined by Fleet Admin tells you the decision. If you need help with a declined entry, give the administrator the vehicle and record date."
        ]
      },
      {
        "kind": "warning",
        "text": "Keep the app and its data on the phone while entries are pending. Clearing app data can erase unsent records."
      }
    ],
    "slug": "check-whether-a-saved-entry-reached-the-fleet"
  },
  {
    "slug": "log-an-assigned-vehicle-trip",
    "title": "Log an assigned vehicle trip",
    "updatedOn": "2026-12-04",
    "blocks": [
      {
        "kind": "paragraph",
        "text": "Trip Log keeps your completed trip records for assigned vehicles. Your Fleet Admin and Manager can view a completed trip after it syncs."
      },
      {
        "kind": "steps",
        "items": [
          "Open Trip Log on the dashboard and tap Add trip. Confirm the assigned vehicle.",
          "Confirm the departure time and starting odometer. Enter the destination, choose a purpose and billable status, then tap Start trip.",
          "Once parked, open Trip Log and tap End trip. Confirm the arrival time and ending odometer.",
          "For an earlier trip, open Add trip and turn on Trip already completed. Enter the actual times and both readings, then tap Save completed trip."
        ]
      },
      {
        "kind": "note",
        "text": "You can start and finish a trip offline. If a submission needs review, check Submission Review in the app for the Fleet Admin’s decision."
      },
      {
        "kind": "steps",
        "items": [
          "Open a trip in history to link its fuel, charging, toll, or parking records. A revision that conflicts with a Fleet Admin correction can go to Submission Review.",
          "For a dispatched trip, open Routes while connected and check your assigned vehicle and stop list. Complete the pre-trip inspection while online. Select Start trip from the route card.",
          "Mark each stop Arrived, Completed, or Skipped. Enter a reason for a skipped stop. End the trip and select Finish route when the stop list is finished. For a handoff, finish and sync your trip before the manager assigns the next driver."
        ]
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
            "No assigned vehicle or the wrong plate",
            "Check the vehicle selector. If the correct vehicle is missing, give its plate and your fleet email to your administrator so they can check the assignment."
          ],
          [
            "No inspection templates",
            "Ask your administrator to create a checklist for your fleet, then reopen the inspection."
          ],
          [
            "The issue report will not submit",
            "Enter a nonnegative odometer reading and a description of at least 10 characters. Check your connection and look in Reports before submitting again."
          ],
          [
            "You forgot your password",
            "Connect to the internet, tap Forgot password on the sign-in screen, request the email code, and use it to set a new password."
          ],
          [
            "Records are waiting to sync",
            "Reconnect, open Sync status, and tap Sync Now. Check the status before clearing app data or changing phones."
          ]
        ]
      }
    ],
    "slug": "troubleshooting"
  }

] satisfies DocArticle[];
