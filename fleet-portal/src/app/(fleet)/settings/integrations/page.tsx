import { ErpIntegrations } from "./erp-integrations";

export default async function Page({ searchParams }: { searchParams: Promise<{ view?: string }> }) {
  return <ErpIntegrations reference={(await searchParams).view === "reference"} />;
}
