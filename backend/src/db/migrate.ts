import { createHash } from "node:crypto";
import { readdirSync, readFileSync } from "node:fs";
import { join } from "node:path";
import { fileURLToPath } from "node:url";

const root = fileURLToPath(new URL("../../drizzle/", import.meta.url));

interface MigrationConnection {
  exec(sql: string): Promise<unknown>;
  query(sql: string, params?: unknown[]): Promise<{ rows: Record<string, unknown>[] }>;
}

function loadMigrations() {
  const files = readdirSync(join(root, "migrations")).filter(name => name.endsWith(".sql")).sort();
  const seeds = new Set(readdirSync(join(root, "seeds")).filter(name => name.endsWith(".sql")));
  if (files[0] !== "0000_baseline.sql") throw new Error("Missing baseline migration");
  const migrations = files.map((name, version) => {
    if (!/^\d{4}_[a-z0-9_]+\.sql$/.test(name) || Number(name.slice(0, 4)) !== version) {
      throw new Error(`Expected a unique contiguous migration at version ${version}, found ${name}`);
    }
    const ddl = readFileSync(join(root, "migrations", name), "utf8");
    const seed = seeds.delete(name) ? readFileSync(join(root, "seeds", name), "utf8") : "";
    const checksum = createHash("sha256").update(ddl).update("\0").update(seed).digest("hex");
    return { version, name, ddl, seed, checksum };
  });
  if (seeds.size) throw new Error(`Seed without migration: ${[...seeds].join(", ")}`);
  return migrations;
}

// All calls must use one dedicated session. A concurrent runner waits for commit
// before reading history, including on the first boot of an empty database.
export async function applyInitSql(db: MigrationConnection) {
  const migrations = loadMigrations();
  await db.exec("BEGIN");
  try {
    await db.exec("SELECT pg_advisory_xact_lock(1684238159, 1)");
    const { rows: [state] } = await db.query(`
      SELECT EXISTS (SELECT FROM pg_tables WHERE schemaname = current_schema()
        AND tablename = 'schema_migrations') AS tracked,
        EXISTS (SELECT FROM pg_class WHERE relnamespace = current_schema()::regnamespace
          AND relkind IN ('r','p','v','m','S','f')) AS populated
    `);
    if (!state.tracked && state.populated) throw new Error("Untracked database. Use a fresh empty schema.");
    if (!state.tracked) {
      await db.exec(`CREATE TABLE schema_migrations (
        version integer PRIMARY KEY, name text NOT NULL UNIQUE, checksum text NOT NULL,
        applied_at timestamptz NOT NULL DEFAULT now()
      )`);
      // Default privileges may grant the runtime role DML on all new tables.
      await db.exec(`DO $$ BEGIN
        IF EXISTS (SELECT FROM pg_roles WHERE rolname = 'dco_app') THEN
          REVOKE ALL ON schema_migrations FROM dco_app;
        END IF;
      END $$`);
    }
    const { rows } = await db.query("SELECT version, name, checksum FROM schema_migrations ORDER BY version");
    for (const [i, row] of rows.entries()) {
      const file = migrations[i];
      if (!file || file.version !== row.version || file.name !== row.name || file.checksum !== row.checksum) {
        throw new Error(`Migration history mismatch at version ${row.version}. Restore the original files.`);
      }
    }
    for (const file of migrations.slice(rows.length)) {
      await db.exec(file.ddl);
      if (file.seed) await db.exec(file.seed);
      await db.query("INSERT INTO schema_migrations(version, name, checksum) VALUES ($1, $2, $3)",
        [file.version, file.name, file.checksum]);
    }
    await db.exec("COMMIT");
  } catch (error) {
    await db.exec("ROLLBACK");
    throw error;
  }
}
