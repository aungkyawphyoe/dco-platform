import { createHash, createHmac, randomBytes, randomUUID, timingSafeEqual } from "node:crypto";
import { and, desc, eq, isNull, sql } from "drizzle-orm";
import type { FastifyPluginAsync, FastifyRequest } from "fastify";
import { z } from "zod";
import { auditEvents, erpConnections, erpKeys, organizations } from "../db/schema.js";
import { AppError } from "../lib/errors.js";
import { billingRequest } from "../lib/subscription-access.js";
import { authLimit } from "../lib/rate-limit.js";
import { requireFleetPortal } from "./auth.js";
import { assertPasswordChangeClear, getOrganizationAccess } from "./fleet.js";

const day = 86_400_000;
const keyDays = 90;
const overlapHours = 24;
const cursorDays = 7;
const maxPageSize = 200;
const requestsPerMinute = 120;
const uuid = z.string().uuid();
const params = z.object({ id: uuid, connectionId: uuid.optional(), keyId: uuid.optional() });
const page = z.coerce.number().int().min(1).max(maxPageSize).default(100);
const date = z.string().date();
const position = z.string().regex(/^\d{1,19}$/);
const snapshotCursor = z.object({ kind: z.literal("snapshot"), position, after: uuid, from: date.nullable() });
const changeCursor = z.object({ kind: z.literal("changes"), position });
const cursor = z.object({ connection: uuid, expires: z.number(), state: z.discriminatedUnion("kind", [snapshotCursor, changeCursor]) });
type CursorState = z.infer<typeof cursor>["state"];

const invalidKey = () => new AppError(401, "invalid_api_key", "Supply an active API key");
const invalidCursor = () => new AppError(400, "invalid_cursor", "Supply a cursor for this connection and operation");
const hash = (secret: string) => createHash("sha256").update(secret).digest();

function issueKey(connectionId: string) {
  const id = randomUUID();
  const createdAt = new Date();
  const secret = `dco_${id}.${randomBytes(32).toString("base64url")}`;
  return { secret, record: { id, connectionId, verifier: hash(secret).toString("hex"), createdAt, expiresAt: new Date(createdAt.getTime() + keyDays * day) } };
}

export const erpPlugin: FastifyPluginAsync = async app => {
  const root = "/organizations/:id/erp";
  const external = "/external/expenses";

  async function access(request: FastifyRequest, roles = ["org_admin"]) {
    requireFleetPortal(request);
    const input = params.parse(request.params);
    const actor = request.authUser!.sub;
    await assertPasswordChangeClear(app.db, actor);
    const { organization } = await getOrganizationAccess(app.db, actor, input.id, roles);
    return { ...input, actor, organization };
  }

  app.get(`${root}/reference`, async request => {
    const { organization } = await access(request, ["org_admin", "org_manager"]);
    return { organization_name: organization.name, base_url: app.env.PUBLIC_API_URL.replace(/\/$/, ""), max_page_size: maxPageSize,
      requests_per_minute: requestsPerMinute, key_days: keyDays, overlap_hours: overlapHours, cursor_days: cursorDays };
  });

  app.get(`${root}/connections`, async request => {
    const { id } = await access(request);
    const rows = await app.db.select({
      connection: erpConnections,
      key: { id: erpKeys.id, createdAt: erpKeys.createdAt, expiresAt: erpKeys.expiresAt,
        lastUsedAt: erpKeys.lastUsedAt, revokedAt: erpKeys.revokedAt },
    }).from(erpConnections).leftJoin(erpKeys, eq(erpConnections.id, erpKeys.connectionId))
      .where(eq(erpConnections.orgId, id)).orderBy(desc(erpConnections.createdAt), desc(erpKeys.expiresAt), desc(erpKeys.id));
    const result = new Map<string, typeof erpConnections.$inferSelect & { keys: NonNullable<typeof rows[number]["key"]>[] }>();
    for (const { connection, key } of rows) {
      const entry = result.get(connection.id) ?? { ...connection, keys: [] };
      if (key) entry.keys.push(key);
      result.set(connection.id, entry);
    }
    return { items: [...result.values()] };
  });

  app.post(`${root}/connections`, async (request, reply) => {
    const { id, actor } = await access(request);
    const { name } = z.object({ name: z.string().trim().min(1).max(100) }).parse(request.body);
    const connectionId = randomUUID();
    const key = issueKey(connectionId);
    await app.db.transaction(async tx => {
      await tx.insert(erpConnections).values({ id: connectionId, orgId: id, name });
      await tx.insert(erpKeys).values(key.record);
      await tx.insert(auditEvents).values({ adminUserId: actor, action: "erp.connection.created",
        detail: { orgId: id, connectionId, keyId: key.record.id } });
    });
    return reply.code(201).send({ connectionId, secret: key.secret });
  });

  for (const action of ["rotate", "revoke", "retire"] as const) {
    const suffix = action === "retire" ? "keys/:keyId/retire" : action;
    app.post(`${root}/connections/:connectionId/${suffix}`, async request => {
      const { id, actor, connectionId, keyId } = await (action === "rotate"
        ? access(request)
        : billingRequest.run({ write: false }, () => access(request)));
      return app.db.transaction(async tx => {
        const [connection] = await tx.select().from(erpConnections)
          .where(and(eq(erpConnections.orgId, id), eq(erpConnections.id, uuid.parse(connectionId)))).for("update");
        if (!connection) throw new AppError(404, "connection_not_found", "Connection not found");
        if (connection.revokedAt) {
          if (action === "revoke") return { connectionId: connection.id };
          throw new AppError(409, "connection_revoked", "This connection was revoked");
        }
        const now = new Date();
        const keys = await tx.select().from(erpKeys)
          .where(and(eq(erpKeys.connectionId, connection.id), isNull(erpKeys.revokedAt)))
          .orderBy(desc(erpKeys.expiresAt), desc(erpKeys.id));
        const active = keys.filter(key => key.expiresAt > now);
        let issued: ReturnType<typeof issueKey> | undefined;
        if (action === "rotate") {
          if (active.length > 1) throw new AppError(409, "rotation_in_progress", "Retire the previous key before rotating again");
          const [previous] = active;
          if (previous) {
            const deadline = new Date(now.getTime() + overlapHours * 3_600_000);
            await tx.update(erpKeys).set({ expiresAt: previous.expiresAt < deadline ? previous.expiresAt : deadline })
              .where(eq(erpKeys.id, previous.id));
          }
          issued = issueKey(connection.id);
          await tx.insert(erpKeys).values(issued.record);
        } else if (action === "retire") {
          if (active.length !== 2 || active[1]?.id !== keyId) {
            throw new AppError(409, "key_changed", "Refresh the connection before retiring a key");
          }
          await tx.update(erpKeys).set({ revokedAt: now }).where(eq(erpKeys.id, active[1].id));
        } else {
          await tx.update(erpConnections).set({ revokedAt: now }).where(eq(erpConnections.id, connection.id));
          await tx.update(erpKeys).set({ revokedAt: now })
            .where(and(eq(erpKeys.connectionId, connection.id), isNull(erpKeys.revokedAt)));
        }
        await tx.insert(auditEvents).values({ adminUserId: actor, action: `erp.connection.${action}`,
          detail: { orgId: id, connectionId: connection.id, keyId: issued?.record.id ?? keyId } });
        return { connectionId: connection.id, ...(issued && { secret: issued.secret }) };
      });
    });
  }

  async function authenticate(request: FastifyRequest) {
    await authLimit(app.db, `erp:ip:${request.ip}`, 600, 60);
    const header = request.headers["x-api-key"];
    const parts = typeof header === "string" ? /^dco_([a-f0-9-]{36})\.[\w-]{43}$/.exec(header) : null;
    if (typeof header !== "string" || !parts || !uuid.safeParse(parts[1]).success) throw invalidKey();
    const [match] = await app.db.select({ key: erpKeys, connection: erpConnections })
      .from(erpKeys).innerJoin(erpConnections, eq(erpKeys.connectionId, erpConnections.id))
      .innerJoin(organizations, eq(erpConnections.orgId, organizations.id))
      .where(and(eq(erpKeys.id, parts[1]), eq(organizations.status, "active"),
        eq(organizations.plan, "enterprise"), isNull(erpConnections.revokedAt), isNull(erpKeys.revokedAt),
        sql`${erpKeys.expiresAt} > now()`));
    if (!match || !timingSafeEqual(hash(header), Buffer.from(match.key.verifier, "hex"))) throw invalidKey();
    await authLimit(app.db, `erp:connection:${match.connection.id}`, requestsPerMinute, 60);
    return match;
  }

  function signature(payload: string) {
    return createHmac("sha256", app.env.JWT_ACCESS_SECRET).update(`erp-cursor:${payload}`).digest();
  }
  function encode(connection: string, state: CursorState, expires = Date.now() + cursorDays * day) {
    const payload = Buffer.from(JSON.stringify({ connection, expires, state })).toString("base64url");
    return `${payload}.${signature(payload).toString("base64url")}`;
  }
  function decode(token: string, connection: string) {
    const [payload, mac, extra] = token.split(".");
    if (!payload || !mac || extra !== undefined) throw invalidCursor();
    const bytes = Buffer.from(mac, "base64url");
    if (bytes.length !== 32 || !timingSafeEqual(bytes, signature(payload))) throw invalidCursor();
    const parsed = cursor.parse(JSON.parse(Buffer.from(payload, "base64url").toString("utf8")));
    if (parsed.connection !== connection) throw invalidCursor();
    if (parsed.expires <= Date.now()) throw new AppError(410, "cursor_expired", "Start a fresh expense import");
    return parsed;
  }
  async function successfulUse(request: FastifyRequest, match: Awaited<ReturnType<typeof authenticate>>) {
    await app.db.update(erpKeys).set({ lastUsedAt: sql`now()` }).where(and(eq(erpKeys.id, match.key.id),
      sql`(${erpKeys.lastUsedAt} IS NULL OR ${erpKeys.lastUsedAt} < now() - interval '1 minute')`));
    request.log.info({ connectionId: match.connection.id, statusCode: 200 }, "ERP expense request");
  }

  const externalOptions = { config: { public: true }, exposeHeadRoute: false };
  const token = z.string().max(2048);
  app.get(external, externalOptions, async request => {
    const match = await authenticate(request);
    const { id, orgId } = match.connection;
    const query = z.object({ cursor: token.optional(), incurred_from: date.optional(), limit: page }).strict().parse(request.query);
    const checkpoint = query.cursor ? decode(query.cursor, id) : undefined;
    if (checkpoint && (checkpoint.state.kind !== "snapshot" || query.incurred_from)) throw invalidCursor();
    const snapshot = checkpoint?.state.kind === "snapshot" ? checkpoint.state : undefined;
    const from = snapshot?.from ?? query.incurred_from ?? null;
    const head = snapshot?.position ?? String((await app.db.execute(sql`
      SELECT position::text FROM erp_expense_heads WHERE org_id = ${orgId}
    `)).rows[0]?.position ?? "0");
    const { rows } = await app.db.execute(sql`
      SELECT expense_id, expense FROM (
        SELECT DISTINCT ON (expense_id) expense_id, expense
        FROM erp_expense_versions
        WHERE org_id = ${orgId} AND position <= ${head}::bigint
          AND ${snapshot ? sql`expense_id > ${snapshot.after}::uuid` : sql`true`}
        ORDER BY expense_id, position DESC
      ) AS snapshot
      WHERE expense IS NOT NULL AND ${from ? sql`expense->>'incurred_on' >= ${from}` : sql`true`}
      ORDER BY expense_id LIMIT ${query.limit + 1}
    `);
    const items = rows.slice(0, query.limit);
    const last = items.at(-1);
    await successfulUse(request, match);
    return { items: items.map(row => row.expense),
      next_cursor: rows.length > query.limit && last
        ? encode(id, { kind: "snapshot", position: head, from, after: String(last.expense_id) }, checkpoint?.expires)
        : null,
      change_cursor: rows.length <= query.limit ? encode(id, { kind: "changes", position: head }) : null };
  });

  app.get(`${external}/changes`, externalOptions, async request => {
    const match = await authenticate(request);
    const { id, orgId } = match.connection;
    const query = z.object({ cursor: token, limit: page }).strict().parse(request.query);
    const { state } = decode(query.cursor, id);
    if (state.kind !== "changes") throw invalidCursor();
    const { rows } = await app.db.execute(sql`
      SELECT expense_id, position::text, expense FROM erp_expense_versions
      WHERE org_id = ${orgId} AND position > 0 AND position > ${state.position}::bigint
      ORDER BY position LIMIT ${query.limit + 1}
    `);
    const entries = rows.slice(0, query.limit);
    await successfulUse(request, match);
    return { items: entries.map(row => row.expense === null
      ? { operation: "delete", id: row.expense_id }
      : { operation: "upsert", expense: row.expense }),
    next_cursor: encode(id, { kind: "changes", position: String(entries.at(-1)?.position ?? state.position) }),
    has_more: rows.length > query.limit };
  });
};
