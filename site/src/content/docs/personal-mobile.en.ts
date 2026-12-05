import type { DocArticle } from "./types";

export default [
  {
    "title": "Set up your garage",
    "blocks": [
      {
        "kind": "paragraph",
        "text": "Your garage holds a separate set of records for each vehicle. The selected vehicle determines which costs, upcoming services, and history appear on the dashboard. Give similar vehicles distinct names so you can tell them apart at a glance."
      },
      {
        "kind": "steps",
        "items": [
          "Connect your phone to the internet and open AutoX. Sign in if you already have an account.",
          "For a new account, choose Create account, enter your email, enter your password twice, and submit the form. Follow the email verification prompt.",
          "On the first-vehicle screen, tap Add vehicle. If you skipped this step earlier, open the vehicle selector on Garage, open My Garage, and choose the add option.",
          "Enter a name you recognize, such as “Family car.” Add the vehicle details and current mileage, then tap Save.",
          "Return to the garage and check the selected vehicle name. To record something for another vehicle, switch vehicles here first."
        ]
      },
      {
        "kind": "screenshot",
        "src": "/screenshots/app-garage-light.webp",
        "alt": "AutoX Garage dashboard",
        "width": 500,
        "height": 1060
      }
    ],
    "slug": "set-up-your-garage"
  },
  {
    "title": "Record a fuel stop or charge",
    "blocks": [
      {
        "kind": "paragraph",
        "text": "A fuel entry keeps the quantity and cost together. For example, if you buy 30 liters for 90,000 kyat, enter 30 as the quantity and 90,000 as the cost. These entries feed the vehicle’s refueling statistics."
      },
      {
        "kind": "steps",
        "items": [
          "Select the vehicle you just filled or charged.",
          "Tap Refuel or Charge, depending on the vehicle.",
          "Check the date. Enter the quantity from your receipt in the unit shown, then enter the cost. For a fuel stop, select the fuel type.",
          "Add the odometer reading if available and tap Save.",
          "Open the vehicle’s fuel records and check the date, quantity, and cost against the receipt."
        ]
      },
      {
        "kind": "screenshot",
        "src": "/screenshots/detail-fuel-light.webp",
        "alt": "AutoX fuel records",
        "width": 500,
        "height": 472
      }
    ],
    "slug": "record-a-fuel-stop-or-charge"
  },
  {
    "title": "Track another expense",
    "blocks": [
      {
        "kind": "paragraph",
        "text": "Use an expense for a payment such as parking. The category explains what you paid for, while the date determines which month includes the cost in your statistics."
      },
      {
        "kind": "steps",
        "items": [
          "Select the vehicle and open Expenses.",
          "Check whether the cost already appears, especially if you just logged fuel or a service.",
          "Choose the add option. Select a category, enter the payment date and amount, and save the expense.",
          "Find the entry in the list and open it to check the details."
        ]
      }
    ],
    "slug": "track-another-expense"
  },
  {
    "title": "Record a completed service",
    "blocks": [
      {
        "kind": "paragraph",
        "text": "The maintenance plan tells you what is due. Service history tells you what actually happened. Link the completed job to its plan item so your next reminder reflects the work you just recorded."
      },
      {
        "kind": "steps",
        "items": [
          "Select the vehicle and open Maintenance.",
          "Check the maintenance plan for the work you had done, such as an oil change.",
          "Choose Register service. Select the matching plan item when available so the app updates its schedule.",
          "Enter the service date, odometer reading, and cost from the invoice. Save the service.",
          "Open the service history to check the entry. For planned work, return to the plan to check when the item comes due again."
        ]
      }
    ],
    "slug": "record-a-completed-service"
  },
  {
    "title": "Share a vehicle",
    "blocks": [
      {
        "kind": "paragraph",
        "text": "Sharing lets someone use their own AutoX account to access a vehicle in your garage. An invitation by email is useful for a specific recipient. A QR code is convenient when you have both phones together."
      },
      {
        "kind": "steps",
        "items": [
          "Open the vehicle’s sharing controls and choose the code or QR option. A QR code is the square pattern another phone can scan.",
          "Give the intended recipient the eight-character share code or show them the QR code.",
          "Ask them to open Join with code in their shared vehicles and enter the code or scan it.",
          "Check the vehicle’s sharing list to see who has access."
        ]
      },
      {
        "kind": "note",
        "text": "A share code expires after seven days. Regenerate code immediately invalidates the previous code. Give the recipient the new one."
      }
    ],
    "slug": "share-a-vehicle"
  },
  {
    "title": "Recover your password",
    "blocks": [
      {
        "kind": "paragraph",
        "text": "Use the email reset if your account has a password and you can still open its email inbox. The reset code lets you choose a new password without knowing the old one."
      },
      {
        "kind": "steps",
        "items": [
          "Connect to the internet. On the sign-in screen, tap Forgot password.",
          "Enter the email address for your account and request the reset code.",
          "Check your email. Enter the code in AutoX, enter your new password twice, and tap Reset password.",
          "Sign in with the new password."
        ]
      }
    ],
    "slug": "recover-your-password"
  },
  {
    "title": "Plan the next service and set reminders",
    "blocks": [
      {
        "kind": "paragraph",
        "text": "A plan item describes recurring work, such as changing the oil after a certain distance. A reminder gives you time to book the work before it comes due."
      },
      {
        "kind": "steps",
        "items": [
          "Select the vehicle and open Maintenance Plan from the app menu.",
          "Choose a suggested service or add a custom item. Enter its interval using the time or distance fields that apply and save it.",
          "In Settings, open Reminders. Set Days before due for calendar-based work and Distance before due for mileage-based work.",
          "For an email reminder, verify your email address, enable Email reminders, and set the lead time. When the work is done, record the completed service against the plan item."
        ]
      }
    ],
    "slug": "plan-the-next-service-and-set-reminders"
  },
  {
    "title": "Keep paperwork and part numbers with a vehicle",
    "blocks": [
      {
        "kind": "paragraph",
        "text": "Use Documents for paperwork you may need to show someone, such as an insurance policy. Use Parts for details you want to reuse on the next service, such as the exact oil filter that fits."
      },
      {
        "kind": "steps",
        "items": [
          "Select the vehicle, open the app menu, and choose Documents. Open Add Document, give it a recognizable name, and choose a category.",
          "Tap Add file and choose the camera, photo library, or a PDF. Add an expiry date if the document has one. Save and reopen the entry to check that the file is legible.",
          "To keep a part number, open Parts, choose Add Part, and enter the name. Add the brand, part number, and any fitment notes, then save.",
          "When recording a service, select the saved part to show which one you used."
        ]
      },
      {
        "kind": "warning",
        "text": "Deleting a document removes its attached file. Keep a separate copy of paperwork you need to retain."
      }
    ],
    "slug": "keep-paperwork-and-part-numbers-with-a-vehicle"
  },
  {
    "title": "Understand your running costs",
    "blocks": [
      {
        "kind": "steps",
        "items": [
          "Select the vehicle and open the app menu. Choose the view that matches your question."
        ]
      },
      {
        "kind": "table",
        "headers": [
          "Your question",
          "Where to look"
        ],
        "rows": [
          [
            "How much fuel or charging have I recorded?",
            "Refuel Stats summarizes fuel entries for the vehicle."
          ],
          [
            "What have I spent on servicing?",
            "Maintenance Stats draws on completed service records."
          ],
          [
            "How much did I spend during a particular period?",
            "Expense Stats summarizes recorded expenses."
          ]
        ]
      },
      {
        "kind": "steps",
        "items": [
          "Select the year or month you want to review. If a period is empty, clear the filters and check the dates of the original entries."
        ]
      }
    ],
    "slug": "understand-your-running-costs"
  },
  {
    "title": "Adjust your account and display preferences",
    "blocks": [
      {
        "kind": "table",
        "headers": [
          "When you want to…",
          "What to do"
        ],
        "rows": [
          [
            "Change the app language",
            "Open Settings → Localization and select your preferred language."
          ],
          [
            "Match the units on your receipts or dashboard",
            "Open Settings → Unit and Format. Check the currency and distance unit before entering figures."
          ],
          [
            "Change the screen theme",
            "Open Settings → Appearance and choose the display mode you find easiest to read."
          ],
          [
            "Check how you sign in",
            "Open Settings → Account connections to see which sign-in methods are linked."
          ],
          [
            "Check your vehicle allowance",
            "Open Plans & subscriptions and review your current plan before adding a vehicle."
          ],
          [
            "Keep a private reference",
            "Open Notes and save a short reminder. Copy anything important elsewhere before replacing your phone."
          ]
        ]
      }
    ],
    "slug": "adjust-your-account-and-display-preferences"
  },
  {
    "slug": "log-a-trip",
    "title": "Log a trip",
    "updatedOn": "2026-12-04",
    "blocks": [
      {
        "kind": "paragraph",
        "text": "Use Trip Log to keep a mileage history for an owned vehicle. AutoX calculates trip distance from the two odometer readings you confirm."
      },
      {
        "kind": "steps",
        "items": [
          "On the dashboard, open Trip Log and tap Add trip.",
          "Confirm your vehicle, departure time, and starting odometer. Enter the destination and choose Personal or Business.",
          "Tap Start trip. When you arrive and park, return to Trip Log and tap End trip.",
          "Confirm the arrival time and ending odometer, then tap End trip. Check distance and sync status in Trip history.",
          "For an earlier trip, open Add trip and turn on Trip already completed. Enter the actual times and both readings, then tap Save completed trip."
        ]
      },
      {
        "kind": "note",
        "text": "You can save a trip without internet. Pending sync means the app has saved the trip on your phone. Trip Log uses odometer readings, so it needs no location permission."
      },
      {
        "kind": "steps",
        "items": [
          "After a trip syncs, open its history row to edit it or void it with a reason. Voiding frees its expense links and preserves the vehicle's highest accepted odometer.",
          "Open Linked expenses on a trip to choose its fuel, charge, toll, or parking records. To link a new expense, open its form from the active trip and leave Link this record to the trip selected.",
          "When the GPS pilot is available, turn on Record GPS path on the start form and grant location access. Finish normally even if recording is interrupted. Open the completed trip to check its GPS distance or remove the path."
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
            "A saved record seems to be missing",
            "Check the selected vehicle, then open the relevant history and check the date."
          ],
          [
            "Changes are waiting to sync",
            "Reconnect to the internet, open Sync status, and tap Sync Now. Check the status again before switching devices."
          ],
          [
            "You cannot add another vehicle",
            "Check your plan’s vehicle allowance in My Garage."
          ],
          [
            "You need help finding an action",
            "Open Help and replay the guided tour."
          ]
        ]
      },
      {
        "kind": "warning",
        "text": "Clearing app data or uninstalling AutoX can erase changes that still need to sync. Private notes stay on this phone even after a successful sync. Copy important notes before changing phones."
      }
    ],
    "slug": "troubleshooting"
  }

] satisfies DocArticle[];
