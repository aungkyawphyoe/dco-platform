import { and, desc, eq, inArray, isNull, sql } from "drizzle-orm";
import type { FastifyPluginAsync } from "fastify";
import { z } from "zod";
import { auditEvents, documents, maintenanceCatalog, mobileReleases, ownershipMigrationReviews, planItems, serviceRecords, fuelLogs, expenses, parts, vehicleOwnershipPeriods, organizationMembers, organizationVehicles, organizations, partners, refreshTokens, transferredVehicles, trips, routeRuns, users, vehicles, vehicleShares, vehicleShareInvitations, workshopMembers, driverAssignments, workOrders, inspections, mediaObjects } from "../db/schema.js";
import { hashPassword, newId, randomToken, sha256 } from "../lib/crypto.js";
import { AppError } from "../lib/errors.js";
import { emailTokens } from "../db/schema.js";
import { publicUser } from "../lib/serialize.js";
import { effectiveSubscription } from "../lib/gifts.js";
import { changeUserPlan } from "../lib/entitlements.js";
import { PLAN_IDS } from "../lib/plans.js";
import { provisionOwnerAccount } from "../lib/account-provisioning.js";
import { generateUniqueUsername } from "../lib/username.js";
import { slugify } from "../lib/slug.js";
import { RETIRED_MILEAGE_CATALOG_KEY } from "../lib/catalog.js";
import { publicMobileRelease, releaseParams } from "./mobile-releases.js";
import { requireAdmin } from "./auth.js";

const uuid = z.string().uuid();

function publicOrganization(row: typeof organizations.$inferSelect) {
  return {
    id: row.id,
    name: row.name,
    type: row.type,
    plan: row.plan,
    status: row.status,
    admin_user_id: row.adminUserId,
    created_by: row.createdBy,
    activated_by: row.activatedBy,
    activated_at: row.activatedAt?.toISOString() ?? null,
    contact_email: row.contactEmail,
    contact_phone: row.contactPhone,
    settings: row.settings,
    created_at: row.createdAt.toISOString(),
    updated_at: row.updatedAt.toISOString(),
  };
}

export const adminPlugin: FastifyPluginAsync = async (app) => {
  app.addHook("preHandler", async (request) => {
    requireAdmin(request, app.env.JWT_ADMIN_AUD);
  });

  app.get("/admin/dashboard", async () => {
    const [{ count: usersTotal }] = await app.db.select({ count: sql<number>`count(*)::int` }).from(users);
    const [{ count: vehiclesActive }] = await app.db
      .select({ count: sql<number>`count(*)::int` })
      .from(vehicles)
      .where(eq(vehicles.archived, false));
    const [{ count: partnersTotal }] = await app.db.select({ count: sql<number>`count(*)::int` }).from(partners);
    const recentUsers = await app.db.select().from(users).orderBy(desc(users.createdAt)).limit(5);
    return {
      users_total: Number(usersTotal),
      vehicles_active: Number(vehiclesActive),
      partners_total: Number(partnersTotal),
      sync_errors_24h: 0,
      recent_activity: recentUsers.map((u) => ({
        at: u.createdAt.toISOString(),
        kind: "signup" as const,
        summary: u.email,
      })),
    };
  });

  app.get("/admin/organizations", async (request) => {
    const query = z.object({ q: z.string().optional(), status: z.enum(["pending", "active", "suspended", "archived"]).optional() })
      .parse(request.query ?? {});
    let rows = await app.db.select().from(organizations);
    if (query.status) rows = rows.filter((row) => row.status === query.status);
    if (query.q) {
      const needle = query.q.toLowerCase();
      rows = rows.filter((row) => row.name.toLowerCase().includes(needle) || row.contactEmail?.toLowerCase().includes(needle));
    }
    const items = [];
    for (const organization of rows) {
      const [adminUser] = await app.db.select().from(users).where(eq(users.id, organization.adminUserId)).limit(1);
      items.push({ ...publicOrganization(organization), admin_email: adminUser?.email ?? null });
    }
    return { items };
  });

  app.get("/admin/organizations/:organizationId", async (request) => {
    const { organizationId } = request.params as { organizationId: string };
    const [organization] = await app.db.select().from(organizations).where(eq(organizations.id, organizationId)).limit(1);
    if (!organization) throw new AppError(404, "organization_not_found", "Organization not found");
    const [adminUser] = await app.db.select().from(users).where(eq(users.id, organization.adminUserId)).limit(1);
    const members = await app.db.select().from(organizationMembers).where(eq(organizationMembers.orgId, organizationId));
    const [{ count: completedTripCount }] = await app.db.select({ count: sql<number>`count(*)::int` })
      .from(trips).where(and(eq(trips.orgId, organizationId), isNull(trips.voidedAt)));
    const [{ count: completedRouteCount }] = await app.db.select({ count: sql<number>`count(*)::int` })
      .from(routeRuns).where(and(eq(routeRuns.orgId, organizationId), eq(routeRuns.state, "completed")));
    return {
      ...publicOrganization(organization),
      completed_trip_count: completedTripCount,
      completed_route_count: completedRouteCount,
      admin_email: adminUser?.email ?? null,
      member_count: members.length,
    };
  });

  app.post("/admin/organizations", async (request, reply) => {
    const body = z.object({
      name: z.string().trim().min(1).max(200),
      type: z.enum(["showroom", "dealership", "taxi_fleet", "rental", "commercial", "logistics"]),
      admin_email: z.string().email().max(254),
      admin_password: z.string().min(8).max(128).optional(),
      contact_email: z.string().email().optional().nullable(),
      contact_phone: z.string().max(20).optional().nullable(),
    }).parse(request.body);
    const adminEmail = body.admin_email.toLowerCase();
    const [existingAdmin] = await app.db.select().from(users).where(eq(users.email, adminEmail)).limit(1);
    let orgAdmin: typeof users.$inferSelect;
    let adminAccountCreated = false;
    if (existingAdmin) {
      if (body.admin_password !== undefined) {
        throw new AppError(400, "admin_password_not_allowed", "An account already exists for admin_email; remove the temporary password");
      }
      orgAdmin = existingAdmin;
    } else {
      if (body.admin_password === undefined) {
        throw new AppError(400, "admin_password_required", "A temporary password is required when no account exists for admin_email");
      }
      const provisioned = await provisionOwnerAccount(app.db, adminEmail, body.admin_password);
      orgAdmin = provisioned.user;
      adminAccountCreated = provisioned.created;
    }
    if (orgAdmin.role !== "owner" || orgAdmin.status !== "active") {
      throw new AppError(409, "invalid_org_admin_account", "Org Admin must be an active owner account");
    }
    const [existingOrganization] = await app.db.select().from(organizations)
      .where(and(eq(organizations.adminUserId, orgAdmin.id), sql`${organizations.status} <> 'archived'`)).limit(1);
    if (existingOrganization) throw new AppError(409, "org_already_exists", "An active organization already exists for this Org Admin");
    const [existingMembership] = await app.db.select().from(organizationMembers)
      .where(eq(organizationMembers.userId, orgAdmin.id)).limit(1);
    if (existingMembership) throw new AppError(409, "already_in_org", "Org Admin already belongs to an organization");

    const actorId = request.authUser!.sub;
    const organizationId = newId();
    const organization = await app.db.transaction(async (tx) => {
      const [created] = await tx.insert(organizations).values({
        id: organizationId,
        name: body.name,
        type: body.type,
        plan: "enterprise",
        status: "pending",
        adminUserId: orgAdmin.id,
        createdBy: actorId,
        contactEmail: body.contact_email ?? null,
        contactPhone: body.contact_phone ?? null,
      }).returning();
      await tx.insert(organizationMembers).values({
        id: newId(),
        orgId: organizationId,
        userId: orgAdmin.id,
        role: "org_admin",
        invitedBy: actorId,
      });
      return created;
    });
    await audit(app, actorId, "organization.create", { organizationId, adminUserId: orgAdmin.id, plan: "enterprise" });
    return reply.code(201).send({
      ...publicOrganization(organization),
      admin_email: orgAdmin.email,
      admin_account_created: adminAccountCreated,
      account_invitation_sent: false,
      organization_invitation_sent: false,
    });
  });

  app.patch("/admin/organizations/:organizationId", async (request) => {
    const { organizationId } = request.params as { organizationId: string };
    const body = z.object({
      name: z.string().trim().min(1).max(200).optional(),
      type: z.enum(["showroom", "dealership", "taxi_fleet", "rental", "commercial", "logistics"]).optional(),
      contact_email: z.string().email().nullable().optional(),
      contact_phone: z.string().max(20).nullable().optional(),
    }).parse(request.body ?? {});
    const [organization] = await app.db.select().from(organizations).where(eq(organizations.id, organizationId)).limit(1);
    if (!organization) throw new AppError(404, "organization_not_found", "Organization not found");
    if (organization.status === "archived") throw new AppError(410, "org_archived", "Archived organizations cannot be edited");
    const [updated] = await app.db.update(organizations).set({
      ...(body.name !== undefined ? { name: body.name } : {}),
      ...(body.type !== undefined ? { type: body.type } : {}),
      ...(body.contact_email !== undefined ? { contactEmail: body.contact_email } : {}),
      ...(body.contact_phone !== undefined ? { contactPhone: body.contact_phone } : {}),
      updatedAt: new Date(),
    }).where(eq(organizations.id, organizationId)).returning();
    await audit(app, request.authUser!.sub, "organization.update", { organizationId });
    return publicOrganization(updated);
  });

  app.patch("/admin/organizations/:organizationId/status", async (request) => {
    const { organizationId } = request.params as { organizationId: string };
    const body = z.object({ status: z.enum(["active", "suspended", "archived"]) }).parse(request.body);
    const [organization] = await app.db.select().from(organizations).where(eq(organizations.id, organizationId)).limit(1);
    if (!organization) throw new AppError(404, "organization_not_found", "Organization not found");
    if (organization.status === "archived") throw new AppError(410, "org_archived", "Archived organizations cannot be reactivated");
    if (body.status === "active" && organization.status === "active") return publicOrganization(organization);

    const actorId = request.authUser!.sub;
    const now = new Date();
    const [updated] = await app.db.transaction(async (tx) => {
      const [row] = await tx.update(organizations).set({
        status: body.status,
        ...(body.status === "active" && organization.status !== "active" ? { activatedBy: actorId, activatedAt: now } : {}),
        updatedAt: now,
      }).where(eq(organizations.id, organizationId)).returning();
      if (body.status === "archived") {
        await tx.delete(organizationMembers).where(eq(organizationMembers.orgId, organizationId));
        await tx.delete(organizationVehicles).where(eq(organizationVehicles.orgId, organizationId));
      }
      return [row];
    });
    await audit(app, actorId, `organization.${body.status}`, { organizationId, previousStatus: organization.status });
    let activationEmailSent: boolean | null = null;
    if (body.status === "active" && organization.status !== "active") {
      const [orgAdmin] = await app.db.select().from(users).where(eq(users.id, organization.adminUserId)).limit(1);
      activationEmailSent = Boolean(orgAdmin?.email);
      if (orgAdmin?.email) {
        try {
          await app.mailer.sendOrganizationActivated(orgAdmin.email, organization.name);
        } catch (error) {
          activationEmailSent = false;
          app.log.error(error);
        }
      }
    }
    return { ...publicOrganization(updated), activation_email_sent: activationEmailSent };
  });

  app.post("/admin/support/invite-resend", async (request, reply) => {
    const body = z.object({ organization_id: z.string().uuid() }).parse(request.body);
    const [organization] = await app.db.select().from(organizations).where(eq(organizations.id, body.organization_id)).limit(1);
    if (!organization) throw new AppError(404, "organization_not_found", "Organization not found");
    const [orgAdmin] = await app.db.select().from(users).where(eq(users.id, organization.adminUserId)).limit(1);
    if (!orgAdmin) throw new AppError(404, "user_not_found", "Organization admin account not found");
    if (!orgAdmin.email) throw new AppError(409, "no_email_on_account", "Organization admin account has no email address");
    await app.mailer.sendOrganizationInvitation(orgAdmin.email, organization.name, "org_admin");
    await audit(app, request.authUser!.sub, "organization.invite_resend", { organizationId: organization.id });
    return reply.code(202).send();
  });

  app.get("/admin/support/org-lookup", async (request) => {
    const query = z.object({ q: z.string().min(1) }).parse(request.query ?? {});
    const needle = query.q.toLowerCase();
    const rows = await app.db.select().from(organizations);
    const items = [];
    for (const organization of rows) {
      const [orgAdmin] = await app.db.select().from(users).where(eq(users.id, organization.adminUserId)).limit(1);
      if (organization.name.toLowerCase().includes(needle) || (orgAdmin?.email ?? "").toLowerCase().includes(needle)) {
        items.push({ ...publicOrganization(organization), admin_email: orgAdmin?.email ?? null });
      }
    }
    return { items };
  });

  app.get("/admin/fleet-view", async (request) => {
    const query = z.object({ organization_id: z.string().uuid().optional() }).parse(request.query ?? {});
    let rows = await app.db.select().from(organizations);
    if (query.organization_id) rows = rows.filter((row) => row.id === query.organization_id);
    const items = [];
    for (const organization of rows) {
      const members = await app.db.select().from(organizationMembers).where(eq(organizationMembers.orgId, organization.id));
      const fleetVehicles = await app.db.select().from(organizationVehicles).where(eq(organizationVehicles.orgId, organization.id));
      items.push({ ...publicOrganization(organization), member_count: members.length, vehicle_count: fleetVehicles.length });
    }
    return { items, read_only: true };
  });

  app.post("/admin/partners/:partnerId/workshop-accounts", async (request, reply) => {
    const { partnerId } = request.params as { partnerId: string };
    const body = z.object({ email: z.string().email().max(254) }).parse(request.body);
    const [partner] = await app.db.select().from(partners).where(eq(partners.id, partnerId)).limit(1);
    if (!partner || partner.type !== "workshop") throw new AppError(404, "workshop_not_found", "Workshop partner not found");
    if (partner.status !== "verified") throw new AppError(409, "workshop_not_verified", "Workshop must be verified before sign-in is enabled");
    let [user] = await app.db.select().from(users).where(eq(users.email, body.email.toLowerCase())).limit(1);
    let accountCreated = false;
    let temporaryPassword: string | null = null;
    if (!user) {
      const provisioned = await provisionOwnerAccount(app.db, body.email);
      user = provisioned.user;
      accountCreated = provisioned.created;
      temporaryPassword = provisioned.temporaryPassword;
    }
    if (user.role !== "owner" || user.status !== "active") throw new AppError(409, "invalid_workshop_account", "Workshop users must use an active owner account");
    const [existing] = await app.db.select().from(workshopMembers).where(eq(workshopMembers.userId, user.id)).limit(1);
    if (existing) throw new AppError(409, "workshop_account_already_linked", "User is already linked to a workshop account");
    await app.db.insert(workshopMembers).values({
      id: newId(), partnerId, userId: user.id, invitedBy: request.authUser!.sub,
    });
    await app.mailer.sendWorkshopInvitation(body.email.toLowerCase(), partner.name);
    await audit(app, request.authUser!.sub, "workshop.account_link", { partnerId, userId: user.id });
    return reply.code(201).send({ user_id: user.id, email: user.email, partner_id: partnerId, account_created: accountCreated, temporary_password: temporaryPassword });
  });

  app.get("/admin/users", async (request) => {
    const q = request.query as { q?: string; status?: "active" | "deactivated" };
    let rows = await app.db.select().from(users);
    if (q.status) rows = rows.filter((u) => u.status === q.status);
    if (q.q) {
      const needle = q.q.toLowerCase();
      rows = rows.filter(
        (u) =>
          (u.email ?? "").toLowerCase().includes(needle) ||
          (u.displayName ?? "").toLowerCase().includes(needle) ||
          (u.contactPhone ?? "").includes(needle),
      );
    }
    const items = [];
    for (const u of rows) {
      const v = await app.db.select().from(vehicles).where(eq(vehicles.userId, u.id));
      const [organizationMembership] = await app.db.select({ membership: organizationMembers, organization: organizations })
        .from(organizationMembers)
        .innerJoin(organizations, eq(organizationMembers.orgId, organizations.id))
        .where(eq(organizationMembers.userId, u.id))
        .limit(1);
      items.push({
        id: u.id,
        email: u.email,
        display_name: u.displayName,
        contact_phone: u.contactPhone,
        plan: u.plan,
        status: u.status,
        organization: organizationMembership ? {
          id: organizationMembership.organization.id,
          name: organizationMembership.organization.name,
          plan: organizationMembership.organization.plan,
          status: organizationMembership.organization.status,
          role: organizationMembership.membership.role,
        } : null,
        vehicle_count: v.filter((x) => !x.archived).length,
        created_at: u.createdAt.toISOString(),
      });
    }
    return { items };
  });

  app.get("/admin/users/:userId", async (request) => {
    const { userId } = request.params as { userId: string };
    const [u] = await app.db.select().from(users).where(eq(users.id, userId)).limit(1);
    if (!u) throw new AppError(404, "not_found", "User not found");
    const v = await app.db.select().from(vehicles).where(eq(vehicles.userId, userId));
    let documentsCount = 0;
    for (const vehicle of v) {
      const docs = await app.db.select().from(documents).where(eq(documents.vehicleId, vehicle.id));
      documentsCount += docs.length;
    }
    // Get shared vehicles count
    const [sharedCount] = await app.db
      .select({ count: sql`count(*)` })
      .from(vehicleShares)
      .innerJoin(vehicles, eq(vehicleShares.vehicleId, vehicles.id))
      .where(and(eq(vehicles.userId, userId), eq(vehicleShares.status, "active")));
    const [organizationMembership] = await app.db.select({ membership: organizationMembers, organization: organizations })
      .from(organizationMembers)
      .innerJoin(organizations, eq(organizationMembers.orgId, organizations.id))
      .where(eq(organizationMembers.userId, userId))
      .limit(1);
    const subscription = await effectiveSubscription(app.db, userId);
    return {
      id: u.id,
      email: u.email,
      username: u.username,
      display_name: u.displayName,
      contact_phone: u.contactPhone,
      address: u.address,
      profile_photo_media_id: u.profilePhotoMediaId,
      plan: subscription.plan,
      role: u.role,
      status: u.status,
      vehicle_count: v.filter((x) => !x.archived).length,
      created_at: u.createdAt.toISOString(),
      email_verified: u.emailVerified,
      must_change_password: u.mustChangePassword,
      vehicle_sharing: {
        active_shares: Number(sharedCount?.count ?? 0),
      },
      organization: organizationMembership ? {
        id: organizationMembership.organization.id,
        name: organizationMembership.organization.name,
        plan: organizationMembership.organization.plan,
        status: organizationMembership.organization.status,
        role: organizationMembership.membership.role,
      } : null,
      vehicles: v.map((veh) => ({
        id: veh.id,
        nickname: veh.nickname ?? veh.name,
        license_plate: veh.licensePlate,
      })),
      documents_count: documentsCount,
    };
  });

  app.patch("/admin/users/:userId", async (request) => {
    const { userId } = request.params as { userId: string };
    const body = z.object({
      plan: z.enum(PLAN_IDS).optional(),
      role: z.enum(["owner", "admin"]).optional(),
    }).parse(request.body ?? {});
    const [u] = await app.db.select().from(users).where(eq(users.id, userId)).limit(1);
    if (!u) throw new AppError(404, "not_found", "User not found");
    let updated = u;
    if (body.role && body.role !== u.role) {
      if (u.role === "admin") {
        const [{ count }] = await app.db.select({ count: sql`count(*)::int` })
          .from(users).where(eq(users.role, "admin"));
        if (Number(count) <= 1) throw new AppError(409, "last_admin", "Cannot change the role of the last admin");
      }
      updated = await app.db.update(users).set({ role: body.role, authVersion: sql`${users.authVersion} + 1` }).where(eq(users.id, userId)).returning().then((rows) => rows[0]!);
      await audit(app, request.authUser!.sub, "user.role_change", { userId, role: body.role });
    }
    if (body.plan && body.plan !== updated.plan) {
      updated = await changeUserPlan(app.db, userId, body.plan);
      await audit(app, request.authUser!.sub, "user.plan_change", { userId, plan: updated.plan });
    }
    return { id: updated.id, plan: updated.plan, role: updated.role, email: updated.email, status: updated.status };
  });

  app.patch("/admin/users/:userId/access", async (request) => {
    const { userId } = request.params as { userId: string };
    const body = z.object({
      email_verified: z.boolean().optional(),
      must_change_password: z.boolean().optional(),
      password: z.string().min(8).optional(),
    }).refine(
      (value) => value.email_verified !== undefined || value.must_change_password !== undefined || value.password !== undefined,
      "Specify email_verified, must_change_password, or password",
    ).parse(request.body ?? {});
    const [u] = await app.db.select().from(users).where(eq(users.id, userId)).limit(1);
    if (!u) throw new AppError(404, "not_found", "User not found");
    const [updated] = await app.db.update(users).set({
      ...(body.email_verified !== undefined ? { emailVerified: body.email_verified } : {}),
      ...(body.must_change_password !== undefined ? { mustChangePassword: body.must_change_password } : {}),
      ...(body.password !== undefined ? { passwordHash: await hashPassword(body.password), authVersion: sql`${users.authVersion} + 1` } : {}),
    }).where(eq(users.id, userId)).returning();
    if (body.password !== undefined) {
      await app.db.update(refreshTokens).set({ revokedAt: new Date() }).where(eq(refreshTokens.userId, userId));
    }
    await audit(app, request.authUser!.sub, "user.access_update", {
      userId,
      email_verified: body.email_verified,
      must_change_password: body.must_change_password,
      password_set: body.password !== undefined,
    });
    return { id: updated.id, email_verified: updated.emailVerified, must_change_password: updated.mustChangePassword };
  });

  app.post("/admin/users/:userId/deactivate", async (request, reply) => {
    const { userId } = request.params as { userId: string };
    const [orgAdminOf] = await app.db.select().from(organizations).where(
      and(eq(organizations.adminUserId, userId), sql`${organizations.status} IN ('pending', 'active', 'suspended')`)
    ).limit(1);
    if (orgAdminOf) {
      throw new AppError(409, "org_admin_active", `Cannot deactivate user who is admin of active organization "${orgAdminOf.name}". Suspend or archive the organization first.`);
    }
    await app.db.update(users).set({ status: "deactivated", authVersion: sql`${users.authVersion} + 1` }).where(eq(users.id, userId));
    await app.db.update(refreshTokens).set({ revokedAt: new Date() }).where(eq(refreshTokens.userId, userId));
    await audit(app, request.authUser!.sub, "user.deactivate", { userId });
    return reply.code(204).send();
  });

  app.post("/admin/users/:userId/reactivate", async (request, reply) => {
    const { userId } = request.params as { userId: string };
    await app.db.update(users).set({ status: "active" }).where(eq(users.id, userId));
    await audit(app, request.authUser!.sub, "user.reactivate", { userId });
    return reply.code(204).send();
  });

  app.post("/admin/users/:userId/send-password-reset", async (request, reply) => {
    const { userId } = request.params as { userId: string };
    const [u] = await app.db.select().from(users).where(eq(users.id, userId)).limit(1);
    if (!u) throw new AppError(404, "not_found", "User not found");
    if (!u.email) throw new AppError(409, "no_email_on_account", "User has no email address to receive a reset link");
    const token = randomToken();
    await app.db.insert(emailTokens).values({
      id: newId(),
      userId,
      purpose: "reset",
      tokenHash: sha256(token),
      expiresAt: new Date(Date.now() + 86400000),
    });
    await app.mailer.sendPasswordReset(u.email, token);
    await audit(app, request.authUser!.sub, "user.send_password_reset", { userId });
    return reply.code(202).send();
  });

  app.post("/admin/users", async (request, reply) => {
    const body = z
      .object({
        email: z.string().email().max(254),
        temporary_password: z.string().min(8),
        display_name: z.string().max(50).optional(),
        role: z.enum(["owner", "admin"]).default("owner"),
        plan: z.enum(PLAN_IDS).default("free"),
      })
      .parse(request.body);

    const [existing] = await app.db.select().from(users).where(eq(users.email, body.email.toLowerCase())).limit(1);
    if (existing) throw new AppError(409, "email_taken", "Email already registered");

    const passwordHash = await hashPassword(body.temporary_password);
    const [created] = await app.db
      .insert(users)
      .values({
        id: newId(),
        email: body.email.toLowerCase(),
        username: await generateUniqueUsername(app.db, body.email),
        passwordHash,
        displayName: body.display_name ?? null,
        role: body.role,
        plan: body.plan,
        status: "active",
        emailVerified: true,
        mustChangePassword: true,
      })
      .returning();

    await audit(app, request.authUser!.sub, "user.create", { userId: created.id, email: created.email, role: created.role });
    return reply.code(201).send(publicUser(created));
  });

  app.post("/admin/users/:userId/delete", async (request, reply) => {
    const { userId } = request.params as { userId: string };
    const adminId = request.authUser!.sub;

    if (userId === adminId) throw new AppError(409, "cannot_delete_self", "Cannot delete your own account");

    const [u] = await app.db.select().from(users).where(eq(users.id, userId)).limit(1);
    if (!u) throw new AppError(404, "not_found", "User not found");

    if (u.role === "admin") {
      const [{ count }] = await app.db
        .select({ count: sql<number>`count(*)::int` })
        .from(users)
        .where(eq(users.role, "admin"));
      if (Number(count) <= 1) throw new AppError(409, "last_admin", "Cannot delete the last admin account");
    }

    // Revoke any vehicle shares the user has on other people's vehicles
    await app.db.delete(vehicleShares).where(eq(vehicleShares.userId, userId));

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

    await app.db.update(users).set({ status: "deactivated", authVersion: sql`${users.authVersion} + 1` }).where(eq(users.id, userId));
    await app.db.update(refreshTokens).set({ revokedAt: new Date() }).where(eq(refreshTokens.userId, userId));

    await audit(app, adminId, "user.delete", { userId, email: u.email });
    return reply.code(204).send();
  });

  app.patch("/admin/users/:userId/profile", async (request) => {
    const { userId } = request.params as { userId: string };
    const body = z
      .object({
        display_name: z.string().max(50).optional().nullable(),
        contact_phone: z.string().max(20).optional().nullable(),
        address: z.string().max(500).optional().nullable(),
        plan: z.enum(PLAN_IDS).optional(),
      })
      .parse(request.body ?? {});

    const [u] = await app.db.select().from(users).where(eq(users.id, userId)).limit(1);
    if (!u) throw new AppError(404, "not_found", "User not found");

    const set: Record<string, unknown> = {};
    if (body.display_name !== undefined) set.displayName = body.display_name;
    if (body.contact_phone !== undefined) set.contactPhone = body.contact_phone;
    if (body.address !== undefined) set.address = body.address;
    const planUpdated = body.plan !== undefined ? await changeUserPlan(app.db, userId, body.plan) : null;

    const [profileUpdated] = Object.keys(set).length
      ? await app.db.update(users).set(set).where(eq(users.id, userId)).returning()
      : [u];
    await audit(app, request.authUser!.sub, "user.profile_update", { userId });
    return publicUser(planUpdated ? { ...profileUpdated, plan: planUpdated.plan } : profileUpdated);
  });

  const publicPartner = (row: typeof partners.$inferSelect) => ({
    id: row.id,
    name: row.name,
    type: row.type,
    status: row.status,
    contact_email: row.contactEmail,
    contact_phone: row.contactPhone,
    notes: row.notes,
    updated_at: row.updatedAt.toISOString(),
  });

  app.get("/admin/partners", async (request) => {
    const q = (request.query as { q?: string }).q;
    let rows = await app.db.select().from(partners);
    if (q) {
      const needle = q.toLowerCase();
      rows = rows.filter((p) => p.name.toLowerCase().includes(needle));
    }
    return { items: rows.map(publicPartner) };
  });

  app.post("/admin/partners", async (request, reply) => {
    const body = z
      .object({
        name: z.string().min(1).max(120),
        type: z.enum(["workshop", "insurer"]),
        status: z.enum(["draft", "pending_verification", "verified", "rejected"]).optional(),
        contact_email: z.string().optional().nullable(),
        contact_phone: z.string().optional().nullable(),
        notes: z.string().optional().nullable(),
      })
      .parse(request.body);
    const [row] = await app.db
      .insert(partners)
      .values({
        id: newId(),
        name: body.name,
        type: body.type,
        status: body.status ?? "draft",
        contactEmail: body.contact_email ?? null,
        contactPhone: body.contact_phone ?? null,
        notes: body.notes ?? null,
      })
      .returning();
    await audit(app, request.authUser!.sub, "partner.create", { partnerId: row.id });
    return reply.code(201).send(publicPartner(row));
  });

  app.get("/admin/partners/:partnerId", async (request) => {
    const { partnerId } = request.params as { partnerId: string };
    const [row] = await app.db.select().from(partners).where(eq(partners.id, partnerId)).limit(1);
    if (!row) throw new AppError(404, "not_found", "Partner not found");
    return publicPartner(row);
  });

  app.patch("/admin/partners/:partnerId", async (request) => {
    const { partnerId } = request.params as { partnerId: string };
    const [row] = await app.db.select().from(partners).where(eq(partners.id, partnerId)).limit(1);
    if (!row) throw new AppError(404, "not_found", "Partner not found");
    const body = z
      .object({
        name: z.string().max(120).optional(),
        type: z.enum(["workshop", "insurer"]).optional(),
        status: z.enum(["draft", "pending_verification", "verified", "rejected"]).optional(),
        contact_email: z.string().optional().nullable(),
        contact_phone: z.string().optional().nullable(),
        notes: z.string().optional().nullable(),
      })
      .parse(request.body ?? {});
    const [updated] = await app.db
      .update(partners)
      .set({
        ...(body.name !== undefined ? { name: body.name } : {}),
        ...(body.type !== undefined ? { type: body.type } : {}),
        ...(body.status !== undefined ? { status: body.status } : {}),
        ...(body.contact_email !== undefined ? { contactEmail: body.contact_email } : {}),
        ...(body.contact_phone !== undefined ? { contactPhone: body.contact_phone } : {}),
        ...(body.notes !== undefined ? { notes: body.notes } : {}),
        updatedAt: new Date(),
      })
      .where(eq(partners.id, partnerId))
      .returning();
    await audit(app, request.authUser!.sub, "partner.update", { partnerId, status: updated.status });
    return publicPartner(updated);
  });

  app.get("/admin/mobile-releases", async () => {
    const rows = await app.db.select().from(mobileReleases).orderBy(mobileReleases.platform);
    return { items: rows.map(publicMobileRelease) };
  });

  const appStoreUrl = z.string().max(2048).refine((value) => {
    if (!value.startsWith("https://apps.apple.com/") || /[\s\\]/.test(value)) return false;
    const url = new URL(value);
    return /^\/(?:[a-z]{2}\/)?app\/(?:[^/]+\/)?id[0-9]+\/?$/.test(url.pathname);
  }, "Enter an App Store listing URL");

  const releaseWrite = z.object({
    version: z.string().regex(/^[0-9]{1,9}[.][0-9]{1,9}[.][0-9]{1,9}$/),
    build_number: z.number().int().positive().max(2147483647),
    app_store_url: appStoreUrl.nullish(),
  }).strict();

  app.put("/admin/mobile-releases/:platform", async (request) => {
    const { platform } = releaseParams.parse(request.params);
    const body = releaseWrite.parse(request.body);
    if (platform === "android" && body.app_store_url) {
      throw new AppError(422, "validation", "Only iOS releases can have an App Store URL");
    }
    const values = { version: body.version, buildNumber: body.build_number, appStoreUrl: body.app_store_url ?? null };
    const [row] = await app.db.insert(mobileReleases).values({ platform, ...values })
      .onConflictDoUpdate({ target: mobileReleases.platform, set: values }).returning();
    const release = publicMobileRelease(row);
    await audit(app, request.authUser!.sub, "mobile_release.publish", release);
    return release;
  });

  app.delete("/admin/mobile-releases/:platform", async (request, reply) => {
    const { platform } = releaseParams.parse(request.params);
    const [row] = await app.db.delete(mobileReleases).where(eq(mobileReleases.platform, platform)).returning();
    if (row) await audit(app, request.authUser!.sub, "mobile_release.withdraw", publicMobileRelease(row));
    return reply.code(204).send();
  });

  // ── Maintenance Catalog (platform-global rows only; org copies live under /v1/organizations/:id) ──

  function loadGlobalCatalogItem(itemId: string) {
    return app.db.select().from(maintenanceCatalog).where(eq(maintenanceCatalog.id, itemId)).limit(1)
      .then((rows) => {
        const [row] = rows;
        if (!row) throw new AppError(404, "not_found", "Catalog item not found");
        if (row.orgId != null) throw new AppError(403, "org_copy_readonly", "Organization-owned templates are managed by that organization");
        return row;
      });
  }

  const publicCatalogItem = (row: typeof maintenanceCatalog.$inferSelect) => ({
    id: row.id,
    catalog_key: row.catalogKey,
    name: row.name,
    enabled: row.enabled,
    created_at: row.createdAt.toISOString(),
    updated_at: row.updatedAt.toISOString(),
  });

  app.get("/admin/maintenance-catalog", async () => {
    const rows = await app.db.select().from(maintenanceCatalog)
      .where(isNull(maintenanceCatalog.orgId))
      .orderBy(maintenanceCatalog.sortOrder, maintenanceCatalog.name);
    return { items: rows.map(publicCatalogItem) };
  });

  const catalogWrite = z.object({
    name: z.string().trim().min(1).max(80),
    enabled: z.boolean().optional(),
  }).strict();

  app.post("/admin/maintenance-catalog", async (request, reply) => {
    const body = catalogWrite.parse(request.body);
    const catalogKey = slugify(body.name);
    if (catalogKey === RETIRED_MILEAGE_CATALOG_KEY) {
      throw new AppError(422, "invalid_catalog_item", "Odometer readings are logged from the vehicle card");
    }
    const [existing] = await app.db.select().from(maintenanceCatalog)
      .where(eq(maintenanceCatalog.catalogKey, catalogKey)).limit(1);
    if (existing) throw new AppError(409, "key_taken", "Catalog key already exists (auto-generated from name)");
    const [row] = await app.db.insert(maintenanceCatalog).values({
      id: newId(), catalogKey, name: body.name,
      fuelTypes: ["petrol", "electric", "hybrid_plugin"],
      enabled: body.enabled ?? true,
    }).returning();
    await audit(app, request.authUser!.sub, "catalog.create", { catalogKey: row.catalogKey });
    return reply.code(201).send(publicCatalogItem(row));
  });

  app.patch("/admin/maintenance-catalog/:itemId", async (request) => {
    const { itemId } = request.params as { itemId: string };
    await loadGlobalCatalogItem(itemId);
    const body = catalogWrite.partial().parse(request.body ?? {});
    const [updated] = await app.db.update(maintenanceCatalog).set({
      ...(body.name !== undefined ? { name: body.name } : {}),
      ...(body.enabled !== undefined ? { enabled: body.enabled } : {}),
      intervalDays: null,
      intervalDistance: null,
      updatedAt: new Date(),
    }).where(eq(maintenanceCatalog.id, itemId)).returning();
    await audit(app, request.authUser!.sub, "catalog.update", { catalogKey: updated.catalogKey });
    return publicCatalogItem(updated);
  });

  app.delete("/admin/maintenance-catalog/:itemId", async (request, reply) => {
    const { itemId } = request.params as { itemId: string };
    const row = await loadGlobalCatalogItem(itemId);
    await app.db.delete(maintenanceCatalog).where(eq(maintenanceCatalog.id, itemId));
    await audit(app, request.authUser!.sub, "catalog.delete", { catalogKey: row.catalogKey });
    return reply.code(204).send();
  });

  // Legacy reconciliation endpoints
  async function audit(
    app: { db: import("../db/client.js").Db },
    adminUserId: string,
    action: string,
    detail: Record<string, unknown>,
  ) {
    await app.db.insert(auditEvents).values({ adminUserId, action, detail });
  }

  const legacyReconciliationQuery = z.object({
    status: z.enum(["pending", "reconciled", "quarantined"]).optional(),
  });

  app.get("/admin/legacy-reconciliation", async (request) => {
    const query = legacyReconciliationQuery.parse(request.query);
    const conditions = [];
    if (query.status) conditions.push(eq(transferredVehicles.status, query.status));

    const legacyTransfers = await app.db
      .select({
        id: transferredVehicles.id,
        vehicleId: transferredVehicles.vehicleId,
        orgId: transferredVehicles.orgId,
        buyerUserId: transferredVehicles.buyerUserId,
        status: transferredVehicles.status,
        transferredAt: transferredVehicles.transferredAt,
        handoverId: transferredVehicles.handoverId,
        warrantyInstanceId: transferredVehicles.warrantyInstanceId,
      })
      .from(transferredVehicles)
      .where(isNull(transferredVehicles.handoverId))
      .orderBy(desc(transferredVehicles.transferredAt))
      .limit(200);

    return { items: legacyTransfers };
  });

  const reconcileBody = z.object({
    transfer_id: uuid,
    ownership_period_id: uuid,
    records: z.array(z.object({
      entity_type: z.enum(["plan_items", "service_records", "fuel_logs", "expenses", "documents", "parts", "work_orders", "inspections", "media_objects"]),
      entity_id: uuid,
    })).min(1).max(500),
    evidence_note: z.string().trim().min(1).max(2000),
  });

  app.post("/admin/legacy-reconciliation/resolve", async (request) => {
    const body = reconcileBody.parse(request.body);
    if (new Set(body.records.map((record) => `${record.entity_type}:${record.entity_id}`)).size !== body.records.length) {
      throw new AppError(422, "duplicate_record", "A record may appear only once in a reconciliation batch");
    }
    return app.db.transaction(async (tx) => {
      const [transfer] = await tx.select().from(transferredVehicles)
        .where(eq(transferredVehicles.id, body.transfer_id)).for("update").limit(1);
      if (!transfer) throw new AppError(404, "transfer_not_found", "Transfer not found");
      if (transfer.handoverId) throw new AppError(409, "handover_exists", "Transfer already has handover linkage");
      const [period] = await tx.select().from(vehicleOwnershipPeriods)
        .where(and(eq(vehicleOwnershipPeriods.id, body.ownership_period_id), eq(vehicleOwnershipPeriods.vehicleId, transfer.vehicleId)))
        .limit(1);
      if (!period || (period.orgId !== transfer.orgId && period.userId !== transfer.buyerUserId)) {
        throw new AppError(422, "invalid_ownership_period", "Choose an ownership period for this vehicle belonging to the transfer organization or buyer");
      }
      await tx.execute(sql`SELECT set_config('app.allow_ownership_reconciliation', 'on', true)`);
      const tables = { plan_items: planItems, service_records: serviceRecords, fuel_logs: fuelLogs,
        expenses, documents, parts, work_orders: workOrders, inspections, media_objects: mediaObjects };
      for (const record of body.records) {
        const table = tables[record.entity_type];
        const [updated] = await tx.update(table).set({ ownershipPeriodId: period.id })
          .where(and(eq(table.id, record.entity_id), eq(table.vehicleId, transfer.vehicleId), isNull(table.ownershipPeriodId)))
          .returning({ id: table.id });
        if (!updated) throw new AppError(409, "record_not_reconcilable", `Record ${record.entity_type}/${record.entity_id} is missing, already attributed, or belongs to another vehicle`);
        await tx.update(ownershipMigrationReviews).set({ resolvedAt: new Date() })
          .where(and(eq(ownershipMigrationReviews.entityType, record.entity_type), eq(ownershipMigrationReviews.entityId, record.entity_id)));
      }
      await tx.update(transferredVehicles).set({ status: "reconciled" }).where(eq(transferredVehicles.id, transfer.id));
      await tx.insert(auditEvents).values({
        adminUserId: request.authUser!.sub,
        action: "legacy.reconcile",
        detail: {
          transfer_id: transfer.id, vehicle_id: transfer.vehicleId, ownership_period_id: period.id,
          records: body.records, evidence_note: body.evidence_note,
        },
      });
      return { transfer_id: transfer.id, ownership_period_id: period.id, attributed_count: body.records.length, status: "reconciled" };
    });
  });


}
