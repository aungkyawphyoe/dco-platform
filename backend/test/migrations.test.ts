import { PGlite } from "@electric-sql/pglite";
import { describe, expect, test } from "vitest";
import { applyInitSql } from "../src/db/migrate.js";

describe("migrations", () => {
  test("apply cleanly twice so every boot is a no-op", async () => {
    const client = new PGlite();
    await expect(applyInitSql(client)).resolves.toBeUndefined();
    await expect(applyInitSql(client)).resolves.toBeUndefined();

    const history = await client.query("SELECT version, name FROM schema_migrations ORDER BY version");
    expect(history.rows[0]).toEqual({ version: 0, name: "0000_baseline.sql" });

    // The family tables must be gone, the share tables must remain.
    const gone = await client.query<{ regclass: string | null }>(
      "SELECT to_regclass('family_memberships') AS regclass",
    );
    expect(gone.rows[0].regclass).toBeNull();

    const present = await client.query<{ regclass: string | null }>(
      "SELECT to_regclass('vehicle_shares') AS regclass",
    );
    expect(present.rows[0].regclass).not.toBeNull();

    await client.close();
  });
});

test("rejects untracked data without stamping or dropping it", async () => {
  const db = new PGlite();
  try {
    await db.exec("CREATE TABLE keep_me(id integer); INSERT INTO keep_me VALUES (42)");
    await expect(applyInitSql(db)).rejects.toThrow("Untracked database");
    expect((await db.query("SELECT id, to_regclass('schema_migrations') AS ledger FROM keep_me")).rows)
      .toEqual([{ id: 42, ledger: null }]);
  } finally { await db.close(); }
});

test("rejects changed history and rolls back incomplete setup", async () => {
  const db = new PGlite();
  try {
    await expect(applyInitSql({
      query: (sql, params) => db.query(sql, params),
      exec: sql => sql.includes("INSERT INTO plans") ? db.exec("SELECT 1/0") : db.exec(sql),
    })).rejects.toThrow("division by zero");
    expect((await db.query("SELECT to_regclass('users') AS users, to_regclass('schema_migrations') AS ledger")).rows)
      .toEqual([{ users: null, ledger: null }]);
    await applyInitSql(db);
    await db.exec("UPDATE schema_migrations SET checksum='changed' WHERE version=0");
    await expect(applyInitSql(db)).rejects.toThrow("history mismatch");
  } finally { await db.close(); }
});
