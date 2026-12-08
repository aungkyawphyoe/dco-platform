"use client";

import { useEffect, useId, useRef } from "react";
import { Button } from "./button";

export function Modal({
  open,
  onClose,
  title,
  children,
  confirmLabel = "Confirm",
  cancelLabel = "Cancel",
  workingLabel = "Working...",
  onConfirm,
  onSubmit,
  destructive = false,
  loading = false,
  footer,
  wide = false,
}: {
  open: boolean;
  onClose: () => void;
  title: string;
  children: React.ReactNode;
  confirmLabel?: string;
  cancelLabel?: string;
  workingLabel?: string;
  onConfirm?: () => void;
  onSubmit?: () => void;
  destructive?: boolean;
  loading?: boolean;
  footer?: React.ReactNode;
  wide?: boolean;
}) {
  const overlayRef = useRef<HTMLDivElement>(null);
  const panelRef = useRef<HTMLDivElement>(null);
  const titleId = useId();

  useEffect(() => {
    if (!open) return;
    const previous = document.activeElement;
    const overflow = document.body.style.overflow;
    document.body.style.overflow = "hidden";
    if (!panelRef.current?.contains(document.activeElement)) panelRef.current?.focus();
    return () => {
      document.body.style.overflow = overflow;
      if (previous instanceof HTMLElement) previous.focus();
    };
  }, [open]);

  if (!open) return null;

  return (
    <div
      ref={overlayRef}
      className="fixed inset-0 z-50 flex items-center justify-center bg-overlay"
      onClick={(e) => {
        if (e.target === overlayRef.current) onClose();
      }}
    >
      <div ref={panelRef} role="dialog" aria-modal="true" aria-labelledby={titleId} tabIndex={-1}
        onKeyDown={(event) => {
          if (event.key === "Escape") {
            event.stopPropagation();
            onClose();
          }
          if (event.key !== "Tab") return;
          const controls = [...event.currentTarget.querySelectorAll<HTMLElement>(
            'a[href], button, input, select, textarea, [tabindex]',
          )].filter((element) => element.tabIndex >= 0 && !element.matches(":disabled") && element.getClientRects().length > 0);
          const first = controls[0];
          const last = controls.at(-1);
          const active = document.activeElement;
          if (!first || (event.shiftKey && (active === first || active === event.currentTarget)) || (!event.shiftKey && active === last)) {
            event.preventDefault();
            (event.shiftKey ? last : first)?.focus();
          }
        }}
        className={`mx-4 flex max-h-[calc(100dvh-2rem)] w-full flex-col rounded-lg border border-line-subtle bg-card p-6 shadow-xl ${wide ? "max-w-3xl" : "max-w-md"}`}>
        <h2 id={titleId} className="shrink-0 font-display text-lg font-semibold text-ink">
          {title}
        </h2>
        <div className="mt-4 min-h-0 overflow-y-auto text-sm text-ink-muted">{children}</div>
        {footer ? (
          <div className="mt-6 shrink-0">{footer}</div>
        ) : (
          <div className="mt-6 flex shrink-0 justify-end gap-3">
            <Button variant="secondary" size="sm" onClick={onClose}>
              {cancelLabel}
            </Button>
            <Button
              variant={destructive ? "destructive" : "primary"}
              size="sm"
              onClick={onSubmit ?? onConfirm}
              disabled={loading}
            >
              {loading ? workingLabel : confirmLabel}
            </Button>
          </div>
        )}
      </div>
    </div>
  );
}
