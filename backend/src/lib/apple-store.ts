import {
  AppStoreServerAPIClient, Environment, SignedDataVerifier, Status,
  type JWSTransactionDecodedPayload,
} from "@apple/app-store-server-library";
import { and, eq } from "drizzle-orm";
import { decodeJwt } from "jose";
import type { Env } from "../config/env.js";
import type { Db } from "../db/client.js";
import { appleSubscriptions, playSubscriptions, users } from "../db/schema.js";
import { AppError } from "./errors.js";

export const APPLE_PRODUCTS = new Map<string, "lite" | "standard">([
  ["autox_lite_monthly", "lite"],
  ["autox_lite_annual", "lite"],
  ["autox_standard_monthly", "standard"],
  ["autox_standard_annual", "standard"],
]);

export type AppleEnvironment = Environment.PRODUCTION | Environment.SANDBOX;

export function appleStoreConfigured(env: Env) {
  return Boolean(env.APPLE_STORE_KEY && env.APPLE_STORE_KEY_ID && env.APPLE_STORE_ISSUER_ID &&
    env.APPLE_STORE_ROOT_CERTIFICATES && env.APPLE_APP_ID);
}

export function appleSandboxAllowed(env: Env, userId: string) {
  return env.APPLE_SANDBOX_USER_IDS.split(",").map(id => id.trim()).includes(userId);
}

function appleEnvironment(value: unknown): AppleEnvironment {
  if (value === Environment.PRODUCTION || value === Environment.SANDBOX) return value;
  throw new AppError(400, "invalid_apple_payload", "Unsupported Apple transaction environment");
}

function untrustedPayload(signed: string) {
  try { return decodeJwt(signed); }
  catch { throw new AppError(400, "invalid_apple_payload", "Invalid Apple purchase data"); }
}

export function transactionEnvironment(signed: string) {
  return appleEnvironment(untrustedPayload(signed).environment);
}

export class AppleStoreGateway {
  private readonly verifier: SignedDataVerifier;
  private readonly client: AppStoreServerAPIClient;
  constructor(env: Env, environment: AppleEnvironment) {
    const key = env.APPLE_STORE_KEY, keyId = env.APPLE_STORE_KEY_ID, issuer = env.APPLE_STORE_ISSUER_ID;
    const roots = env.APPLE_STORE_ROOT_CERTIFICATES;
    const appId = env.APPLE_APP_ID;
    if (!key || !keyId || !issuer || !roots || !appId) {
      throw new AppError(503, "billing_unavailable", "App Store billing is unavailable");
    }
    this.verifier = new SignedDataVerifier(
      roots.split(",").map(root => Buffer.from(root.trim(), "base64")),
      true, environment, env.APPLE_BUNDLE_ID, environment === Environment.PRODUCTION ? appId : undefined,
    );
    this.client = new AppStoreServerAPIClient(
      key.replace(/\\n/g, "\n"), keyId, issuer, env.APPLE_BUNDLE_ID, environment,
    );
  }

  async transaction(signed: string) {
    try { return await this.verifier.verifyAndDecodeTransaction(signed); }
    catch { throw new AppError(400, "invalid_apple_payload", "Could not verify Apple purchase data"); }
  }

  async notification(signed: string) {
    try { return await this.verifier.verifyAndDecodeNotification(signed); }
    catch { throw new AppError(503, "apple_notification_unverified", "Could not verify Apple notification"); }
  }

  async status(originalId: string) {
    try {
      const result = await this.client.getAllSubscriptionStatuses(originalId);
      const latest = result.data?.flatMap(group => group.lastTransactions ?? [])
        .find(item => item.originalTransactionId === originalId);
      if (!latest?.signedTransactionInfo || !latest.signedRenewalInfo) throw new Error();
      const transaction = await this.verifier.verifyAndDecodeTransaction(latest.signedTransactionInfo);
      const renewal = await this.verifier.verifyAndDecodeRenewalInfo(latest.signedRenewalInfo);
      if (transaction.originalTransactionId !== originalId || renewal.originalTransactionId !== originalId) throw new Error();
      return appleSubscriptionStatus(transaction, latest.status, renewal.gracePeriodExpiresDate, renewal.autoRenewStatus);
    } catch {
      throw new AppError(503, "verification_pending", "Could not refresh App Store subscription status");
    }
  }
}

export function appleSubscriptionStatus(
  transaction: JWSTransactionDecodedPayload,
  status: number | undefined,
  graceEnd: number | undefined,
  autoRenewStatus: number | undefined,
) {
  const productId = transaction.productId ?? "";
  const plan = APPLE_PRODUCTS.get(productId);
  const expiry = status === Status.BILLING_GRACE_PERIOD ? graceEnd : transaction.expiresDate;
  if (!plan || !expiry || !Number.isFinite(expiry)) throw new Error("Invalid Apple subscription status");
  const state = transaction.revocationDate || status === Status.REVOKED ? "revoked"
    : status === Status.ACTIVE ? "active"
    : status === Status.BILLING_GRACE_PERIOD ? "grace"
    : status === Status.BILLING_RETRY ? "billing_retry"
    : "expired";
  return { productId, plan, state, expiresAt: new Date(expiry), autoRenewing: autoRenewStatus === 1 };
}

export async function syncAppleSubscription(
  db: Db,
  gateway: Pick<AppleStoreGateway, "status">,
  userId: string,
  environment: AppleEnvironment,
  originalId: string,
  purchase?: JWSTransactionDecodedPayload,
) {
  return db.transaction(async tx => {
    const [user] = await tx.select({ status: users.status }).from(users).where(eq(users.id, userId)).for("update");
    if (user?.status !== "active") throw new AppError(403, "forbidden", "Account is unavailable");
    const key = and(eq(appleSubscriptions.environment, environment), eq(appleSubscriptions.originalTransactionId, originalId));
    const [existing] = await tx.select().from(appleSubscriptions).where(key);
    const token = purchase?.appAccountToken?.toLowerCase();
    if ((existing && existing.userId !== userId) ||
      (token && token !== userId.toLowerCase()) ||
      (!existing && token !== userId.toLowerCase())) {
      throw new AppError(409, "purchase_account_mismatch", "Purchase belongs to another account");
    }
    const status = await gateway.status(originalId);
    const values = { ...status, updatedAt: new Date() };
    if (existing) {
      await tx.update(appleSubscriptions).set(values).where(key);
    } else {
      await tx.insert(appleSubscriptions).values({ userId, environment, originalTransactionId: originalId, ...values });
    }
    if (purchase) {
      await tx.update(users).set({ appleCheckoutPendingUntil: null }).where(eq(users.id, userId));
    }
    return {
      verified: true,
      acknowledged: true,
      entitled: (status.state === "active" || status.state === "grace") && status.expiresAt > new Date(),
    };
  });
}

export async function hasUnresolvedStoreSubscription(db: Db, userId: string, now = new Date()) {
  const [user] = await db.select({ pendingUntil: users.appleCheckoutPendingUntil }).from(users).where(eq(users.id, userId));
  if (user?.pendingUntil && user.pendingUntil > now) return true;
  const play = await db.select().from(playSubscriptions).where(eq(playSubscriptions.userId, userId));
  if (play.some(row => !["SUBSCRIPTION_STATE_EXPIRED", "SUBSCRIPTION_STATE_PENDING_PURCHASE_CANCELED", "REPLACED"].includes(row.state) &&
    (row.expiresAt > now || ["SUBSCRIPTION_STATE_ON_HOLD", "SUBSCRIPTION_STATE_PAUSED", "SUBSCRIPTION_STATE_PENDING"].includes(row.state)))) return true;
  const apple = await db.select().from(appleSubscriptions).where(eq(appleSubscriptions.userId, userId));
  return apple.some(row => row.state === "billing_retry" ||
    ((row.state === "active" || row.state === "grace") && row.expiresAt > now));
}

export function publicAppleSubscription(row: typeof appleSubscriptions.$inferSelect) {
  return { product_id: row.productId, plan: row.plan, state: row.state,
    expires_at: row.expiresAt.toISOString(), auto_renewing: row.autoRenewing };
}
