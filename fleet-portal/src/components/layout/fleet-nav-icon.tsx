import { GroupIcon, type GroupKey } from "@dco/ui/nav-icons";

const paths = {
  audit: "M3 4v5h5M3 9a9 9 0 1 1 0 6M12 7v5l3 2",
  analytics: "M3 3v18h18M7 15l4-5 4 3 5-7",
  catalog: "M4 19V5a2 2 0 0 1 2-2h14v18H6a2 2 0 0 1 0-4h14M8 7h8m-8 4h6",
  assignments: "M10 18H4v-2a4 4 0 0 1 4-4h2m2 5 3 3 5-6M13 7a3 3 0 1 1-6 0 3 3 0 0 1 6 0",
  workOrders: "M14 6a4.5 4.5 0 0 0-5.7 5.7l-5.4 5.4a2.5 2.5 0 0 0 3.6 3.5l5.4-5.4A4.5 4.5 0 0 0 18 9l-3 3-3-3 2-3z",
  inspections: "M9 5H6v16h12V5h-3M9 3h6v5H9zM9 14l2 2 4-4",
  incidents: "M12 3 2 20h20L12 3zm0 7v4m0 3h.01",
  trips: "M4 21V4m0 1c4-3 6 3 10 0v10c-4 3-6-3-10 0",
  routes: "M7 6h9a3 3 0 1 1 0 6H8a3 3 0 0 0 0 6h9M3 6a2 2 0 1 0 4 0 2 2 0 0 0-4 0m14 12a2 2 0 1 0 4 0 2 2 0 0 0-4 0",
  agreements: "M6 3h9l4 4v14H6zM14 3v5h5M9 11h6m-6 4h6m-6 3h3",
  transfers: "M3 7h17m-4-4 4 4-4 4M21 17H4m4-4-4 4 4 4",
  workshops: "M4 21V10l8-6 8 6v11M2 21h20M8 21v-7h8v7m-8-4h8",
  warranty: "M12 22s7-4 7-10V5l-7-3-7 3v7c0 6 7 10 7 10zm-3-10 2 2 4-4",
  org: "M3 21h18M5 21V9h5m0 12V3h9v18M13 7h3m-3 4h3m-3 4h3",
  sidebar: "M4 5h16v14H4zM9 5v14",
  appearance: "M12 2v2m0 16v2M2 12h2m16 0h2M5 5l1.5 1.5m11 11L19 19M19 5l-1.5 1.5m-11 11L5 19m11-7a4 4 0 1 1-8 0 4 4 0 0 1 8 0",
  chevron: "m6 9 6 6 6-6",
  close: "m6 6 12 12M18 6 6 18",
} as const;

export type FleetIconName = GroupKey | keyof typeof paths;

export function FleetNavIcon({ name, className = "size-[18px]" }: {
  name: FleetIconName;
  className?: string;
}) {
  if (name === "overview" || name === "directory" || name === "fleet" ||
      name === "submissions" || name === "configuration" || name === "data") {
    return <GroupIcon name={name} className={className} />;
  }
  return (
    <svg aria-hidden="true" viewBox="0 0 24 24" fill="none" stroke="currentColor"
      strokeWidth={1.8} strokeLinecap="round" strokeLinejoin="round" className={className}>
      <path d={paths[name]} />
    </svg>
  );
}
