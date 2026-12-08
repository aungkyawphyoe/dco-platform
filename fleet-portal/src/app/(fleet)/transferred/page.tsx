"use client";

import { formatMessage } from "@/i18n/format";
import { useFleetCopy } from "@/i18n/context";
import { FleetGuideHeader } from "@/components/guides/fleet-guide-header";
import { Card } from "@dco/ui/components/card";
import { EmptyState } from "@dco/ui/components/empty-state";
import { SkeletonTable } from "@dco/ui/components/skeleton";
import { SectionHeading } from "@dco/ui/components/section-heading";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeadCell,
  TableRow,
} from "@dco/ui/components/table";
import { useTransferred } from "@/lib/api/hooks";
import { useOrgId } from "@/lib/auth/session-context";
import { formatDateTime } from "@dco/ui/lib/format";

export default function TransferredPage() {
  const copy = useFleetCopy("transferred");
  const orgId = useOrgId();
  const { data, isLoading } = useTransferred(orgId);
  const items = data?.items ?? [];

  return (
    <div className="flex flex-col gap-6">
      <FleetGuideHeader guide="transfers"
        title={copy.transfers}
        meta={items.length ? formatMessage(copy.vehicles, { length: String(items.length) }) : undefined}
        description={copy.readOnlyAuditOfVehiclesTransferredOutOf}
      />

      <Card>
        <SectionHeading title={copy.transferLog} count={items.length} />
        {isLoading ? (
          <div className="p-5">
            <SkeletonTable rows={4} cols={5} />
          </div>
        ) : items.length === 0 ? (
          <EmptyState
            title={copy.noTransfers}
            description={copy.showroomTransfersToBuyersAppearHereWithWarranty}
          />
        ) : (
          <Table>
            <TableHead>
              <TableRow>
                <TableHeadCell>{copy.vehicle}</TableHeadCell>
                <TableHeadCell>{copy.plate}</TableHeadCell>
                <TableHeadCell>{copy.transferred}</TableHeadCell>
                <TableHeadCell>{copy.warranty}</TableHeadCell>
                <TableHeadCell>{copy.transferredBy}</TableHeadCell>
              </TableRow>
            </TableHead>
            <TableBody>
              {items.map((item) => (
                <TableRow key={item.id}>
                  <TableCell>
                    <p className="text-ink">{item.vehicle.name ?? copy.historicalVehicle}</p>
                    <p className="text-xs text-ink-caption">
                      {item.vehicle.year} {item.vehicle.make} {item.vehicle.model}
                    </p>
                  </TableCell>
                  <TableCell className="font-mono text-xs">{item.vehicle.plate ?? copy.unavailable}</TableCell>
                  <TableCell className="font-mono text-xs text-ink-caption">
                    {item.transferred_at ? formatDateTime(item.transferred_at) : "—"}
                  </TableCell>
                  <TableCell className="font-mono text-xs text-ink-caption">
                    {item.warranty_instance_id ? item.warranty_instance_id.slice(0, 8) : "—"}
                  </TableCell>
                  <TableCell className="font-mono text-xs text-ink-caption">
                    {item.transferred_by.slice(0, 8)}
                  </TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
        )}
      </Card>
    </div>
  );
}
