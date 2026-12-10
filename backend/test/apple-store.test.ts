import { Environment, Status } from "@apple/app-store-server-library";
import { afterEach, expect, it, vi } from "vitest";
import { newId } from "../src/lib/crypto.js";
import { appleSubscriptionStatus, syncAppleSubscription } from "../src/lib/apple-store.js";
import { effectiveSubscription } from "../src/lib/gifts.js";
import { playSubscriptions, users } from "../src/db/schema.js";
import { createTestApp } from "./helpers.js";

let context: Awaited<ReturnType<typeof createTestApp>> | undefined;
afterEach(async () => { await context?.app.close(); context = undefined; });

it("uses Apple's grace end and removes access when approval is revoked", () => {
  const purchase = { productId: "autox_standard_annual", expiresDate: 1000 };
  expect(appleSubscriptionStatus(purchase, Status.BILLING_GRACE_PERIOD, 2000, 1))
    .toMatchObject({ state: "grace", expiresAt: new Date(2000), plan: "standard", autoRenewing: true });
  expect(appleSubscriptionStatus({ ...purchase, revocationDate: 1500 }, Status.ACTIVE, undefined, 0))
    .toMatchObject({ state: "revoked", autoRenewing: false });
});

it("binds Apple access to its original account and resolves overlap with Play", async () => {
  context = await createTestApp();
  const { db, app } = context;
  const id = newId(), another = newId(), original = "100001";
  const expiry = new Date(Date.now() + 3600000);
  await db.insert(users).values([
    { id, username: "apple-store-owner", emailVerified: true },
    { id: another, username: "other-owner", emailVerified: true },
  ]);
  const status = vi.fn(async () => ({
    productId: "autox_standard_monthly", plan: "standard" as const,
    state: "active", expiresAt: expiry, autoRenewing: true,
  }));
  const purchase = { appAccountToken: id };
  const verify = (account: string) =>
    syncAppleSubscription(db, { status }, account, Environment.PRODUCTION, original, purchase);
  await expect(verify(another)).rejects.toMatchObject({ code: "purchase_account_mismatch" });
  expect(status).not.toHaveBeenCalled();
  await expect(verify(id)).resolves.toEqual({ acknowledged: true, verified: true, entitled: true });
  await expect(verify(id)).resolves.toMatchObject({ entitled: true });
  await db.insert(playSubscriptions).values({
    purchaseToken: "play-test", userId: id, productId: "autox_lite", basePlanId: "monthly",
    plan: "lite", state: "SUBSCRIPTION_STATE_ACTIVE", expiresAt: new Date(expiry.getTime() + 3600000),
  });
  expect(await effectiveSubscription(db, id)).toMatchObject({ plan: "standard", paidEnd: expiry });
  const login = await app.inject({ method: "POST", url: "/v1/auth/signup", payload: {
    email: "sandbox@example.com", password: "TestPassword123!",
  } });
  const signed = `eyJhbGciOiJub25lIn0.${Buffer.from(JSON.stringify({ environment: "Sandbox" })).toString("base64url")}.sig`;
  const response = await app.inject({ method: "POST", url: "/v1/me/apple-purchases",
    headers: { authorization: `Bearer ${login.json().access_token}` },
    payload: { signed_transaction: signed },
  });
  expect(response.statusCode).toBe(403);
});
