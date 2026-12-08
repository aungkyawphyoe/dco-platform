"use client";

import { useFleetCopy } from "@/i18n/context";
import { formatMessage } from "@/i18n/format";
import { useEffect, useRef, useState, type ComponentProps } from "react";
import { PageHeader } from "@dco/ui/components/page-header";
import { ServiceDialog } from "@/components/maintenance/service-dialog";
import type { Dictionary } from "@/i18n/types";

type GuideKey = keyof Dictionary["guides"];

export function FleetGuideHeader({
  guide,
  title,
  ...header
}: ComponentProps<typeof PageHeader> & { guide: GuideKey }) {
  const common = useFleetCopy("common");
  return <PageHeader backLabel={common.back} {...header} title={title} titleAccessory={<FleetGuideButton guide={guide} title={title} />} />;
}

export function FleetGuideButton({ guide, title }: { guide: GuideKey; title: string }) {
  const copy = useFleetCopy("fleetGuideHeader");
  const [open, setOpen] = useState(false);
  const trigger = useRef<HTMLButtonElement>(null);
  const restoreFocus = useRef(false);
  const guides = useFleetCopy("guides");
  const content = guides[guide];

  useEffect(() => {
    if (!open && restoreFocus.current) {
      restoreFocus.current = false;
      trigger.current?.focus();
    }
  }, [open]);

  return (
    <>
      <button
        ref={trigger}
        type="button"
        data-fleet-guide-trigger
        aria-label={formatMessage(copy.userGuideFor, { title: String(title) })}
        aria-haspopup="dialog"
        title={formatMessage(copy.userGuideFor, { title: String(title) })}
        onClick={() => setOpen(true)}
        className="inline-flex size-10 shrink-0 items-center justify-center rounded-md text-ink-muted hover:bg-panel hover:text-gold focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-focus"
      >
        <svg aria-hidden="true" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round">
          <circle cx="12" cy="12" r="9" />
          <path d="M12 11v5m0-8h.01" />
        </svg>
      </button>
      {open && (
        <ServiceDialog title={formatMessage(copy.userGuide, { title: String(title) })} description={content.overview}
          onClose={() => {
            restoreFocus.current = true;
            setOpen(false);
          }}>
          <div
            role="region"
            aria-label={copy.guideInstructions}
            tabIndex={0}
            className="max-w-prose space-y-5 text-sm leading-relaxed text-ink-muted focus-visible:outline-2 focus-visible:outline-offset-4 focus-visible:outline-focus"
          >
            {content.tasks.map((task, index) => (
              <section key={index}>
                <h3 className="font-display text-base font-semibold text-ink">{task.title}</h3>
                <ol className="mt-2 list-decimal space-y-2 pl-5 marker:font-semibold marker:text-gold">
                  {task.steps.map((step, index) => <li key={index} className="pl-1">{step}</li>)}
                </ol>
              </section>
            ))}
            {"note" in content && content.note && <p className="border-t border-line pt-4">{content.note}</p>}
          </div>
        </ServiceDialog>
      )}
    </>
  );
}
