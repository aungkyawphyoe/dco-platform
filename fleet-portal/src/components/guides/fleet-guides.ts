type Guide = {
  overview: string;
  tasks: { title: string; steps: string[] }[];
  note?: string;
};

const guides = {
  dashboard: {
    overview: "Check what needs attention today and see this month's operating costs for the current fleet.",
    tasks: [
      { title: "Review fleet priorities", steps: [
        "Check As of to see when the portal generated the overview. Select Refresh to get the latest priorities and costs.",
        "Under Needs attention, choose a filter such as Top urgency, Overdue maintenance, or Stalled work orders.",
        "Check the vehicle and details on an item. Select Review record to open the work order, reminder, or other record behind it.",
      ] },
      { title: "Follow up on operating costs", steps: [
        "Check recorded spend, matched cost per kilometer, and distance under Operating costs this month.",
        "Select Explore analytics to compare date ranges, select vehicles, or inspect the records behind a cost.",
      ] },
    ],
    note: "Fleet Admins and Managers can access the overview. Check Alert coverage to see which records the dashboard uses.",
  },
  analytics: {
    overview: "Compare fleet spending, vehicle operating costs, and fuel or charging efficiency. Fleet Admins and Managers can access Analytics.",
    tasks: [
      { title: "Choose what to compare", steps: [
        "Select a Period or choose Custom range and enter the dates.",
        "Use All vehicles to select specific vehicles. Leave all vehicles selected for the whole fleet, or choose Active vehicles only to limit the report.",
        "Select Apply filters. Check the date range, currency, and reporting timezone above the results.",
      ] },
      { title: "Investigate a result or export it", steps: [
        "Use Cost overview to see spending by category and month. Select a cost with a View expenses action to see the records behind it.",
        "Use Efficiency to review fuel or charging use, or Vehicle comparison to compare costs, distance, and efficiency by vehicle.",
        "Select Export CSV and choose Vehicle comparison or Expense snapshot CSV to download data for the applied filters.",
      ] },
    ],
    note: "If the report shows Unavailable, check the coverage information for missing records or mileage. A Fleet Admin sets the fleet currency in Settings and the reporting timezone in Report settings.",
  },
  vehicles: {
    overview: "Find fleet vehicles by name, plate, or VIN. Open a vehicle to check its status, maintenance, and history.",
    tasks: [
      { title: "Find and review a vehicle", steps: [
        "Search by name, plate, or VIN. Use the status buttons and lifecycle or class filters to narrow the inventory.",
        "Select View. On Vehicle Detail, use Detail for vehicle information and status, or Service for maintenance reminders and service records.",
        "Open History to review incidents, work orders, and services. Select View work orders to open the board filtered to this vehicle.",
      ] },
      { title: "Add vehicles to the inventory", steps: [
        "As Fleet Admin or Manager, select Add vehicle. Enter the vehicle details, plate, VIN, and current odometer.",
        "Select the vehicle class and lifecycle template, then select Add vehicle to save.",
        "As Fleet Admin, use Import CSV to add several vehicles at once. Check the import results for any rows that need correction.",
      ] },
    ],
  },
  maintenanceCatalog: {
    overview: "Find the service names available for maintenance reminders and completed service logs. The catalog gives you names to reuse across vehicles.",
    tasks: [
      { title: "Find or add a service name", steps: [
        "Use Search services to check the suggested and fleet-specific items.",
        "If the service is missing, a Fleet Admin or Manager can select Add custom item. Enter the service name and select Add custom item to save it.",
      ] },
      { title: "Set a reminder for a vehicle", steps: [
        "Open the vehicle in Vehicles and select Service. Choose Add suggested item and pick the service from the catalog.",
        "Set a next due date, a next due odometer, or both. Select Recurring and set the repeat interval if the vehicle needs the service regularly.",
        "Select Save. Check the reminder on the vehicle's Service tab.",
      ] },
    ],
    note: "Set dates, odometer targets, and repeat intervals on each vehicle.",
  },
  workOrders: {
    overview: "Track a vehicle issue from the first report through repair or cancellation. Work orders can come from driver reports, failed inspections, or linked incident repairs.",
    tasks: [
      { title: "Find and start a repair", steps: [
        "Open the vehicle filter and search by name or plate. You can also select View work orders on Vehicle Detail.",
        "Under Reported, check the issue, urgency, and odometer. Select Start work and choose an assignee if needed.",
        "Select Start and check that the order moves to In progress.",
      ] },
      { title: "Record the outcome", steps: [
        "After the repair, select Mark completed. Enter the cost in the displayed currency and record what was done in the resolution notes.",
        "Select Complete. Find the order under Completed and use View service record to open the record created for the repair.",
        "If the repair will not go ahead, select Cancel repair and enter the reason. Find the order under Cancelled.",
      ] },
    ],
    note: "Fleet Admins and Managers manage the board. Mechanics see orders assigned to them.",
  },
  routes: {
    overview: "Publish an ordered stop list for an assigned driver, then review route progress and costs.",
    tasks: [
      { title: "Publish a route", steps: [
        "On Route templates, choose New template. Enter the stops in order and set an expected distance, budget, or alert threshold.",
        "Choose Publish, select a vehicle and its assigned driver, and enter the start time in the reporting timezone.",
        "Ask the driver to open Routes while connected before working offline.",
      ] },
      { title: "Review the run", steps: [
        "Open Published runs, then choose View run to see stop progress, odometer variance, and linked expenses.",
        "Read recorded spend separately from estimated operating cost. The estimate needs sufficient energy and distance coverage.",
        "Use Hand off after the outgoing trip has synced. Review stale submissions under the run.",
        "Choose Compare completed runs and enter a date range to see the fleet route cost report.",
      ] },
    ],
  },
  trips: {
    overview: "Review completed odometer trips for your organization. Fleet Admins and Managers can access Trips.",
    tasks: [{ title: "Find a completed trip", steps: [
      "Choose a vehicle, driver, purpose, billable status, or date range, then select Apply filters.",
      "Use Before for the first date you want to exclude. Dates use your organization's reporting timezone.",
      "Read the distance and the starting and ending odometer in the Distance column.",
      "If a driver submission needs a decision, open Submissions Review as a Fleet Admin.",
    ] }],
  },
  incidents: {
    overview: "Record an accident, breakdown, or damage as a case the fleet team can review. One incident can have several linked repairs or close without repair.",
    tasks: [
      { title: "Record the incident", steps: [
        "Select Report incident, then choose the vehicle and category.",
        "Enter the event time and describe what happened. Confirm the driver if known and add up to five photos if available.",
        "Select Save incident. Use View to reopen the case and review the details.",
      ] },
      { title: "Link repairs and close the case", steps: [
        "Select an Existing work order for the same vehicle and choose Link work order. Use Create work order if a new repair is needed.",
        "Add a review note if needed, then select Close incident when the case review is complete. Any linked repairs keep their own status.",
        "If new information comes in, use Reopen incident before editing the case.",
      ] },
    ],
    note: "Fleet Admins and Managers can manage cases. Mechanics can view cases linked to their assigned work.",
  },
  agreements: {
    overview: "Track insurance policies and maintenance agreements by provider, covered vehicles, and expiry date. The responsible member receives renewal reminders.",
    tasks: [
      { title: "Set up an agreement", steps: [
        "Select New agreement and choose the type and an active responsible member.",
        "Enter the provider, start and expiry dates, and how many days before expiry to send a reminder.",
        "Select the covered vehicles. If the agreement document is already filed on one of them, select it under Existing vehicle document.",
        "Select Save, then open the agreement to check the current term and reminder details.",
      ] },
      { title: "Update or renew an agreement", steps: [
        "Use Edit current term to correct the existing term. Use Renew to add a new term and keep the previous one in Term history.",
        "If responsibility changes, ask a Fleet Admin to use Reassign owner. Archive an ended agreement to keep its history and stop future reminders.",
      ] },
    ],
    note: "Fleet Admins and Managers can manage agreements.",
  },
  inspections: {
    overview: "Create reusable vehicle checklists and review the results drivers submit from the mobile app.",
    tasks: [
      { title: "Create a checklist", steps: [
        "As Fleet Admin, select New template and enter a name the driver will recognize, such as Van pre-trip check.",
        "Enter one check per line under Checklist items and select Create.",
        "Confirm the template appears under Checklist templates. Tell the driver which checklist to select when starting an inspection.",
      ] },
      { title: "Review a result", steps: [
        "Find the run under Inspection history and select View details.",
        "Review the completed checks and look for items marked as failed. Follow the linked work order when one is shown.",
      ] },
    ],
  },
  assignments: {
    overview: "Give a driver access to a specific fleet vehicle in the mobile app. A driver can have several assigned vehicles, and several drivers can share one vehicle.",
    tasks: [
      { title: "Assign a vehicle", steps: [
        "If the driver needs an account, add them in Members first.",
        "Select Assign driver. Choose the vehicle by name and plate, select the driver, and choose Assign.",
        "Check the pair under Active assignments. Ask the driver to select the vehicle in the mobile garage and confirm the plate.",
      ] },
      { title: "End an assignment", steps: [
        "Find the exact vehicle and driver pair under Active assignments and select Unassign.",
        "Check History for the ended assignment.",
      ] },
    ],
    note: "Fleet Admins and Managers can manage assignments.",
  },
  submissions: {
    overview: "Review offline logs and conflicting corrections that need a Fleet Admin decision before they change the saved records.",
    tasks: [
      { title: "Review and decide", steps: [
        "Find a pending entry and check the vehicle, submitter, and proposed action.",
        "Select Compare with current record. Compare Proposed change with Current record before deciding.",
        "Select Accept submission to apply a correct change. For a proposed removal, check the saved record before selecting Accept deletion.",
        "Select Reject if the change should not be applied. Check the updated decision status.",
      ] },
    ],
  },
  members: {
    overview: "Create accounts for your fleet team and control access through member roles. Vehicle access for drivers is managed separately in Driver assignments.",
    tasks: [
      { title: "Add a team member", steps: [
        "As Fleet Admin, select Add member. Enter the member’s organization account email and select their role.",
        "Enter a temporary password or leave the field blank to generate one. Select Add member.",
        "Copy the password from Member added before selecting Done. Share it privately with the member along with their sign-in email.",
        "Ask the member to change their temporary password on first sign-in. Drivers sign in through the mobile app.",
      ] },
      { title: "Manage an existing member", steps: [
        "Select the member’s name in Team to open their account details.",
        "As Fleet Admin, use Organization access to change their role or allow a Manager to complete handovers.",
        "Use Reset password or Remove member under Account management as needed. For a driver, check Driving license for status and expiry.",
      ] },
    ],
    note: "The portal shows the temporary password once. Share it directly with the member through your organization’s private channel.",
  },
  workshops: {
    overview: "Maintain the list of verified service partners your fleet approves. These workshops can be referenced in warranty templates.",
    tasks: [
      { title: "Approve a workshop", steps: [
        "Get the verified workshop partner ID from AutoX administration.",
        "As Fleet Admin, select Approve workshop. Enter the Workshop partner ID and select Approve.",
        "Check the name and status under Approved workshops. Use that partner ID when you add the workshop to a warranty template.",
      ] },
      { title: "Remove a workshop’s approval", steps: [
        "Find the workshop in the approved list and confirm the name.",
        "Select Revoke if your fleet no longer approves the workshop.",
      ] },
    ],
  },
  warrantyTemplates: {
    overview: "Save reusable warranty terms for showroom handovers. The template brings together coverage, exclusions, limits, and the workshops that can perform covered work.",
    tasks: [
      { title: "Create a warranty template", steps: [
        "As Fleet Admin, verify any workshops you plan to include under Workshops.",
        "Select New template. Enter a recognizable name, duration in years, and distance limit in kilometers.",
        "Enter the covered categories and any exclusions. Separate multiple categories or approved workshop IDs with commas.",
        "Select Create and check the terms on the template card. Select the appropriate template when preparing a buyer handover.",
      ] },
    ],
  },
  organization: {
    overview: "Check the fleet profile, contact details, your organization role, and the current subscription.",
    tasks: [{ title: "Review organization details", steps: [
      "Check the organization name and contact details.",
      "Review the current plan and any subscription notice.",
    ] }],
    note: "Contact AutoX administration to update your organization profile.",
  },
  erp: {
    overview: "Give an ERP read-only access to recorded fleet expenses.",
    tasks: [
      { title: "Connect your ERP", steps: ["Review the available fields in API reference.", "Create one connection for each system.", "Save the key in the ERP server's secret store and follow the initial import example."] },
      { title: "Replace or revoke a key", steps: ["Open the connection and choose Replace key.", "After the ERP uses the replacement, retire the previous key.", "If a key may be compromised, revoke the connection immediately."] },
    ],
  },
  settings: {
    overview: "Fleet Admins can configure fleet currency and the cost threshold used to flag vehicles.",
    tasks: [
      { title: "Change the cost threshold", steps: [
        "Find Lemon threshold. Choose Multiplier of fleet average for a relative threshold or the absolute cost-per-kilometer mode for a fixed threshold.",
        "Enter the value and select Save threshold. Check the current threshold after saving.",
        "Open Reports and download Lemon flags to see the vehicles above the threshold.",
      ] },
      { title: "Manage fleet currency", steps: [
        "In Fleet currency, choose the currency for fleet costs if currency selection is available.",
        "Review any option to relabel past logs before confirming. Relabeling changes the currency label while keeping the recorded numeric amount.",
      ] },
    ],
  },
  reports: {
    overview: "Download fleet data as CSV files for use in a spreadsheet. Fleet Admins and Managers can export reports.",
    tasks: [
      { title: "Choose and download a report", steps: [
        "Choose Vehicle inventory for names, plates, VINs, and lifecycle statuses.",
        "Choose Fleet cost report for per-vehicle total cost of ownership, distance driven, and cost per kilometer.",
        "Choose Lemon flags to list vehicles above your organization’s cost threshold. Check the underlying expense and service records to investigate a flagged vehicle.",
        "Select Download on the report and open the CSV in your spreadsheet application.",
      ] },
    ],
  },
  transfers: {
    overview: "Check the read-only log of completed showroom transfers, including the vehicle, plate, transfer time, who completed it, and any linked warranty.",
    tasks: [
      { title: "Prepare a buyer handover", steps: [
        "In Vehicles, open the reserved showroom vehicle and find Buyer handover.",
        "Select Start handover draft. Confirm the buyer, review the maintenance plan, and choose warranty terms if applicable.",
        "Save the draft and resolve any readiness issues. Use Review revision when the draft is ready.",
        "A Fleet Admin or authorized Manager can then confirm the final check and select Complete handover.",
      ] },
      { title: "Check a completed transfer", steps: [
        "Find the vehicle by name or plate in the Transfer log.",
        "Check when it transferred and review the Warranty column for the linked warranty reference.",
      ] },
    ],
  },
} satisfies Record<string, Guide>;

export const fleetGuides: Record<keyof typeof guides, Guide> = guides;
