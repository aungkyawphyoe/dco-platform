"use client";

import { useFleetMessageState } from "@/i18n/message-state";
import { useFleetCopy } from "@/i18n/context";
import { LanguageToggle } from "@/components/layout/language-toggle";

import Image from "next/image";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useState } from "react";
import { Button } from "@dco/ui/components/button";
import { Input } from "@dco/ui/components/input";
import { ApiError } from "@/lib/api/errors";
import { useSession } from "@/lib/auth/session-context";

export default function LoginPage() {
  const copy = useFleetCopy("login");
  const router = useRouter();
  const { signIn } = useSession();
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useFleetMessageState("login", null);
  const [pending, setPending] = useState(false);

  async function onSubmit(e: React.FormEvent) {
    e.preventDefault();
    setError(null);
    setPending(true);
    try {
      await signIn({ email: email.trim(), password });
      router.replace("/");
    } catch (err) {
      if (err instanceof ApiError) {
        switch (err.code) {
          case "validation": setError({ key: "validation" }); break;
          case "fleet_access_required": setError({ key: "fleetAccessRequired" }); break;
          case "portal_access_restricted": setError({ key: "portalAccessRestricted" }); break;
          case "invalid_origin": setError({ key: "invalidOrigin" }); break;
          case "rate_limited": setError({ key: "rateLimited" }); break;
          case "service_unavailable": setError({ key: "authUnavailable" }); break;
          case "invalid_login_response": setError({ key: "signInFailed" }); break;
          case "unauthorized":
            setError({ key: err.status === 401 ? "invalidCredentials" : "upstreamUnavailable" });
            break;
          default:
            setError(err.message);
        }
      } else {
        setError(err instanceof Error ? err.message : { key: "signInFailed" });
      }
      setPending(false);
    }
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
            {copy.enterpriseFleetManagementOrganizationMembersOnly}
          </p>
        </div>

        <form
          onSubmit={onSubmit}
          className="flex flex-col gap-5 rounded-lg border border-line-subtle bg-card p-6"
        >
          <Input
            label={copy.email}
            type="email"
            name="email"
            autoComplete="email"
            placeholder="manager@example.com"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            required
          />
          <div className="flex flex-col gap-1">
            <Input
              label={copy.password}
              type="password"
              name="password"
              autoComplete="current-password"
              placeholder="••••••••"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              required
            />
            <Link href="/forgot-password" className="self-end rounded-sm py-2 text-sm font-medium text-link hover:underline focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-focus">
              {copy.forgotPassword}
            </Link>
          </div>

          {error ? (
            <p role="alert" className="rounded-md bg-danger-dim px-3 py-2 text-sm text-danger">
              {error}
            </p>
          ) : null}

          <Button type="submit" disabled={pending}>
            {pending ? copy.signingIn : copy.signIn}
          </Button>
        </form>
      </div>
    </main>
  );
}
