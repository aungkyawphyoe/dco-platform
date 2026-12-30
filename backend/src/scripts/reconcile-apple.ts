import { auditIntegration } from "../db/audit-context.js";
import { Environment } from "@apple/app-store-server-library";
import { gte } from "drizzle-orm";
import { loadEnv } from "../config/env.js";
import { connectPgDb } from "../db/client.js";
import { appleSubscriptions } from "../db/schema.js";
import { AppleStoreGateway, appleSandboxAllowed, appleStoreConfigured, syncAppleSubscription } from "../lib/apple-store.js";

const env = loadEnv();
if (!appleStoreConfigured(env)) throw new Error("Apple billing must be configured");
const { db, pool } = connectPgDb(env.DATABASE_URL);
let checked = 0, failures = 0;
try {
  const production = new AppleStoreGateway(env, Environment.PRODUCTION);
  const sandbox = new AppleStoreGateway(env, Environment.SANDBOX);
  const rows = await db.select().from(appleSubscriptions)
    .where(gte(appleSubscriptions.expiresAt, new Date(Date.now() - 60 * 86400000)));
  for (const row of rows) {
    const test = row.environment === Environment.SANDBOX;
    if (test && !appleSandboxAllowed(env, row.userId)) continue;
    checked++;
    try {
      await auditIntegration(() => syncAppleSubscription(db, test ? sandbox : production, row.userId,
        test ? Environment.SANDBOX : Environment.PRODUCTION, row.originalTransactionId));
    } catch { failures++; }
  }
  console.log(JSON.stringify({ checked, failures }));
} finally { await pool.end(); }
if (failures) process.exitCode = 1;
