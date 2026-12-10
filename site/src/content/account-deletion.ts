import type { LegalDoc } from "./legal";
import { emailLink } from "./legal";

export const ACCOUNT_DELETION_DOC: LegalDoc = {
  eyebrow: "Support",
  title: "Account and Data Deletion",
  intro: "How to delete your AutoX account, or delete specific data without closing your account.",
  lastUpdated: "December 10, 2026",
  lede: [
    "This page describes how to request deletion of your AutoX account on the Android and iOS apps, what happens to your data afterwards, and how to remove specific records without closing your account.",
  ],
  sections: [
    {
      id: "delete",
      title: "Delete your account",
      nav: "How to delete",
      blocks: [
        {
          type: "list",
          items: [
            {
              label: "In the app (Android and iOS)",
              text: "Go to Settings → Profile → Edit Profile → Delete Account, confirm with your password or a connected sign-in method, and follow the prompts. If your app offers deactivation, update it for permanent deletion or email us.",
            },
            {
              label: "By request",
              text: "If you cannot access the app, email ",
              link: {
                ...emailLink(),
                after:
                  ' from your registered address, with the subject "Account deletion".',
              },
            },
          ],
        },
        {
          type: "p",
          text: "AutoX has no web version — account deletion is available in the mobile app only, or by email as described above.",
        },
      ],
    },
    {
      id: "happens",
      title: "What happens when you delete your account",
      nav: "What happens",
      blocks: [
        {
          type: "list",
          items: [
            {
              label: "Sign-in",
              text: "AutoX revokes your sessions and disconnects your sign-in methods.",
            },
            {
              label: "Vehicles",
              text: "AutoX deletes your private vehicles and their fuel, maintenance, expense, and document records.",
            },
            {
              label: "Shares",
              text: "Vehicle shares you held on other people's vehicles are revoked, shares on your own vehicles are removed, and pending invitations are cancelled.",
            },
          ],
        },
        {
          type: "p",
          text: "For full details on how we process personal data, see our ",
          link: { href: "/privacy", label: "Privacy Policy", after: "." },
        },
      ],
    },
    {
      id: "retained",
      title: "What is deleted and what is retained",
      nav: "Your data",
      blocks: [
        {
          type: "list",
          items: [
            {
              label: "Deleted when you delete your account",
              text: "AutoX removes your profile and private garage data. File deletion and Apple credential revocation can finish after your account closes.",
            },
            {
              label: "Retained",
              text: "AutoX retains records needed for billing and records that belong to an organization, such as fleet and handover history. These records can reference a scrubbed account ID.",
            },
          ],
        },
      ],
    },
    {
      id: "subscriptions",
      title: "Stop subscription renewal in your store",
      nav: "Subscriptions",
      blocks: [
        {
          type: "p",
          text: "Deleting your account does not cancel a recurring subscription. You remain responsible for cancelling any active subscription on the platform where it was purchased:",
        },
        {
          type: "list",
          items: [
            {
              label: "Google Play",
              text: "Play Store → Subscriptions → AutoX → Cancel subscription.",
            },
            {
              label: "App Store",
              text: "Settings → Apple Account → Subscriptions → AutoX → Cancel subscription.",
            },
            {
              label: "Direct payments",
              text: "Subscriptions paid with local payment methods or card are managed by us — email ",
              link: {
                ...emailLink(),
                after: " and we will cancel the subscription for you.",
              },
            },
          ],
        },
      ],
    },
    {
      id: "partial",
      title: "Delete data without closing your account",
      nav: "Partial deletion",
      blocks: [
        {
          type: "p",
          text: "You do not need to delete your entire account to remove data. Directly in the app you can:",
        },
        {
          type: "list",
          items: [
            {
              label: "Archive a vehicle",
              text: "Open the vehicle, tap Edit and choose “Archive vehicle”. The vehicle and its full history stop counting against your plan limits but remain stored.",
            },
            {
              label: "Delete a record",
              text: "Open the entry from History — fuel logs, service records and expenses can be deleted from their detail or edit screen, together with attached receipts.",
            },
            {
              label: "Delete a document",
              text: "Documents in a vehicle's vault can be deleted from the document's edit screen.",
            },
            {
              label: "By request",
              text: "If a particular deletion is not available in the app, email ",
              link: {
                ...emailLink(),
                after: ' with the subject "Data deletion".',
              },
            },
          ],
        },
      ],
    },
  ],
};
