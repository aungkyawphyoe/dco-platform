"use client";

import Image from "next/image";
import Link from "next/link";
import { useEffect, useRef, useState, type FormEvent } from "react";
import { z } from "zod";
import { Button } from "@dco/ui/components/button";
import { Card } from "@dco/ui/components/card";
import { Input } from "@dco/ui/components/input";
import { parseApiError } from "@/lib/api/errors";

const challengeSchema = z.object({
  challenge_id: z.uuid(),
  resend_after: z.number().int().nonnegative(),
});

type Step = { kind: "email" } | { kind: "code"; challengeId: string; resendAt: number } | { kind: "done" };

export default function ForgotPasswordPage() {
  const [step, setStep] = useState<Step>({ kind: "email" });
  const [email, setEmail] = useState("");
  const [code, setCode] = useState("");
  const [password, setPassword] = useState("");
  const [confirmation, setConfirmation] = useState("");
  const [remaining, setRemaining] = useState(0);
  const [pending, setPending] = useState<"sending" | "resetting" | null>(null);
  const [error, setError] = useState<string | null>(null);
  const completed = useRef<HTMLAnchorElement>(null);
  const resendAt = step.kind === "code" ? step.resendAt : 0;

  useEffect(() => {
    if (!resendAt) return;
    const timer = window.setInterval(() => {
      const seconds = Math.max(0, Math.ceil((resendAt - Date.now()) / 1000));
      setRemaining(seconds);
      if (!seconds) window.clearInterval(timer);
    }, 1000);
    return () => window.clearInterval(timer);
  }, [resendAt]);

  useEffect(() => {
    if (step.kind === "done") completed.current?.focus();
  }, [step.kind]);

  async function sendCode(event?: FormEvent<HTMLFormElement>) {
    event?.preventDefault();
    setError(null);
    setPending("sending");
    try {
      const response = await fetch("/api/auth/recovery", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ step: "request", email: email.trim() }),
      });
      if (!response.ok) throw await parseApiError(response);
      const result = challengeSchema.safeParse(await response.json());
      if (!result.success) throw new Error("Could not request a code. Try again shortly.");
      const { challenge_id, resend_after } = result.data;
      setCode("");
      setRemaining(resend_after);
      setStep({ kind: "code", challengeId: challenge_id, resendAt: Date.now() + resend_after * 1000 });
    } catch (failure) {
      setError(failure instanceof Error ? failure.message : "Could not request a code.");
    } finally {
      setPending(null);
    }
  }

  async function resetPassword(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (step.kind !== "code") return;
    if (password !== confirmation) {
      setError("The new passwords do not match.");
      return;
    }
    setError(null);
    setPending("resetting");
    try {
      const response = await fetch("/api/auth/recovery", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ step: "confirm", challenge_id: step.challengeId, code, password }),
      });
      if (!response.ok) throw await parseApiError(response);
      setPassword("");
      setConfirmation("");
      setCode("");
      setStep({ kind: "done" });
    } catch (failure) {
      setError(failure instanceof Error ? failure.message : "Could not reset the password.");
    } finally {
      setPending(null);
    }
  }

  const errorMessage = error && (
    <p role="alert" className="rounded-md bg-danger-dim px-3 py-2 text-sm text-danger">{error}</p>
  );

  return (
    <main className="flex min-h-screen items-center justify-center p-6">
      <div className="w-full max-w-sm">
        <header className="mb-8 text-center">
          <Image src="/autox-logo.png" alt="AutoX Fleet" width={96} height={96} priority className="mx-auto mb-4 size-24 rounded-lg bg-white" />
          <h1 className="font-display text-3xl font-semibold tracking-tight text-gold">
            {step.kind === "done" ? "Password reset" : "Reset your password"}
          </h1>
          <p className="mt-2 text-sm text-ink-caption" role="status">
            {step.kind === "email" && "Enter your Fleet Portal email to request a recovery code."}
            {step.kind === "code" && <>If an account can be recovered, a six-digit code will arrive at <span className="break-all font-medium text-ink">{email.trim()}</span>.</>}
            {step.kind === "done" && "You can now sign in with your new password."}
          </p>
        </header>

        <Card className="flex flex-col gap-4 p-6">
          {step.kind === "email" && (
            <form onSubmit={sendCode} className="flex flex-col gap-4">
              <Input label="Email" type="email" name="email" autoComplete="email" maxLength={254} value={email}
                onChange={event => setEmail(event.target.value)} required />
              {errorMessage}
              <Button type="submit" disabled={!!pending}>{pending ? "Requesting code…" : "Send recovery code"}</Button>
            </form>
          )}
          {step.kind === "code" && (
            <form onSubmit={resetPassword} className="flex flex-col gap-4">
              <Input key={step.challengeId} autoFocus label="Recovery code" name="code" autoComplete="one-time-code" inputMode="numeric"
                pattern="[0-9]{6}" maxLength={6} value={code} onChange={event => setCode(event.target.value.replace(/\D/g, ""))} required />
              <Input label="New password" type="password" name="new-password" autoComplete="new-password" value={password}
                onChange={event => setPassword(event.target.value)} minLength={8} maxLength={128} hint="At least 8 characters" required />
              <Input label="Confirm new password" type="password" name="confirm-password" autoComplete="new-password" value={confirmation}
                onChange={event => setConfirmation(event.target.value)} minLength={8} maxLength={128} required />
              {errorMessage}
              <Button type="submit" disabled={!!pending}>{pending === "resetting" ? "Resetting password…" : "Reset password"}</Button>
              <div className="flex flex-wrap justify-between gap-2">
                <Button type="button" variant="ghost" size="sm" disabled={!!pending || remaining > 0} onClick={() => void sendCode()}>
                  {pending === "sending" ? "Requesting code…" : remaining ? `Resend code (${remaining}s)` : "Resend code"}
                </Button>
                <Button type="button" variant="ghost" size="sm" disabled={!!pending} onClick={() => {
                  setError(null);
                  setPassword("");
                  setConfirmation("");
                  setStep({ kind: "email" });
                }}>
                  Change email
                </Button>
              </div>
            </form>
          )}
          <Link href="/login" ref={completed} className="self-center rounded-sm py-2 text-center text-sm font-medium text-link hover:underline focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-focus">
            {step.kind === "done" ? "Sign in" : "Back to sign in"}
          </Link>
        </Card>
      </div>
    </main>
  );
}
