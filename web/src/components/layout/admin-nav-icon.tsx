import { GroupIcon } from "@dco/ui/nav-icons";

const paths = {
  audit: "M3 4v5h5M3 9a9 9 0 1 1 0 6M12 7v5l3 2",
  partners: "M3 21V10l2-6h14l2 6v11H3zM2 10h20M8 21v-6h8v6",
  promotions: "M3 12V3h9l9 9-9 9-9-9zM7 7h.01M10 15l5-5M10 10h.01M15 15h.01",
  subscriptions: "M3 5h18v14H3zM3 10h18M7 15h4",
  pricing: "M4 3h16v18l-4-2-4 2-4-2-4 2V3zM8 8h8M8 12h8M8 16h4",
  catalog: "M4 19V5a2 2 0 0 1 2-2h14v18H6a2 2 0 0 1 0-4h14M8 7h8m-8 4h6",
  mobile: "M7 2h10a2 2 0 0 1 2 2v16a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2zM10 18h4M12 14V6m-3 3 3-3 3 3",
  org: "M3 21h18M5 21V9h5m0 12V3h9v18M13 7h3m-3 4h3m-3 4h3",
  sidebar: "M4 5h16v14H4zM9 5v14",
  appearance: "M12 2v2m0 16v2M2 12h2m16 0h2M5 5l1.5 1.5m11 11L19 19M19 5l-1.5 1.5m-11 11L5 19m11-7a4 4 0 1 1-8 0 4 4 0 0 1 8 0",
  chevron: "m6 9 6 6 6-6",
  close: "m6 6 12 12M18 6 6 18",
} as const;

export type AdminIconName = "overview" | "directory" | keyof typeof paths;

export function AdminNavIcon({ name, className = "size-[18px]" }: {
  name: AdminIconName;
  className?: string;
}) {
  if (name === "overview" || name === "directory") {
    return <GroupIcon name={name} className={className} />;
  }
  return (
    <svg aria-hidden="true" viewBox="0 0 24 24" fill="none" stroke="currentColor"
      strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round" className={className}>
      <path d={paths[name]} />
    </svg>
  );
}
