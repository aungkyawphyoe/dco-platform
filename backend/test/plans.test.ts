import { PGlite } from "@electric-sql/pglite";
import { drizzle } from "drizzle-orm/pglite";
import { describe, expect, test } from "vitest";
import { applyInitSql } from "../src/db/migrate.js";
import type { Db } from "../src/db/client.js";
import * as schema from "../src/db/schema.js";
import { plans } from "../src/db/schema.js";
import { PLANS, PLAN_IDS, type Plan } from "../src/lib/plans.js";

describe("plan tiers", () => {
  test("plans table seed matches the src/lib/plans.ts registry", async () => {
    const client = new PGlite();
    await applyInitSql(client);
    const db = drizzle(client, { schema }) as unknown as Db;

    const rows = await db.select().from(plans);
    expect(rows.map((r) => r.id).sort()).toEqual([...PLAN_IDS].sort());
    for (const row of rows) {
      const def = PLANS[row.id as Plan];
      expect(def, `unknown plan id ${row.id}`).toBeDefined();
      expect(row.name).toBe(def.name);
      expect(row.vehicleLimit).toBe(def.vehicleLimit);
      expect(row.sharingLimit).toBe(def.sharingLimit);
      expect(row.storageBytes).toBe(def.storageBytes);
      expect(row.aiTier).toBe(def.aiTier);
      expect(row.priceMonthlyMmk).toBe(def.priceMonthlyMmk);
      expect(row.priceAnnualMmk).toBe(def.priceAnnualMmk);
    }

    await client.close();
  });

  test("rejects retired plan identifiers", async () => {
    const db = new PGlite();
    try {
      await applyInitSql(db);
      await expect(db.query("SELECT 'premium'::user_plan")).rejects.toThrow("invalid input value");
    } finally { await db.close(); }
  });
});
