"use client";

import type { ComponentProps } from "react";
import { Modal } from "@dco/ui/components/modal";
import { useFleetCopy } from "@/i18n/context";

export function FleetModal(props: ComponentProps<typeof Modal>) {
  const labels = useFleetCopy("common");
  return <Modal confirmLabel={labels.confirm} cancelLabel={labels.cancel} workingLabel={labels.working} {...props} />;
}
