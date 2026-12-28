"use client";

import { useState, type ComponentProps } from "react";
import { Button } from "@dco/ui/components/button";
import { Modal } from "@dco/ui/components/modal";
import { PageHeader } from "@dco/ui/components/page-header";

const guides = {
  dashboard: {
    task: "Review platform activity",
    steps: [
      "Check the totals for users, active vehicles and partners. The sync error count covers the last 24 hours.",
      "Read Recent activity for the time and summary of each event. Use the Directory to look up a user or partner.",
    ],
  },
  users: {
    task: "Find or create an account",
    steps: [
      "Search by email, name or phone. Use Status to narrow the results.",
      "Open the account to review access under Overview or check its Subscriptions.",
      "If the account does not exist, choose Create user. Check the email, role and plan before creating it.",
    ],
  },
  partners: {
    task: "Maintain the partner directory",
    steps: [
      "Filter by Type or Status and check whether the partner is already listed.",
      "Open a partner to review its contact details and status. Choose Add partner for a new business.",
      "Check the saved status in the directory.",
    ],
  },
  organizations: {
    task: "Set up a fleet organization",
    steps: [
      "Search by name or contact email to check for an existing organization.",
      "Choose New organization. Enter the name, type and Org Admin email. Leave the temporary password blank for an existing account.",
      "Open the organization to check its status and administrator access.",
    ],
  },
  catalog: {
    task: "Manage suggested service names",
    steps: [
      "Check the list for an existing name before choosing Add item.",
      "Choose Edit to rename a service or clear Enabled to stop suggesting it.",
      "Check the status after saving. Deleting a suggestion preserves existing reminders and service history.",
    ],
  },
  mobileReleases: {
    task: "Show an update in the mobile sidebar",
    steps: [
      "Check that the release is live on Google Play or the App Store. For iOS, you can leave the App Store URL blank until approval.",
      "Enter the version and build number for that platform.",
      "Choose Save release. Once the store link is available, older installations show Update after their next check.",
      "Choose Clear release to hide Update for that platform after the next check.",
    ],
  },
  promotions: {
    task: "Issue gift codes",
    steps: [
      "Choose Create promotion and select a shared campaign code or a batch of single-use codes.",
      "Set the plan, access duration, redemption deadline and limit. The deadline uses your local time.",
      "Download the codes before dismissing them. Open the promotion’s redemption history to check who used a code.",
    ],
  },
  subscriptions: {
    task: "Check account access",
    steps: [
      "Choose the history for the access source and filter the records to find the subscriber.",
      "Open a direct subscription to check its payments and changes before adjusting access.",
      "Use Record subscription for a confirmed payment or a complimentary grant. Check the subscriber ID, plan and dates before saving.",
    ],
  },
  pricing: {
    task: "Publish direct sale prices",
    steps: [
      "Open the paid plan you want to change. Check the monthly and annual amounts in MMK and USD.",
      "Review the amounts before publishing. Changes take effect immediately for new direct purchases.",
      "Check Price history for the update. Existing purchases and app store prices stay the same.",
    ],
  },
};

export function AdminGuideHeader({
  guide, title, ...header
}: Omit<ComponentProps<typeof PageHeader>, "titleAccessory"> & { guide: keyof typeof guides }) {
  const [open, setOpen] = useState(false);
  const { task, steps } = guides[guide];
  const close = () => setOpen(false);
  return (
    <>
      <PageHeader {...header} title={title} titleAccessory={
        <button type="button" aria-label={`User Guide for ${title}`} aria-haspopup="dialog"
          title={`User Guide for ${title}`} onClick={() => setOpen(true)}
          className="inline-flex size-10 shrink-0 items-center justify-center rounded-md text-ink-muted hover:bg-panel hover:text-gold focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-focus">
          <svg aria-hidden="true" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round">
            <circle cx="12" cy="12" r="9" />
            <path d="M12 11v5m0-8h.01" />
          </svg>
        </button>
      } />
      <Modal open={open} onClose={close} title={`${title} User Guide`}
        footer={<div className="flex justify-end"><Button size="sm" onClick={close}>Close</Button></div>}>
        <section tabIndex={0} aria-label="Guide instructions" className="leading-relaxed focus-visible:outline-2 focus-visible:-outline-offset-2 focus-visible:outline-focus">
          <h3 className="font-display text-base font-semibold text-ink">{task}</h3>
          <ol className="mt-2 list-decimal space-y-2 pl-5 marker:font-semibold marker:text-gold">
            {steps.map(step => <li key={step} className="pl-1">{step}</li>)}
          </ol>
        </section>
      </Modal>
    </>
  );
}
