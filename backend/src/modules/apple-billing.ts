import { Environment } from "@apple/app-store-server-library";
import { and, eq, sql } from "drizzle-orm";
import type { FastifyPluginAsync } from "fastify";
import { z } from "zod";
import { appleSubscriptions, users } from "../db/schema.js";
import {
  APPLE_PRODUCTS, AppleStoreGateway, appleSandboxAllowed, appleStoreConfigured,
  hasUnresolvedStoreSubscription, syncAppleSubscription, transactionEnvironment,
} from "../lib/apple-store.js";
import { AppError } from "../lib/errors.js";
import { effectiveSubscription } from "../lib/gifts.js";
import { assertPersonalGarageAllowed } from "../lib/personal-garage.js";
import { subscriberTerms, termStatus } from "../lib/subscriptions.js";
import { authLimit } from "./account-security.js";
import { requireOwner } from "./auth.js";

export const appleBillingPlugin: FastifyPluginAsync = async app => {
  const enabled = () => app.env.APPLE_BILLING_ENABLED === "on" &&
    appleStoreConfigured(app.env) && Boolean(app.env.LICENSE_ED25519_KEY);
  const gateways = new Map<Environment, AppleStoreGateway>();
  const gateway = (environment: Environment.PRODUCTION | Environment.SANDBOX) => {
    let instance = gateways.get(environment);
    if (!instance) {
      instance = new AppleStoreGateway(app.env, environment);
      gateways.set(environment, instance);
    }
    return instance;
  };
  app.get("/me/apple-billing", async request => {
    requireOwner(request);
    const userId = request.authUser!.sub;
    await assertPersonalGarageAllowed(app.db, userId);
    const { user, plan, apple } = await effectiveSubscription(app.db, userId);
    const reserved = (await subscriberTerms(app.db, "user", userId))
      .some(term => ["scheduled", "active", "grace"].includes(termStatus(term)));
    return { pending: Boolean(user.appleCheckoutPendingUntil && user.appleCheckoutPendingUntil > new Date()), enabled: enabled(), account_id: userId, package_name: app.env.APPLE_BUNDLE_ID,
      license_kid: app.env.LICENSE_KID, products: [...APPLE_PRODUCTS.keys()],
      can_purchase: enabled() && user.emailVerified && plan === "free" && !apple && !reserved &&
        !await hasUnresolvedStoreSubscription(app.db, userId) };
  });
  app.post("/me/apple-billing/pending", async (request, reply) => {
    requireOwner(request);
    const userId = request.authUser!.sub;
    await assertPersonalGarageAllowed(app.db, userId);
    await authLimit(app.db, `apple-pending:${userId}`, 15, 600);
    // StoreKit supplies a signed transaction only after approval. This marker only blocks sales.
    await app.db.update(users).set({
      appleCheckoutPendingUntil: sql`CASE WHEN ${users.appleCheckoutPendingUntil} > now()
        THEN ${users.appleCheckoutPendingUntil} ELSE now() + interval '24 hours' END`,
    }).where(and(eq(users.id, userId), eq(users.status, "active")));
    return reply.code(204).send();
  });
  app.post("/me/apple-purchases", async request => {
    requireOwner(request);
    const userId = request.authUser!.sub;
    await assertPersonalGarageAllowed(app.db, userId);
    await authLimit(app.db, `apple-verify:${userId}`, 60, 600);
    const { signed_transaction: signed } = z.object({ signed_transaction: z.string().min(1).max(22000) }).strict().parse(request.body);
    const environment = transactionEnvironment(signed);
    if (environment === Environment.SANDBOX && !appleSandboxAllowed(app.env, userId)) {
      throw new AppError(403, "billing_unavailable", "Sandbox purchases require a test account");
    }
    const store = gateway(environment);
    const purchase = await store.transaction(signed);
    if (!purchase.originalTransactionId || !APPLE_PRODUCTS.has(purchase.productId ?? "")) {
      throw new AppError(400, "invalid_apple_payload", "Unknown App Store product");
    }
    return syncAppleSubscription(app.db, store, userId, environment, purchase.originalTransactionId, purchase);
  });
  app.post("/billing/app-store/notifications/:environment", { config: { public: true } }, async (request, reply) => {
    const route = z.object({ environment: z.enum(["production", "sandbox"]) }).parse(request.params);
    const environment = route.environment === "production" ? Environment.PRODUCTION : Environment.SANDBOX;
    const { signedPayload } = z.object({ signedPayload: z.string().min(1).max(90000) }).parse(request.body);
    const store = gateway(environment);
    const notification = await store.notification(signedPayload);
    if (notification.data?.signedTransactionInfo) {
      const purchase = await store.transaction(notification.data.signedTransactionInfo);
      if (purchase.originalTransactionId) {
        const [row] = await app.db.select().from(appleSubscriptions).where(and(
          eq(appleSubscriptions.environment, environment),
          eq(appleSubscriptions.originalTransactionId, purchase.originalTransactionId),
        ));
        if (row && (environment === Environment.PRODUCTION || appleSandboxAllowed(app.env, row.userId))) {
          await syncAppleSubscription(app.db, store, row.userId, environment, row.originalTransactionId);
        }
      }
    }
    return reply.code(204).send();
  });
};
