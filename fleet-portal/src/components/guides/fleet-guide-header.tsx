"use client";

import { useEffect, useRef, useState, type ComponentProps } from "react";
import { PageHeader } from "@dco/ui/components/page-header";
import { ServiceDialog } from "@/components/maintenance/service-dialog";
import { fleetGuides } from "./fleet-guides";

type GuideKey = keyof typeof fleetGuides;

export function FleetGuideHeader({
  guide,
  title,
  ...header
}: ComponentProps<typeof PageHeader> & { guide: GuideKey }) {
  return <PageHeader {...header} title={title} titleAccessory={<FleetGuideButton guide={guide} title={title} />} />;
}

export function FleetGuideButton({ guide, title }: { guide: GuideKey; title: string }) {
  const [open, setOpen] = useState(false);
  const trigger = useRef<HTMLButtonElement>(null);
  const restoreFocus = useRef(false);
  const content = fleetGuides[guide];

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
        aria-label={`User guide for ${title}`}
        aria-haspopup="dialog"
        title={`User guide for ${title}`}
        onClick={() => setOpen(true)}
        className="inline-flex size-10 shrink-0 items-center justify-center rounded-md text-ink-muted hover:bg-panel hover:text-gold focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-focus"
      >
        <svg aria-hidden="true" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round">
          <circle cx="12" cy="12" r="9" />
          <path d="M12 11v5m0-8h.01" />
        </svg>
      </button>
      {open && (
        <ServiceDialog title={`${title} user guide`} description={content.overview}
          onClose={() => {
            restoreFocus.current = true;
            setOpen(false);
          }}>
          <div
            role="region"
            aria-label="Guide instructions"
            tabIndex={0}
            className="max-w-prose space-y-5 text-sm leading-relaxed text-ink-muted focus-visible:outline-2 focus-visible:outline-offset-4 focus-visible:outline-focus"
          >
            {content.tasks.map((task) => (
              <section key={task.title}>
                <h3 className="font-display text-base font-semibold text-ink">{task.title}</h3>
                <ol className="mt-2 list-decimal space-y-2 pl-5 marker:font-semibold marker:text-gold">
                  {task.steps.map((step) => <li key={step} className="pl-1">{step}</li>)}
                </ol>
              </section>
            ))}
            {content.note && <p className="border-t border-line pt-4">{content.note}</p>}
          </div>
        </ServiceDialog>
      )}
    </>
  );
}
