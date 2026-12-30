import { drizzle, type NodePgDatabase } from "drizzle-orm/node-postgres";
import pg from "pg";
import { standaloneAuditContext, withAuditTransactions } from "./audit-context.js";
import * as schema from "./schema.js";
import { applyInitSql } from "./migrate.js";

export type Db = NodePgDatabase<typeof schema> & { $client?: pg.Pool };

export function connectPgDb(databaseUrl: string): { db: Db; pool: pg.Pool } {
  const pool = new pg.Pool({ connectionString: databaseUrl });
  const client = new Proxy(pool, {
    get(target, key) {
      if (key === "query") return async (query: pg.QueryConfig | string, values?: unknown[]) => {
        const context = standaloneAuditContext(typeof query === "string" ? query : query.text);
        if (!context) return pool.query(query, values);
        const connection = await pool.connect();
        try {
          await connection.query("BEGIN");
          await connection.query("SELECT set_config('autox.audit', $1, true)", [context]);
          const result = await connection.query(query, values);
          await connection.query("COMMIT");
          return result;
        } catch (error) {
          await connection.query("ROLLBACK");
          throw error;
        } finally {
          connection.release();
        }
      };
      const value = Reflect.get(target, key);
      return typeof value === "function" ? value.bind(target) : value;
    },
  });
  return { db: withAuditTransactions(drizzle(client, { schema })), pool };
}

export async function createPgDb(databaseUrl: string): Promise<{ db: Db; pool: pg.Pool }> {
  const { db, pool } = connectPgDb(databaseUrl);
  try {
    const client = await pool.connect();
    try {
      await applyInitSql({
        exec: sql => client.query(sql),
        query: (sql, params) => client.query(sql, params),
      });
    } finally {
      client.release();
    }
    return { db, pool };
  } catch (error) {
    await pool.end();
    throw error;
  }
}
