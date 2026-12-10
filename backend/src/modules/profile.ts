import { revokeAppleCredential } from "../lib/apple-auth.js";
import { authLimit } from "./account-security.js";
import { credentialFields, saveCredentials } from "../lib/driver-credentials.js";
import { and, asc, eq, gt, isNull, lte, sql } from "drizzle-orm";
import type { FastifyPluginAsync } from "fastify";
import { z } from "zod";
import {
  auditEvents,
  mediaObjects,
  refreshTokens,
  vehicleShares,
  vehicleShareInvitations,
  accountDeletionCleanup,
  authFlows,
  authIdentities,
  users,
  vehicles,
} from "../db/schema.js";
import { sha256, verifyPassword } from "../lib/crypto.js";
import { AppError } from "../lib/errors.js";
import { recordChange } from "../lib/dbx.js";
import { publicUser } from "../lib/serialize.js";
import { requireOwner } from "./auth.js";
import { getVehicleAccessLevel } from "./vehicle-shares.js";

const PROFILE_PHOTO_MAX_BYTES = 5 * 1024 * 1024;

export const profilePlugin: FastifyPluginAsync = async (app) => {
  app.get("/users/me/profile", async (request) => {
    requireOwner(request);
    const userId = request.authUser!.sub;
    const [u] = await app.db.select().from(users).where(eq(users.id, userId)).limit(1);
    if (!u) throw new AppError(404, "not_found", "User not found");
    return publicUser(u);
  });

  app.patch("/users/me/profile", async (request) => {
    requireOwner(request);
    const userId = request.authUser!.sub;
    const body = z
      .object({
        ...credentialFields,
        display_name: z.string().max(50).optional(),
        contact_phone: z.string().max(20).optional().nullable(),
        address: z.string().max(500).optional().nullable(),
        active_vehicle_id: z.string().uuid().nullable().optional(),
      })
      .parse(request.body ?? {});

    const set: Record<string, unknown> = {};
    if (body.display_name !== undefined) set.displayName = body.display_name;
    if (body.contact_phone !== undefined) set.contactPhone = body.contact_phone;
    if (body.address !== undefined) set.address = body.address;

    if (body.active_vehicle_id !== undefined) {
      const vehicleId = body.active_vehicle_id;
      if (vehicleId !== null) {
        const [v] = await app.db
          .select()
          .from(vehicles)
          .where(eq(vehicles.id, vehicleId))
          .limit(1);
        const allowed =
          v &&
          !v.archived &&
          (v.userId === userId ||
            (await getVehicleAccessLevel(app.db, userId, v.id)) !== null);
        if (!allowed) {
          throw new AppError(422, "invalid_vehicle", "Active vehicle not found");
        }
      }
      set.activeVehicleId = vehicleId;
    }

    return app.db.transaction(async tx => {
      const [user] = await tx.select().from(users).where(eq(users.id,userId)).for("update");
      if (!user) throw new AppError(404,"not_found","User not found");
      if (body.license_number !== undefined || body.license_expiry_date !== undefined) {
        await saveCredentials(tx,userId,body);
      }
      if (!Object.keys(set).length) return publicUser(user);
      const [updated] = await tx.update(users).set(set).where(eq(users.id,userId)).returning();
      await recordChange(tx,{userId,entityType:"user",entityId:userId,op:"upsert",payload:publicUser(updated)});
      return publicUser(updated);
    });
  });

  app.post("/users/me/profile/photo", async (request, reply) => {
    requireOwner(request);
    const userId = request.authUser!.sub;
    const file = await request.file();
    if (!file) throw new AppError(422, "missing_file", "file is required");

    const allowed = ["image/jpeg", "image/png", "image/webp"];
    if (!allowed.includes(file.mimetype)) {
      throw new AppError(400, "invalid_photo_format", "Photo must be JPEG, PNG, or WebP");
    }

    const chunks: Buffer[] = [];
    let size = 0;
    for await (const chunk of file.file) {
      size += chunk.length;
      if (size > PROFILE_PHOTO_MAX_BYTES) {
        throw new AppError(413, "photo_too_large", "Photo must be under 5 MB");
      }
      chunks.push(Buffer.isBuffer(chunk) ? chunk : Buffer.from(chunk));
    }
    const bytes = Buffer.concat(chunks);

    const [u] = await app.db.select().from(users).where(eq(users.id, userId)).limit(1);
    if (!u) throw new AppError(404, "not_found", "User not found");

    const mediaId = u.profilePhotoMediaId ?? crypto.randomUUID();
    const blobKey = `${userId}/${mediaId}`;
    const stored = await app.media.put(blobKey, bytes, file.mimetype);

    const [existing] = await app.db.select().from(mediaObjects).where(eq(mediaObjects.id, mediaId)).limit(1);
    if (existing) {
      await app.db
        .update(mediaObjects)
        .set({
          blobKey: stored.blobKey,
          contentType: file.mimetype,
          byteSize: stored.byteSize,
          sha256: stored.sha256,
        })
        .where(eq(mediaObjects.id, mediaId));
    } else {
      await app.db.insert(mediaObjects).values({
        id: mediaId,
        userId,
        blobKey: stored.blobKey,
        contentType: file.mimetype,
        byteSize: stored.byteSize,
        sha256: stored.sha256,
        purpose: "profile_photo",
      });
    }

    const [updated] = await app.db
      .update(users)
      .set({ profilePhotoMediaId: mediaId })
      .where(eq(users.id, userId))
      .returning();

    await recordChange(app.db, {
      userId,
      entityType: "user",
      entityId: userId,
      op: "upsert",
      payload: publicUser(updated),
    });

    const signed = app.media.signDownload(mediaId);
    const base = app.env.PUBLIC_API_URL.replace(/\/$/, "");
    return {
      media_id: mediaId,
      url: `${base}/media/${mediaId}/content?token=${encodeURIComponent(signed.token)}`,
      expires_at: signed.expiresAt.toISOString(),
    };
  });

  let cleaning = false;
  async function cleanDeletedAccounts() {
    if (cleaning) return;
    cleaning = true;
    try {
      for (let count = 0; count < 50; count++) {
        const found = await app.db.transaction(async tx => {
          const [work] = await tx.select().from(accountDeletionCleanup)
            .where(lte(accountDeletionCleanup.nextAttemptAt, new Date()))
            .orderBy(asc(accountDeletionCleanup.nextAttemptAt))
            .limit(1).for("update", { skipLocked: true });
          if (!work) return false;
          try {
            if (work.kind === "apple") await revokeAppleCredential(app.env, work.payload);
            else await app.media.delete(work.payload);
            await tx.delete(accountDeletionCleanup).where(eq(accountDeletionCleanup.id, work.id));
          } catch {
            await tx.update(accountDeletionCleanup).set({ nextAttemptAt: new Date(Date.now() + 3600000) })
              .where(eq(accountDeletionCleanup.id, work.id));
            app.log.warn({ kind: work.kind }, "Account deletion cleanup will retry");
          }
          return true;
        });
        if (!found) break;
      }
    } catch {
      app.log.warn("Could not process account deletion cleanup");
    } finally { cleaning = false; }
  }
  const cleanupTimer = setInterval(() => void cleanDeletedAccounts(), 300000);
  cleanupTimer.unref();
  app.addHook("onClose", async () => clearInterval(cleanupTimer));

  // Older releases describe this action as deactivation and retain their original behavior.
  app.post("/users/me/delete", async (request, reply) => {
    requireOwner(request);
    const userId = request.authUser!.sub;
    const body = z
      .object({
        password: z.string().min(1),
        reason: z.string().optional(),
      })
      .parse(request.body);

    const [u] = await app.db.select().from(users).where(eq(users.id, userId)).limit(1);
    if (!u) throw new AppError(404, "not_found", "User not found");

    const valid = await verifyPassword(body.password, u.passwordHash);
    if (!valid) throw new AppError(401, "invalid_password", "Incorrect password");

    // Revoke any vehicle shares the user has on other people's vehicles
    await app.db.delete(vehicleShares).where(eq(vehicleShares.userId, userId));

    // Archive user's own vehicles
    const userVehicles = await app.db.select().from(vehicles).where(eq(vehicles.userId, userId));
    for (const v of userVehicles) {
      await app.db.update(vehicles).set({ archived: true, archivedAt: new Date() }).where(eq(vehicles.id, v.id));
      // Revoke shares on the user's own vehicles
      await app.db.delete(vehicleShares).where(eq(vehicleShares.vehicleId, v.id));
      // Delete pending invitations on the user's vehicles
      await app.db.delete(vehicleShareInvitations).where(eq(vehicleShareInvitations.vehicleId, v.id));
    }
    // Delete pending invitations created by the user
    await app.db.delete(vehicleShareInvitations).where(eq(vehicleShareInvitations.invitedBy, userId));

    await app.db.update(users).set({ status: "deactivated" }).where(eq(users.id, userId));
    await app.db.update(refreshTokens).set({ revokedAt: new Date() }).where(eq(refreshTokens.userId, userId));

    return reply.code(204).send();
  });

  app.post("/users/me/erase", async (request, reply) => {
    requireOwner(request);
    const userId = request.authUser!.sub;
    await authLimit(app.db, `account-delete:${userId}`, 10);
    const proof = z.union([
      z.object({ password: z.string().min(1).max(1024), reason: z.string().optional() }).strict(),
      z.object({ flow_id: z.string().uuid(), secret: z.string().min(32).max(128) }).strict(),
    ]).parse(request.body);

    await app.db.transaction(async tx => {
      const [user] = await tx.select().from(users).where(eq(users.id, userId)).for("update");
      if (!user || user.status !== "active") throw new AppError(401, "unauthorized", "Sign in again");
      let appleCredential: string | null = null;
      if ("password" in proof) {
        if (!await verifyPassword(proof.password, user.passwordHash)) {
          throw new AppError(401, "invalid_password", "Incorrect password");
        }
      } else {
        const [flow] = await tx.select().from(authFlows).where(and(
          eq(authFlows.id, proof.flow_id), eq(authFlows.secretHash, sha256(proof.secret)),
          isNull(authFlows.consumedAt), gt(authFlows.expiresAt, new Date()),
        )).for("update");
        if (!flow?.claims || flow.claims.error) throw new AppError(401, "reauth_required", "Sign in again");
        const [identity] = await tx.select().from(authIdentities).where(and(
          eq(authIdentities.userId, userId), eq(authIdentities.provider, flow.provider),
          eq(authIdentities.subject, flow.claims.subject),
        ));
        if (!identity) throw new AppError(401, "reauth_required", "Use a sign-in method connected to this account");
        if (flow.provider === "apple") appleCredential = flow.appleCredential;
      }
      const [apple] = await tx.select().from(authIdentities).where(and(
        eq(authIdentities.userId, userId), eq(authIdentities.provider, "apple"),
      ));
      appleCredential ??= apple?.appleCredential ?? null;
      if (appleCredential) {
        await tx.insert(accountDeletionCleanup).values({ kind: "apple", payload: appleCredential });
      }
      await tx.execute(sql`select erase_personal_account(${userId}::uuid)`);
    });
    void cleanDeletedAccounts();
    return reply.code(204).send();
  });
};
