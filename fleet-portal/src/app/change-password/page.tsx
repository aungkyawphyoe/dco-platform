"use client";

import { useFleetMessageState } from "@/i18n/message-state";
import { useFleetCopy } from "@/i18n/context";
import { LanguageToggle } from "@/components/layout/language-toggle";

import Image from "next/image";
import { useRouter } from "next/navigation";
import { useEffect, useState } from "react";
import { Button } from "@dco/ui/components/button";
import { Input } from "@dco/ui/components/input";
import { useSession } from "@/lib/auth/session-context";

export default function ChangePasswordPage() {
  const copy = useFleetCopy("changePassword");
  const router = useRouter();
  const { ready, user, passwordChangeRequired, changePassword, signOut } = useSession();
  const [currentPassword, setCurrentPassword] = useState("");
  const [newPassword, setNewPassword] = useState("");
  const [confirmPassword, setConfirmPassword] = useState("");
  const [error, setError] = useFleetMessageState("changePassword", null);
  const [pending, setPending] = useState(false);

  useEffect(() => {
    if (ready && !user) router.replace("/login");
  }, [ready, user, router]);

  if (!ready || !user) {
    return (
      <div className="flex min-h-screen items-center justify-center">
        <p className="text-sm text-ink-caption">{copy.restoringSession}</p>
      </div>
    );
  }

  async function onSubmit(e: React.FormEvent) {
    e.preventDefault();
    setError(null);
    if (newPassword !== confirmPassword) {
      setError({ key: "newPasswordsDoNotMatch" });
      return;
    }
    if (newPassword.length < 8) {
      setError({ key: "newPasswordMustBeAtLeast8Characters" });
      return;
    }
    setPending(true);
    try {
      await changePassword({ currentPassword, newPassword });
      router.replace("/");
    } catch (err) {
      setError(err instanceof Error ? err.message : { key: "passwordChangeFailed" });
      setPending(false);
    }
  }

  async function onSignOut() {
    await signOut();
    router.replace("/login");
  }

  return (
    <main className="flex min-h-screen items-center justify-center p-6">
      <div className="w-full max-w-sm">
        <div className="mb-4 flex justify-end"><LanguageToggle /></div>
        <div className="mb-8 text-center">
          <Image
            src="/autox-logo.png"
            alt=""
            width={96}
            height={96}
            className="mx-auto mb-4 size-24 rounded-lg bg-white"
            priority
          />
          <p className="font-display text-3xl font-semibold tracking-tight text-gold">
            AutoX Fleet
          </p>
          <p className="mt-2 text-sm text-ink-caption">
            {copy.youSignedInWithATemporaryPasswordSet}
          </p>
        </div>

        <form
          onSubmit={onSubmit}
          className="flex flex-col gap-5 rounded-lg border border-line-subtle bg-card p-6"
        >
          <Input
            label={copy.currentPassword}
            type="password"
            name="current-password"
            autoComplete="current-password"
            placeholder="••••••••"
            value={currentPassword}
            onChange={(e) => setCurrentPassword(e.target.value)}
            required
          />
          <Input
            label={copy.newPassword}
            type="password"
            name="new-password"
            autoComplete="new-password"
            placeholder="••••••••"
            value={newPassword}
            onChange={(e) => setNewPassword(e.target.value)}
            hint={copy.atLeast8Characters}
            required
          />
          <Input
            label={copy.confirmNewPassword}
            type="password"
            name="confirm-new-password"
            autoComplete="new-password"
            placeholder="••••••••"
            value={confirmPassword}
            onChange={(e) => setConfirmPassword(e.target.value)}
            required
          />

          {error ? (
            <p role="alert" className="rounded-md bg-danger-dim px-3 py-2 text-sm text-danger">
              {error}
            </p>
          ) : null}

          <Button type="submit" disabled={pending}>
            {pending ? copy.updating : copy.setNewPassword}
          </Button>
          {passwordChangeRequired ? (
            <p className="text-center text-xs text-ink-caption">
              {copy.fleetAccessIsLockedUntilYourPasswordIs}
            </p>
          ) : null}
          <Button type="button" variant="ghost" size="sm" onClick={onSignOut}>
            {copy.signOut}
          </Button>
        </form>
      </div>
    </main>
  );
}
