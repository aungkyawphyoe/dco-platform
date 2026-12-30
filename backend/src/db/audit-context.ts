import { AsyncLocalStorage } from "node:async_hooks";
import { randomUUID } from "node:crypto";
import { sql } from "drizzle-orm";
import type { FastifyInstance } from "fastify";
import type { Db } from "./client.js";

type AuditContext = {
  actorId: string | null;
  orgId: string | null;
  role: "admin" | "workshop" | null;
  source: "Admin" | "Fleet Portal" | "Mobile" | "Workshop" | "Integration" | "System" | "Unknown";
  operationId: string;
};

const audit = new AsyncLocalStorage<AuditContext>();

export function attachAuditContext(app: FastifyInstance) {
  app.addHook("preHandler", (request, _reply, done) => {
    if (!["POST", "PUT", "PATCH", "DELETE"].includes(request.method)) return done();
    const path = request.routeOptions.url ?? "";
    const user = request.authUser;
    const integration = path.startsWith("/v1/billing/");
    if (!user && !integration) return done();
    const params = request.params as { id?: string; organizationId?: string };
    const orgId = path.startsWith("/v1/organizations/") ? params.organizationId ?? params.id : null;
    const admin = user?.role === "admin" && user.aud === app.env.JWT_ADMIN_AUD;
    const workshop = user?.surface === "workshop";
    let source: AuditContext["source"] = "Unknown";
    if (integration) source = "Integration";
    else if (admin) source = "Admin";
    else if (workshop) source = "Workshop";
    else if (user?.surface === "fleet") source = "Fleet Portal";
    else if (user?.surface === "owner" && /^\/v1\/(drivers|organizations)\//.test(path)) source = "Mobile";
    audit.run({
      actorId: user?.sub ?? null,
      role: admin ? "admin" : workshop ? "workshop" : null,
      orgId: orgId ?? null,
      source,
      operationId: randomUUID(),
    }, done);
  });
}

// SET LOCAL expires on commit or rollback, even when a pooled connection is reused.
export function withAuditTransactions(db: Db): Db {
  const transaction = db.transaction.bind(db);
  db.transaction = (work, config) => {
    const context = audit.getStore();
    if (!context) return transaction(work, config);
    return transaction(async tx => {
      await tx.execute(sql`select set_config('autox.audit', ${JSON.stringify(context)}, true)`);
      return work(tx);
    }, config);
  };
  return db;
}

// Drizzle sends statements outside explicit transactions straight to the pool.
export function standaloneAuditContext(text: string) {
  const context = audit.getStore();
  return context && /^\s*(insert|update|delete|merge|with)\b/i.test(text)
    ? JSON.stringify(context) : undefined;
}

export function auditIntegration<T>(work: () => Promise<T>) {
  return audit.run({
    actorId: null, role: null, orgId: null, source: "Integration", operationId: randomUUID(),
  }, work);
}
