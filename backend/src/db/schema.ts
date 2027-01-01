import {
  bigint,
  check,
  primaryKey,
  foreignKey,
  bigserial,
  boolean,
  date,
  doublePrecision,
  integer,
  jsonb,
  numeric,
  pgEnum,
  pgTable,
  text,
  timestamp,
  uuid,
  index,
  unique,
  uniqueIndex,
} from "drizzle-orm/pg-core";
import { sql } from "drizzle-orm";

export const roleEnum = pgEnum("user_role", ["owner", "admin"]);
export const planEnum = pgEnum("user_plan", ["free", "lite", "standard", "fleet"]);
export const accountStatusEnum = pgEnum("account_status", ["active", "deactivated"]);
export const vehicleFuelEnum = pgEnum("vehicle_fuel_type", ["petrol", "electric", "hybrid_plugin"]);
export const mileageUnitEnum = pgEnum("mileage_unit", ["mi", "km"]);
export const documentCategoryEnum = pgEnum("document_category", [
  "insurance",
  "registration",
  "invoice",
  "warranty",
  "receipt",
  "other",
]);
export const expenseCategoryEnum = pgEnum("expense_category", [
  "fuel",
  "maintenance",
  "insurance",
  "parking",
  "tolls",
  "parts",
  "other",
]);
export const partnerTypeEnum = pgEnum("partner_type", ["workshop", "insurer"]);
export const partnerStatusEnum = pgEnum("partner_status", [
  "draft",
  "pending_verification",
  "verified",
  "rejected",
]);
export const fuelKindEnum = pgEnum("fuel_kind", ["liquid", "electric"]);
export const fuelLogKindEnum = pgEnum("fuel_log_kind", ["refuel", "charge"]);
export const changeOpEnum = pgEnum("change_op", ["upsert", "archive", "delete"]);
export const notificationStatusEnum = pgEnum("notification_status", [
  "unread",
  "read",
  "done",
  "dismissed",
]);
export const dueReasonEnum = pgEnum("due_reason", ["date", "mileage", "both"]);
export const shareStatusEnum = pgEnum("share_status", ["pending", "active", "revoked"]);
export const shareAccessEnum = pgEnum("share_access", ["view", "add_edit_own"]);
export const organizationTypeEnum = pgEnum("organization_type", [
  "showroom",
  "dealership",
  "taxi_fleet",
  "rental",
  "commercial",
  "logistics",
]);
export const organizationPlanEnum = pgEnum("organization_plan", ["enterprise"]);
export const organizationStatusEnum = pgEnum("organization_status", ["pending", "active", "suspended", "archived"]);
export const organizationRoleEnum = pgEnum("organization_role", ["org_admin", "org_manager", "org_mechanic", "org_driver"]);
export const lifecycleTemplateEnum = pgEnum("lifecycle_template", ["showroom", "taxi_fleet", "rental", "commercial"]);
export const assignmentStatusEnum = pgEnum("assignment_status", ["active", "completed"]);
export const workOrderIssueTypeEnum = pgEnum("work_order_issue_type", ["breakdown", "accident", "wear_tear", "scheduled_service", "other"]);
export const workOrderUrgencyEnum = pgEnum("work_order_urgency", ["low", "medium", "high", "critical"]);
export const workOrderStatusEnum = pgEnum("work_order_status", ["reported", "in_progress", "completed", "cancelled"]);
export const warrantyStatusEnum = pgEnum("warranty_status", ["active", "expired", "voided"]);
export const inspectionTypeEnum = pgEnum("inspection_type", ["pre_trip", "post_trip", "random"]);
export const inspectionStatusEnum = pgEnum("inspection_status", ["in_progress", "completed", "failed"]);
export const vehicleImportStatusEnum = pgEnum("vehicle_import_status", ["processing", "completed", "failed"]);

export const plans = pgTable("plans", {
  id: text("id").primaryKey(),
  name: text("name").notNull(),
  vehicleLimit: integer("vehicle_limit"),
  sharingLimit: integer("sharing_limit"),
  storageBytes: bigint("storage_bytes", { mode: "number" }),
  aiTier: text("ai_tier").notNull(),
  priceMonthlyMmk: integer("price_monthly_mmk").notNull().default(0),
  priceAnnualMmk: integer("price_annual_mmk").notNull().default(0),
  priceMonthlyUsd: numeric("price_monthly_usd", { precision: 12, scale: 2 }),
  priceAnnualUsd: numeric("price_annual_usd", { precision: 12, scale: 2 }),
  priceVersion: integer("price_version").notNull().default(1),
  stripePriceId: text("stripe_price_id"),
  localGatewayPlanId: text("local_gateway_plan_id"),
});

export const users = pgTable("users", {
  currency: text("currency").notNull().default("MMK"),
  currencyLockedAt: timestamp("currency_locked_at", { withTimezone: true }),
  id: uuid("id").primaryKey(),
  email: text("email").unique(),
  username: text("username").notNull().unique(),
  passwordHash: text("password_hash"),
  billingManaged: boolean("billing_managed").notNull().default(false),
  freeVehicleId: uuid("free_vehicle_id"),
  appleCheckoutPendingUntil: timestamp("apple_checkout_pending_until", { withTimezone: true }),
  authVersion: integer("auth_version").notNull().default(0),
  displayName: text("display_name"),
  profilePhotoMediaId: uuid("profile_photo_media_id"),
  contactPhone: text("contact_phone"),
  address: text("address"),
  role: roleEnum("role").notNull().default("owner"),
  plan: planEnum("plan").notNull().default("free"),
  status: accountStatusEnum("status").notNull().default("active"),
  emailVerified: boolean("email_verified").notNull().default(false),
  emailRemindersEnabled: boolean("email_reminders_enabled").notNull().default(false),
  emailReminderLeadDays: integer("email_reminder_lead_days").notNull().default(30),
  mustChangePassword: boolean("must_change_password").notNull().default(false),
  activeVehicleId: uuid("active_vehicle_id"),
  createdAt: timestamp("created_at", { withTimezone: true }).notNull().defaultNow(),
});

export const vehicles = pgTable("vehicles", {
  id: uuid("id").primaryKey(),
  userId: uuid("user_id")
    .notNull()
    .references(() => users.id),
  name: text("name").notNull(),
  nickname: text("nickname"),
  make: text("make").notNull(),
  model: text("model").notNull(),
  year: integer("year").notNull(),
  licensePlate: text("license_plate").notNull(),
  vin: text("vin"),
  color: text("color"),
  fuelType: vehicleFuelEnum("fuel_type").notNull(),
  vehicleClass: text("vehicle_class").notNull().default("car"),
  mileage: numeric("mileage", { precision: 12, scale: 1 }).notNull(),
  mileageUnit: mileageUnitEnum("mileage_unit").notNull().default("mi"),
  purchaseDate: date("purchase_date"),
  baseCurrency: text("base_currency"),
  allowMemberCurrency: boolean("allow_member_currency").notNull().default(false),
  purchaseCurrency: text("purchase_currency").notNull().default("MMK"),
  purchasePrice: numeric("purchase_price", { precision: 12, scale: 2 }),
  photoMediaId: uuid("photo_media_id"),
  archived: boolean("archived").notNull().default(false),
  archivedAt: timestamp("archived_at", { withTimezone: true }),
  updatedAt: timestamp("updated_at", { withTimezone: true }).notNull().defaultNow(),
});

export const refreshTokens = pgTable("refresh_tokens", {
  id: uuid("id").primaryKey(),
  userId: uuid("user_id")
    .notNull()
    .references(() => users.id),
  familyId: uuid("family_id"),  // nullable for migration period
  tokenHash: text("token_hash").notNull(),
  audience: text("audience").notNull().default("dco-owner"),
  expiresAt: timestamp("expires_at", { withTimezone: true }).notNull(),
  revokedAt: timestamp("revoked_at", { withTimezone: true }),
  createdAt: timestamp("created_at", { withTimezone: true }).notNull().defaultNow(),
});

export const emailTokens = pgTable("email_tokens", {
  id: uuid("id").primaryKey(),
  userId: uuid("user_id")
    .notNull()
    .references(() => users.id),
  purpose: text("purpose").notNull(),
  tokenHash: text("token_hash").notNull(),
  expiresAt: timestamp("expires_at", { withTimezone: true }).notNull(),
  usedAt: timestamp("used_at", { withTimezone: true }),
});

export const deviceTokens = pgTable("device_tokens", {
  id: uuid("id").primaryKey(),
  userId: uuid("user_id")
    .notNull()
    .references(() => users.id),
  token: text("token").notNull(),
  platform: text("platform").notNull(),
  createdAt: timestamp("created_at", { withTimezone: true }).notNull().defaultNow(),
});

export const mediaObjects = pgTable("media_objects", {
  ownershipPeriodId: uuid("ownership_period_id").references(() => vehicleOwnershipPeriods.id),
  ownerOrgId: uuid("owner_org_id"),
  vehicleId: uuid("vehicle_id").references(() => vehicles.id),
  id: uuid("id").primaryKey(),
  userId: uuid("user_id")
    .notNull()
    .references(() => users.id),
  blobKey: text("blob_key").notNull(),
  contentType: text("content_type").notNull(),
  byteSize: integer("byte_size").notNull(),
  sha256: text("sha256"),
  purpose: text("purpose"),
  createdAt: timestamp("created_at", { withTimezone: true }).notNull().defaultNow(),
});

export const mediaCleanup = pgTable("media_cleanup", {
  mediaId: uuid("media_id").primaryKey().references(() => mediaObjects.id, { onDelete: "cascade" }),
  createdAt: timestamp("created_at", { withTimezone: true }).notNull().defaultNow(),
});

export const drivingLicenses = pgTable("driving_licenses", {
  id: uuid("id").primaryKey(),
  userId: uuid("user_id")
    .notNull()
    .unique()
    .references(() => users.id, { onDelete: "cascade" }),
  licenseNumber: text("license_number"),
  expiryDate: date("license_expiry_date"),
  createdAt: timestamp("created_at", { withTimezone: true }).notNull().defaultNow(),
  updatedAt: timestamp("updated_at", { withTimezone: true }).notNull().defaultNow(),
});

// Principal identity and time boundaries are constrained by migration 0040.
export const vehicleOwnershipPeriods = pgTable("vehicle_ownership_periods", {
  id: uuid("id").primaryKey().defaultRandom(),
  vehicleId: uuid("vehicle_id").notNull().references(() => vehicles.id, { onDelete: "cascade" }),
  userId: uuid("user_id").references(() => users.id),
  orgId: uuid("org_id").references(() => organizations.id),
  startedAt: timestamp("started_at", { withTimezone: true }).notNull().defaultNow(),
  endedAt: timestamp("ended_at", { withTimezone: true }),
  origin: text("origin").notNull(),
}, (table) => ({
  current: uniqueIndex("vehicle_ownership_period_current").on(table.vehicleId).where(sql`${table.endedAt} IS NULL`),
  organization: index("vehicle_ownership_period_org").on(table.orgId, table.vehicleId),
  principal: check("ownership_period_principal", sql`(${table.userId} IS NULL) <> (${table.orgId} IS NULL)`),
}));

export const routeTemplates = pgTable("route_templates", {
  id: uuid("id").primaryKey(),
  orgId: uuid("org_id").notNull().references(() => organizations.id),
  plan: jsonb("plan").notNull(),
  revision: integer("revision").notNull().default(1),
  archived: boolean("archived").notNull().default(false),
});

export const routeRuns = pgTable("route_runs", {
  id: uuid("id").primaryKey(),
  orgId: uuid("org_id").notNull().references(() => organizations.id),
  vehicleId: uuid("vehicle_id").notNull().references(() => vehicles.id),
  ownershipPeriodId: uuid("ownership_period_id").notNull().references(() => vehicleOwnershipPeriods.id),
  templateId: uuid("template_id").notNull().references(() => routeTemplates.id),
  templateRevision: integer("template_revision").notNull(),
  plan: jsonb("plan").notNull(),
  scheduledAt: timestamp("scheduled_at", { withTimezone: true }).notNull(),
  revision: integer("revision").notNull().default(1),
  driverId: uuid("driver_id").notNull().references(() => users.id),
  assignmentId: uuid("assignment_id").notNull().references(() => driverAssignments.id),
  state: text("state").notNull().default("published"),
});

export const routeEvents = pgTable("route_events", {
  id: uuid("id").primaryKey(),
  runId: uuid("run_id").notNull().references(() => routeRuns.id),
  actorId: uuid("actor_id").notNull().references(() => users.id),
  runRevision: integer("run_revision").notNull(),
  payload: jsonb("payload").notNull(),
  eventAt: timestamp("event_at", { withTimezone: true }).notNull(),
  receivedAt: timestamp("received_at", { withTimezone: true }).notNull().defaultNow(),
  status: text("status").notNull().default("accepted"),
  decisionBy: uuid("decision_by").references(() => users.id),
});

export const trips = pgTable("trips", {
  id: uuid("id").primaryKey(),
  vehicleId: uuid("vehicle_id").notNull().references(() => vehicles.id),
  ownershipPeriodId: uuid("ownership_period_id").notNull().references(() => vehicleOwnershipPeriods.id),
  orgId: uuid("org_id").references(() => organizations.id),
  createdBy: uuid("created_by").notNull().references(() => users.id),
  origin: text("origin"),
  driverLabel: text("driver_label"),
  note: text("note"),
  destination: text("destination").notNull(),
  purpose: text("purpose").notNull(),
  billable: boolean("billable"),
  startedAt: timestamp("started_at", { withTimezone: true }).notNull(),
  endedAt: timestamp("ended_at", { withTimezone: true }).notNull(),
  startOdometer: numeric("start_odometer", { precision: 12, scale: 1 }).notNull(),
  endOdometer: numeric("end_odometer", { precision: 12, scale: 1 }).notNull(),
  odometerUnit: mileageUnitEnum("odometer_unit").notNull(),
  routeRunId: uuid("route_run_id").references(() => routeRuns.id),
  routeRunRevision: integer("route_run_revision"),
  voidedAt: timestamp("voided_at", { withTimezone: true }),
  adminCorrectedBy: uuid("admin_corrected_by").references(() => users.id),
  revision: integer("revision").notNull().default(1),
});

export const tripAmendments = pgTable("trip_amendments", {
  id: uuid("id").primaryKey(),
  tripId: uuid("trip_id").notNull().references(() => trips.id),
  actorId: uuid("actor_id").notNull().references(() => users.id),
  request: jsonb("request").notNull(),
  prior: jsonb("prior").notNull(),
  createdAt: timestamp("created_at", { withTimezone: true }).notNull().defaultNow(),
});

export const tripExpenseLinks = pgTable("trip_expense_links", {
  tripId: uuid("trip_id").notNull().references(() => trips.id),
  kind: text("kind").notNull(),
  sourceId: uuid("source_id").notNull(),
}, (table) => ({ key: primaryKey({ columns: [table.kind, table.sourceId] }) }));

export const tripTrackBatches = pgTable("trip_track_batches", {
  tripId: uuid("trip_id").notNull().references(() => trips.id),
  batchId: uuid("batch_id").notNull(),
  points: jsonb("points").notNull(),
  receivedAt: timestamp("received_at", { withTimezone: true }).notNull().defaultNow(),
}, (table) => ({ key: primaryKey({ columns: [table.tripId, table.batchId] }) }));

export const tripTrackSummaries = pgTable("trip_track_summaries", {
  tripId: uuid("trip_id").primaryKey().references(() => trips.id),
  distanceKm: doublePrecision("distance_km"),
  complete: boolean("complete").notNull(),
  pointCount: integer("point_count").notNull(),
  batchIds: uuid("batch_ids").array().notNull(),
  removed: boolean("removed").notNull().default(false),
  expiresAt: timestamp("expires_at", { withTimezone: true }).notNull(),
});

export const ownershipMigrationReviews = pgTable("ownership_migration_reviews", {
  entityType: text("entity_type").notNull(),
  entityId: uuid("entity_id").notNull(),
  vehicleId: uuid("vehicle_id").notNull().references(() => vehicles.id, { onDelete: "cascade" }),
  reason: text("reason").notNull(),
  resolvedAt: timestamp("resolved_at", { withTimezone: true }),
}, (table) => ({ key: primaryKey({ columns: [table.entityType, table.entityId] }) }));

export const planItems = pgTable("plan_items", {
  ownershipPeriodId: uuid("ownership_period_id").references(() => vehicleOwnershipPeriods.id),
  id: uuid("id").primaryKey(),
  vehicleId: uuid("vehicle_id")
    .notNull()
    .references(() => vehicles.id),
  name: text("name").notNull(),
  intervalDays: integer("interval_days"),
  baselineDueOn: date("baseline_due_on"),
  baselineDueMileage: numeric("baseline_due_mileage", { precision: 12, scale: 1 }),
  baselineEnabled: boolean("baseline_enabled").notNull().default(true),
  manualOn: date("manual_on"),
  manualServiceId: uuid("manual_service_id"),
  timeCount: integer("time_count"),
  timeUnit: text("time_unit"),
  warningDays: integer("warning_days"),
  warningDistance: numeric("warning_distance", { precision: 12, scale: 1 }),
  intervalDistance: numeric("interval_distance", { precision: 12, scale: 1 }),
  nextDueMileage: numeric("next_due_mileage", { precision: 12, scale: 1 }),
  nextDueOn: date("next_due_on"),
  enabled: boolean("enabled").notNull().default(true),
  initialServiceRequired: boolean("initial_service_required").notNull().default(false),
  notes: text("notes"),
  catalogKey: text("catalog_key"),
  createdBy: uuid("created_by").references(() => users.id),
});

export const serviceRecords = pgTable("service_records", {
  isReading: boolean("is_reading").notNull().default(false),
  ownershipPeriodId: uuid("ownership_period_id").references(() => vehicleOwnershipPeriods.id),
  title: text("title"),
  currency: text("currency").notNull().default("MMK"),
  revision: integer("revision").notNull().default(1),
  adminCorrectedBy: uuid("admin_corrected_by").references(() => users.id),
  id: uuid("id").primaryKey(),
  vehicleId: uuid("vehicle_id")
    .notNull()
    .references(() => vehicles.id),
  servicedOn: date("serviced_on").notNull(),
  odometer: numeric("odometer", { precision: 12, scale: 1 }),
  totalCost: numeric("total_cost", { precision: 12, scale: 2 }).notNull(),
  workshopName: text("workshop_name"),
  notes: text("notes"),
  receiptMediaId: uuid("receipt_media_id"),
  createdBy: uuid("created_by").references(() => users.id),
});

export const serviceRecordItems = pgTable("service_record_items", {
  id: uuid("id").primaryKey(),
  serviceRecordId: uuid("service_record_id")
    .notNull()
    .references(() => serviceRecords.id),
  planItemId: uuid("plan_item_id"),
  name: text("name").notNull(),
  lineCost: numeric("line_cost", { precision: 12, scale: 2 }),
});

export const parts = pgTable("parts", {
  ownershipPeriodId: uuid("ownership_period_id").references(() => vehicleOwnershipPeriods.id),
  revision: integer("revision").notNull().default(1),
  adminCorrectedBy: uuid("admin_corrected_by").references(() => users.id),
  id: uuid("id").primaryKey(),
  vehicleId: uuid("vehicle_id")
    .notNull()
    .references(() => vehicles.id),
  name: text("name").notNull(),
  brand: text("brand"),
  partNumber: text("part_number"),
  notes: text("notes"),
  createdBy: uuid("created_by").references(() => users.id),
});

export const serviceRecordParts = pgTable("service_record_parts", {
  id: uuid("id").primaryKey(),
  serviceRecordId: uuid("service_record_id")
    .notNull()
    .references(() => serviceRecords.id),
  partId: uuid("part_id").references(() => parts.id),
  name: text("name").notNull(),
});

export const fuelTypes = pgTable("fuel_types", {
  id: uuid("id").primaryKey(),
  userId: uuid("user_id")
    .notNull()
    .references(() => users.id),
  name: text("name").notNull(),
  kind: fuelKindEnum("kind").notNull(),
  unit: text("unit").notNull(),
});

export const fuelLogs = pgTable("fuel_logs", {
  ownershipPeriodId: uuid("ownership_period_id").references(() => vehicleOwnershipPeriods.id),
  currency: text("currency").notNull().default("MMK"),
  revision: integer("revision").notNull().default(1),
  adminCorrectedBy: uuid("admin_corrected_by").references(() => users.id),
  id: uuid("id").primaryKey(),
  userId: uuid("user_id")
    .notNull()
    .references(() => users.id),
  vehicleId: uuid("vehicle_id")
    .notNull()
    .references(() => vehicles.id),
  kind: fuelLogKindEnum("kind").notNull(),
  batteryLevel: integer("battery_level"),
  batteryLevelBefore: integer("battery_level_before"),
  fillStatus: text("fill_status").notNull().default("unknown"),
  fuelTypeId: uuid("fuel_type_id"),
  fuelTypeName: text("fuel_type_name").notNull(),
  unit: text("unit").notNull(),
  loggedOn: date("logged_on").notNull(),
  amount: numeric("amount", { precision: 12, scale: 3 }).notNull(),
  cost: numeric("cost", { precision: 12, scale: 2 }).notNull(),
  odometer: numeric("odometer", { precision: 12, scale: 3 }),
});

export const documents = pgTable("documents", {
  ownershipPeriodId: uuid("ownership_period_id").references(() => vehicleOwnershipPeriods.id),
  revision: integer("revision").notNull().default(1),
  adminCorrectedBy: uuid("admin_corrected_by").references(() => users.id),
  id: uuid("id").primaryKey(),
  vehicleId: uuid("vehicle_id")
    .notNull()
    .references(() => vehicles.id),
  name: text("name").notNull(),
  category: documentCategoryEnum("category").notNull(),
  notes: text("notes"),
  expiresOn: date("expires_on"),
  mediaId: uuid("media_id"),
  createdBy: uuid("created_by").references(() => users.id),
  createdAt: timestamp("created_at", { withTimezone: true }).notNull().defaultNow(),
});

export const documentLinks = pgTable("document_links", {
  id: uuid("id").primaryKey(),
  documentId: uuid("document_id").notNull().references(() => documents.id, { onDelete: "cascade" }),
  serviceRecordId: uuid("service_record_id").references(() => serviceRecords.id, { onDelete: "cascade" }),
  fuelLogId: uuid("fuel_log_id").references(() => fuelLogs.id, { onDelete: "cascade" }),
  expenseId: uuid("expense_id").references(() => expenses.id, { onDelete: "cascade" }),
});

export const expenses = pgTable("expenses", {
  ownershipPeriodId: uuid("ownership_period_id").references(() => vehicleOwnershipPeriods.id),
  currency: text("currency").notNull().default("MMK"),
  sourceKind: text("source_kind"),
  sourceId: uuid("source_id"),
  revision: integer("revision").notNull().default(1),
  adminCorrectedBy: uuid("admin_corrected_by").references(() => users.id),
  id: uuid("id").primaryKey(),
  vehicleId: uuid("vehicle_id")
    .notNull()
    .references(() => vehicles.id),
  category: expenseCategoryEnum("category").notNull(),
  amount: numeric("amount", { precision: 12, scale: 2 }).notNull(),
  incurredOn: date("incurred_on").notNull(),
  notes: text("notes"),
  receiptMediaId: uuid("receipt_media_id"),
  createdBy: uuid("created_by").references(() => users.id),
});

export const expenseParts = pgTable("expense_parts", {
  id: uuid("id").primaryKey(),
  expenseId: uuid("expense_id")
    .notNull()
    .references(() => expenses.id),
  partId: uuid("part_id")
    .notNull()
    .references(() => parts.id),
  name: text("name").notNull(),
});

export const notificationFeed = pgTable("notification_feed", {
  id: uuid("id").primaryKey(),
  userId: uuid("user_id")
    .notNull()
    .references(() => users.id),
  vehicleId: uuid("vehicle_id").references(() => vehicles.id),
  planItemId: uuid("plan_item_id"),
  title: text("title").notNull(),
  body: text("body").notNull(),
  status: notificationStatusEnum("status").notNull().default("unread"),
  dueReason: dueReasonEnum("due_reason"),
  createdAt: timestamp("created_at", { withTimezone: true }).notNull().defaultNow(),
});

export const reminderEmailDeliveries = pgTable("reminder_email_deliveries", {
  id: uuid("id").primaryKey(),
  userId: uuid("user_id")
    .notNull()
    .references(() => users.id, { onDelete: "cascade" }),
  vehicleId: uuid("vehicle_id")
    .notNull()
    .references(() => vehicles.id, { onDelete: "cascade" }),
  planItemId: uuid("plan_item_id")
    .notNull()
    .references(() => planItems.id, { onDelete: "cascade" }),
  cycleKey: text("cycle_key").notNull(),
  kind: text("kind").$type<"upcoming" | "due">().notNull(),
  recipient: text("recipient").notNull(),
  attempts: integer("attempts").notNull().default(0),
  lastAttemptAt: timestamp("last_attempt_at", { withTimezone: true }),
  sentAt: timestamp("sent_at", { withTimezone: true }),
  lastError: text("last_error"),
  createdAt: timestamp("created_at", { withTimezone: true }).notNull().defaultNow(),
}, (table) => ({
  cycleUnique: uniqueIndex("reminder_email_deliveries_cycle_unique")
    .on(table.planItemId, table.cycleKey, table.kind),
  userIndex: index("reminder_email_deliveries_user_idx").on(table.userId),
}));

export const changeLog = pgTable("change_log", {
  seq: bigint("seq", { mode: "number" }).primaryKey().generatedAlwaysAsIdentity(),
  userId: uuid("user_id")
    .notNull()
    .references(() => users.id),
  entityType: text("entity_type").notNull(),
  entityId: uuid("entity_id").notNull(),
  op: changeOpEnum("op").notNull(),
  payload: jsonb("payload").notNull(),
  serverTs: timestamp("server_ts", { withTimezone: true }).notNull().defaultNow(),
}, (table) => ({
  planItemDeleteIndex: index("change_log_plan_item_delete_idx").on(table.userId, table.entityId)
    .where(sql`${table.entityType} = 'plan_item' AND ${table.op} = 'delete'`),
}));

export const partners = pgTable("partners", {
  id: uuid("id").primaryKey(),
  name: text("name").notNull(),
  type: partnerTypeEnum("type").notNull(),
  status: partnerStatusEnum("status").notNull().default("draft"),
  contactEmail: text("contact_email"),
  contactPhone: text("contact_phone"),
  notes: text("notes"),
  updatedAt: timestamp("updated_at", { withTimezone: true }).notNull().defaultNow(),
});

export const auditEvents = pgTable("audit_events", {
  id: bigint("id", { mode: "number" }).primaryKey().generatedAlwaysAsIdentity(),
  adminUserId: uuid("admin_user_id").references(() => users.id),
  scope: text("scope", { enum: ["platform", "fleet"] }),
  orgId: uuid("org_id"),
  operationId: uuid("operation_id"),
  snapshot: jsonb("snapshot"),
  snapshotVersion: integer("snapshot_version").notNull().default(1),
  action: text("action").notNull(),
  detail: jsonb("detail").notNull(),
  at: timestamp("at", { withTimezone: true }).notNull().defaultNow(),
});

export const vehicleShares = pgTable("vehicle_shares", {
  id: uuid("id").primaryKey(),
  vehicleId: uuid("vehicle_id")
    .notNull()
    .references(() => vehicles.id, { onDelete: "cascade" }),
  userId: uuid("user_id")
    .notNull()
    .references(() => users.id, { onDelete: "cascade" }),
  grantedBy: uuid("granted_by")
    .notNull()
    .references(() => users.id),
  accessLevel: shareAccessEnum("access_level").notNull(),
  status: shareStatusEnum("status").notNull().default("pending"),
  invitedEmail: text("invited_email"),
  shareCode: text("share_code").unique(),
  qrCodeData: jsonb("qr_code_data"),
  acceptedAt: timestamp("accepted_at", { withTimezone: true }),
  createdAt: timestamp("created_at", { withTimezone: true }).notNull().defaultNow(),
}, (table) => ({
  uniqueVehicleUser: unique().on(table.vehicleId, table.userId),
}));

export const vehicleShareInvitations = pgTable("vehicle_share_invitations", {
  id: uuid("id").primaryKey(),
  vehicleId: uuid("vehicle_id")
    .notNull()
    .references(() => vehicles.id, { onDelete: "cascade" }),
  invitedEmail: text("invited_email"),
  invitedBy: uuid("invited_by")
    .notNull()
    .references(() => users.id),
  accessLevel: shareAccessEnum("access_level").notNull().default("view"),
  token: text("token").notNull().unique(),
  shareCode: text("share_code").unique(),
  expiresAt: timestamp("expires_at", { withTimezone: true }).notNull(),
  createdAt: timestamp("created_at", { withTimezone: true }).notNull().defaultNow(),
  acceptedAt: timestamp("accepted_at", { withTimezone: true }),
  acceptedBy: uuid("accepted_by").references(() => users.id),
});

export const organizations = pgTable("organizations", {
  currency: text("currency"),
  currencyLockedAt: timestamp("currency_locked_at", { withTimezone: true }),
  billingMigrated: boolean("billing_migrated").notNull().default(true),
  id: uuid("id").primaryKey(),
  name: text("name").notNull(),
  type: organizationTypeEnum("type").notNull(),
  plan: organizationPlanEnum("plan").notNull().default("enterprise"),
  status: organizationStatusEnum("status").notNull().default("pending"),
  adminUserId: uuid("admin_user_id").notNull().references(() => users.id),
  createdBy: uuid("created_by").notNull().references(() => users.id),
  activatedBy: uuid("activated_by").references(() => users.id),
  activatedAt: timestamp("activated_at", { withTimezone: true }),
  contactEmail: text("contact_email"),
  contactPhone: text("contact_phone"),
  settings: jsonb("settings").notNull().default(sql`'{}'::jsonb`),
  createdAt: timestamp("created_at", { withTimezone: true }).notNull().defaultNow(),
  updatedAt: timestamp("updated_at", { withTimezone: true }).notNull().defaultNow(),
}, (table) => ({
  activeAdminUnique: uniqueIndex("organizations_admin_active_unique")
    .on(table.adminUserId)
    .where(sql`${table.status} <> 'archived'`),
  statusIndex: index("organizations_status_idx").on(table.status),
}));

export const organizationMembers = pgTable("organization_members", {
  displayCurrency: text("display_currency"),
  id: uuid("id").primaryKey(),
  orgId: uuid("org_id").notNull().references(() => organizations.id, { onDelete: "cascade" }),
  userId: uuid("user_id").notNull().references(() => users.id, { onDelete: "cascade" }),
  role: organizationRoleEnum("role").notNull(),
  status: text("status").notNull().default("active"),
  canCompleteHandover: boolean("can_complete_handover").notNull().default(false),
  joinedAt: timestamp("joined_at", { withTimezone: true }).notNull().defaultNow(),
  invitedBy: uuid("invited_by").references(() => users.id),
}, (table) => ({
  oneOrganizationPerUser: unique().on(table.userId),
  organizationMemberUnique: unique().on(table.orgId, table.userId),
  orgIndex: index("organization_members_org_idx").on(table.orgId),
}));

export const organizationVehicles = pgTable("organization_vehicles", {
  id: uuid("id").primaryKey(),
  orgId: uuid("org_id").notNull().references(() => organizations.id, { onDelete: "cascade" }),
  vehicleId: uuid("vehicle_id").notNull().references(() => vehicles.id),
  lifecycleTemplate: lifecycleTemplateEnum("lifecycle_template").notNull(),
  maintenanceTemplateClass: text("maintenance_template_class"),
  status: text("status").notNull(),
  revenueLabel: text("revenue_label"),
  addedBy: uuid("added_by").notNull().references(() => users.id),
  addedAt: timestamp("added_at", { withTimezone: true }).notNull().defaultNow(),
  updatedAt: timestamp("updated_at", { withTimezone: true }).notNull().defaultNow(),
}, (table) => ({
  vehicleUnique: unique().on(table.vehicleId),
  organizationIndex: index("organization_vehicles_org_idx").on(table.orgId),
}));

export const fleetAgreementKindEnum = pgEnum("fleet_agreement_kind", [
  "insurance_policy",
  "maintenance_agreement",
]);

export const fleetAgreements = pgTable("fleet_agreements", {
  id: uuid("id").primaryKey(),
  orgId: uuid("org_id").notNull().references(() => organizations.id),
  kind: fleetAgreementKindEnum("kind").notNull(),
  responsibleMemberId: uuid("responsible_member_id").references(() => organizationMembers.id, { onDelete: "set null" }),
  archivedAt: timestamp("archived_at", { withTimezone: true }),
  createdAt: timestamp("created_at", { withTimezone: true }).notNull().defaultNow(),
}, (table) => [
  index("fleet_agreements_org_idx").on(table.orgId),
]);

export const fleetAgreementTerms = pgTable("fleet_agreement_terms", {
  id: uuid("id").primaryKey(),
  agreementId: uuid("agreement_id").notNull().references(() => fleetAgreements.id),
  termNumber: integer("term_number").notNull(),
  provider: text("provider").notNull(),
  startsOn: date("starts_on").notNull(),
  endsOn: date("ends_on").notNull(),
  reminderLeadDays: integer("reminder_lead_days").notNull(),
  documentId: uuid("document_id").references(() => documents.id, { onDelete: "set null" }),
}, (table) => [
  unique("fleet_agreement_term_number_unique").on(table.agreementId, table.termNumber),
  check("fleet_agreement_term_number_positive", sql`${table.termNumber} > 0`),
  check("fleet_agreement_term_dates", sql`${table.endsOn} >= ${table.startsOn}`),
  check("fleet_agreement_term_lead_positive", sql`${table.reminderLeadDays} > 0`),
]);

export const fleetAgreementNotices = pgTable("fleet_agreement_notices", {
  termId: uuid("term_id").notNull().references(() => fleetAgreementTerms.id),
  endsOn: date("ends_on").notNull(),
  attemptedAt: timestamp("attempted_at", { withTimezone: true }).notNull(),
  sentAt: timestamp("sent_at", { withTimezone: true }),
}, (table) => [
  primaryKey({ name: "fleet_agreement_notices_pk", columns: [table.termId, table.endsOn] }),
]);

export const fleetAgreementTermVehicles = pgTable("fleet_agreement_term_vehicles", {
  termId: uuid("term_id").notNull().references(() => fleetAgreementTerms.id),
  vehicleId: uuid("vehicle_id").notNull().references(() => vehicles.id),
}, (table) => [
  primaryKey({ name: "fleet_agreement_term_vehicles_pk", columns: [table.termId, table.vehicleId] }),
]);

export const driverAssignments = pgTable("driver_assignments", {
  id: uuid("id").primaryKey(),
  orgId: uuid("org_id").notNull().references(() => organizations.id, { onDelete: "cascade" }),
  vehicleId: uuid("vehicle_id").notNull().references(() => vehicles.id),
  driverId: uuid("driver_id").notNull().references(() => users.id),
  assignedBy: uuid("assigned_by").notNull().references(() => users.id),
  assignedAt: timestamp("assigned_at", { withTimezone: true }).notNull().defaultNow(),
  unassignedAt: timestamp("unassigned_at", { withTimezone: true }),
  status: assignmentStatusEnum("status").notNull().default("active"),
}, (table) => ({
  orgIndex: index("driver_assignments_org_idx").on(table.orgId),
  activePairUnique: uniqueIndex("driver_assignments_active_pair_unique")
    .on(table.orgId, table.driverId, table.vehicleId)
    .where(sql`${table.status} = 'active'`),
}));

export const workOrders = pgTable("work_orders", {
  eventAt: timestamp("event_at", { withTimezone: true }),
  severity: workOrderUrgencyEnum("severity"),
  ownershipPeriodId: uuid("ownership_period_id").references(() => vehicleOwnershipPeriods.id),
  currency: text("currency").notNull().default("MMK"),
  id: uuid("id").primaryKey(),
  orgId: uuid("org_id").notNull().references(() => organizations.id, { onDelete: "cascade" }),
  vehicleId: uuid("vehicle_id").notNull().references(() => vehicles.id),
  reportedBy: uuid("reported_by").notNull().references(() => users.id),
  reportedAt: timestamp("reported_at", { withTimezone: true }).notNull().defaultNow(),
  odometerKm: integer("odometer_km").notNull(),
  issueType: workOrderIssueTypeEnum("issue_type").notNull(),
  description: text("description").notNull(),
  urgency: workOrderUrgencyEnum("urgency").notNull(),
  photos: jsonb("photos").notNull().default(sql`'[]'::jsonb`),
  status: workOrderStatusEnum("status").notNull().default("reported"),
  planItemId: uuid("plan_item_id").references(() => planItems.id, { onDelete: "set null" }),
  assignedTo: uuid("assigned_to").references(() => users.id),
  resolvedBy: uuid("resolved_by").references(() => users.id),
  resolvedAt: timestamp("resolved_at", { withTimezone: true }),
  resolutionNotes: text("resolution_notes"),
  completionCost: numeric("completion_cost", { precision: 12, scale: 2 }),
  completedServiceRecordId: uuid("completed_service_record_id").references(() => serviceRecords.id, { onDelete: "set null" }),
  cancellationReason: text("cancellation_reason"),
  cancelledBy: uuid("cancelled_by").references(() => users.id),
  cancelledAt: timestamp("cancelled_at", { withTimezone: true }),
  createdAt: timestamp("created_at", { withTimezone: true }).notNull().defaultNow(),
  updatedAt: timestamp("updated_at", { withTimezone: true }).notNull().defaultNow(),
}, (table) => ({
  incidentLinkScope: uniqueIndex("work_orders_incident_link_scope").on(table.orgId, table.vehicleId, table.id),
  orgIndex: index("work_orders_org_idx").on(table.orgId),
  vehicleIndex: index("work_orders_vehicle_idx").on(table.vehicleId),
  planItemIndex: index("work_orders_plan_item_idx").on(table.planItemId),
  completedServiceUnique: uniqueIndex("work_orders_completed_service_unique").on(table.completedServiceRecordId),
}));

export const fleetIncidentCategory = pgEnum("fleet_incident_category", ["accident", "breakdown", "damage", "other"]);

export const fleetIncidents = pgTable("fleet_incidents", {
  ownershipPeriodId: uuid("ownership_period_id").references(() => vehicleOwnershipPeriods.id),
  id: uuid("id").primaryKey(),
  orgId: uuid("org_id").notNull().references(() => organizations.id),
  vehicleId: uuid("vehicle_id").notNull().references(() => vehicles.id),
  submissionFingerprint: text("submission_fingerprint"),
  severity: workOrderUrgencyEnum("severity").notNull().default("medium"),
  originalReport: jsonb("original_report").$type<{
    category: string; description: string; severity: string; eventAt: string; driverAtEventId: string | null;
  }>(),
  reportedBy: uuid("reported_by").notNull().references(() => users.id),
  driverAtEventId: uuid("driver_at_event_id").references(() => users.id),
  eventAt: timestamp("event_at", { withTimezone: true }).notNull().defaultNow(),
  category: fleetIncidentCategory("category").notNull(),
  description: text("description").notNull(),
  closedBy: uuid("closed_by").references(() => users.id),
  closedAt: timestamp("closed_at", { withTimezone: true }),
  reviewNote: text("review_note"),
  createdAt: timestamp("created_at", { withTimezone: true }).notNull().defaultNow(),
  updatedAt: timestamp("updated_at", { withTimezone: true }).notNull().defaultNow(),
}, table => [
  index("fleet_incidents_org_event_idx").on(table.orgId, table.eventAt.desc(), table.id),
  index("fleet_incidents_ownership_period_idx").on(table.ownershipPeriodId, table.vehicleId),
  uniqueIndex("fleet_incidents_link_scope").on(table.orgId, table.vehicleId, table.id),
  check("fleet_incidents_description_check", sql`length(btrim(${table.description})) > 0`),
  check("fleet_incidents_closure", sql`
    (${table.closedAt} IS NULL AND ${table.closedBy} IS NULL AND ${table.reviewNote} IS NULL)
    OR (${table.closedAt} IS NOT NULL AND ${table.closedBy} IS NOT NULL)
  `),
]);

export const fleetIssueSubmissions = pgTable("fleet_issue_submissions", {
  id: uuid("id").primaryKey(),
  fingerprint: text("fingerprint").notNull(),
  incidentId: uuid("incident_id").unique().references(() => fleetIncidents.id, { onDelete: "cascade" }),
  workOrderId: uuid("work_order_id").unique().references(() => workOrders.id, { onDelete: "cascade" }),
}, table => [
  check("fleet_issue_destination", sql`
    (${table.incidentId} IS NOT NULL AND ${table.incidentId} = ${table.id})
    OR (${table.incidentId} IS NULL AND ${table.workOrderId} IS NOT NULL AND ${table.workOrderId} = ${table.id})
  `),
]);

export const fleetIncidentPhotos = pgTable("fleet_incident_photos", {
  incidentId: uuid("incident_id").notNull().references(() => fleetIncidents.id),
  mediaId: uuid("media_id").notNull().references(() => mediaObjects.id),
}, table => [
  primaryKey({ name: "fleet_incident_photos_pk", columns: [table.incidentId, table.mediaId] }),
  unique("fleet_incident_photos_media_unique").on(table.mediaId),
]);

export const fleetIncidentWorkOrders = pgTable("fleet_incident_work_orders", {
  incidentId: uuid("incident_id").notNull(),
  workOrderId: uuid("work_order_id").notNull(),
  orgId: uuid("org_id").notNull(),
  vehicleId: uuid("vehicle_id").notNull(),
}, table => [
  primaryKey({ name: "fleet_incident_work_orders_pk", columns: [table.incidentId, table.workOrderId] }),
  foreignKey({
    name: "fleet_incident_work_orders_incident_fk",
    columns: [table.orgId, table.vehicleId, table.incidentId],
    foreignColumns: [fleetIncidents.orgId, fleetIncidents.vehicleId, fleetIncidents.id],
  }),
  foreignKey({
    name: "fleet_incident_work_orders_work_order_fk",
    columns: [table.orgId, table.vehicleId, table.workOrderId],
    foreignColumns: [workOrders.orgId, workOrders.vehicleId, workOrders.id],
  }),
  index("fleet_incident_work_orders_repair_idx").on(table.workOrderId),
]);

export const mobileReleases = pgTable("mobile_releases", {
  platform: text("platform", { enum: ["android", "ios"] }).primaryKey(),
  version: text("version").notNull(),
  buildNumber: integer("build_number").notNull(),
  appStoreUrl: text("app_store_url"),
}, (table) => [
  check("mobile_release_store", sql`${table.platform} = 'ios' OR ${table.appStoreUrl} IS NULL`),
  check("mobile_release_platform", sql`${table.platform} IN ('android', 'ios')`),
  check("mobile_release_version", sql`${table.version} ~ '^[0-9]{1,9}[.][0-9]{1,9}[.][0-9]{1,9}$'`),
  check("mobile_release_build", sql`${table.buildNumber} > 0`),
]);

export const maintenanceCatalog = pgTable("maintenance_catalog", {
  id: uuid("id").primaryKey(),
  catalogKey: text("catalog_key").notNull().unique(),
  name: text("name").notNull(),
  intervalDays: integer("interval_days"),
  intervalDistance: numeric("interval_distance", { precision: 12, scale: 1 }),
  fuelTypes: text("fuel_types").array().notNull(),
  vehicleClass: text("vehicle_class").notNull().default("car"),
  lifecycleTemplate: text("lifecycle_template"),
  orgId: uuid("org_id").references(() => organizations.id, { onDelete: "cascade" }),
  sortOrder: integer("sort_order").notNull().default(0),
  enabled: boolean("enabled").notNull().default(true),
  createdAt: timestamp("created_at", { withTimezone: true }).notNull().defaultNow(),
  updatedAt: timestamp("updated_at", { withTimezone: true }).notNull().defaultNow(),
});

export const warrantyTemplates = pgTable("warranty_templates", {
  id: uuid("id").primaryKey(),
  orgId: uuid("org_id").notNull().references(() => organizations.id, { onDelete: "cascade" }),
  name: text("name").notNull(),
  durationYears: integer("duration_years").notNull(),
  mileageLimitKm: integer("mileage_limit_km").notNull(),
  coverageCategories: jsonb("coverage_categories").notNull().default(sql`'[]'::jsonb`),
  exclusions: text("exclusions"),
  createdAt: timestamp("created_at", { withTimezone: true }).notNull().defaultNow(),
  updatedAt: timestamp("updated_at", { withTimezone: true }).notNull().defaultNow(),
});

export const warrantyTemplateWorkshops = pgTable("warranty_template_workshops", {
  id: uuid("id").primaryKey(),
  templateId: uuid("template_id").notNull().references(() => warrantyTemplates.id, { onDelete: "cascade" }),
  partnerId: uuid("partner_id").notNull().references(() => partners.id),
}, (table) => ({
  uniqueTemplatePartner: unique().on(table.templateId, table.partnerId),
}));

export const vehicleWarranties = pgTable("vehicle_warranties", {
  id: uuid("id").primaryKey(),
  vehicleId: uuid("vehicle_id").notNull().unique().references(() => vehicles.id),
  templateId: uuid("template_id").notNull().references(() => warrantyTemplates.id),
  saleDate: date("sale_date").notNull(),
  saleMileageKm: integer("sale_mileage_km").notNull(),
  warrantyEndDate: date("warranty_end_date").notNull(),
  warrantyEndMileage: integer("warranty_end_mileage").notNull(),
  status: warrantyStatusEnum("status").notNull().default("active"),
  termsSnapshot: jsonb("terms_snapshot").notNull().default(sql`'{}'::jsonb`),
  createdAt: timestamp("created_at", { withTimezone: true }).notNull().defaultNow(),
});

export const transferredVehicles = pgTable("transferred_vehicles", {
  serviceSnapshot: jsonb("service_snapshot").$type<Array<{ id: string; serviced_on: string | null; odometer: number; total_cost: number; currency: string; workshop_name: string | null; notes: string | null }>>().notNull().default(sql`'[]'::jsonb`),
  vehicleSnapshot: jsonb("vehicle_snapshot").$type<Record<string, unknown>>(),
  id: uuid("id").primaryKey(),
  vehicleId: uuid("vehicle_id").notNull().references(() => vehicles.id),
  orgId: uuid("org_id").notNull().references(() => organizations.id),
  buyerUserId: uuid("buyer_user_id").notNull().references(() => users.id),
  transferredBy: uuid("transferred_by").notNull().references(() => users.id),
  transferredAt: timestamp("transferred_at", { withTimezone: true }).notNull().defaultNow(),
  warrantyInstanceId: uuid("warranty_instance_id").references(() => vehicleWarranties.id),
  handoverId: uuid("handover_id").references(() => vehicleHandovers.id),
  status: text("status").notNull().default("active"),
  revertedAt: timestamp("reverted_at", { withTimezone: true }),
  revertedBy: uuid("reverted_by").references(() => users.id),
  revertReason: text("revert_reason"),
}, (table) => ({
  orgIndex: index("transferred_vehicles_org_idx").on(table.orgId),
}));

export const vehicleHandovers = pgTable("vehicle_handovers", {
  id: uuid("id").primaryKey(),
  orgId: uuid("org_id").notNull().references(() => organizations.id, { onDelete: "cascade" }),
  vehicleId: uuid("vehicle_id").notNull().references(() => vehicles.id),
  buyerUserId: uuid("buyer_user_id").notNull().references(() => users.id),
  createdBy: uuid("created_by").notNull().references(() => users.id),
  completedBy: uuid("completed_by").references(() => users.id),
  cancelledBy: uuid("cancelled_by").references(() => users.id),
  status: text("status").notNull().default("draft"),
  revision: integer("revision").notNull().default(1),
  reviewedRevision: integer("reviewed_revision"),
  reviewedBy: uuid("reviewed_by").references(() => users.id),
  reviewedAt: timestamp("reviewed_at", { withTimezone: true }),
  saleDate: date("sale_date"),
  currentMileageKm: integer("current_mileage_km"),
  planSnapshot: jsonb("plan_snapshot").notNull().default(sql`'[]'::jsonb`),
  warrantyChoice: text("warranty_choice").notNull().default("undecided"),
  warrantyTemplateId: uuid("warranty_template_id").references(() => warrantyTemplates.id),
  warrantySnapshot: jsonb("warranty_snapshot"),
  vehicleSnapshot: jsonb("vehicle_snapshot"),
  priorWarrantySnapshot: jsonb("prior_warranty_snapshot"),
  resultSnapshot: jsonb("result_snapshot"),
  cancellationReason: text("cancellation_reason"),
  completedAt: timestamp("completed_at", { withTimezone: true }),
  cancelledAt: timestamp("cancelled_at", { withTimezone: true }),
  createdAt: timestamp("created_at", { withTimezone: true }).notNull().defaultNow(),
  updatedAt: timestamp("updated_at", { withTimezone: true }).notNull().defaultNow(),
});

export const vehicleHandoverEvents = pgTable("vehicle_handover_events", {
  id: uuid("id").primaryKey(),
  handoverId: uuid("handover_id").notNull().references(() => vehicleHandovers.id, { onDelete: "cascade" }),
  buyerUserId: uuid("buyer_user_id").notNull().references(() => users.id),
  eventType: text("event_type").notNull(),
  entityId: uuid("entity_id"),
  status: text("status").notNull().default("queued"),
  attempts: integer("attempts").notNull().default(0),
  lastError: text("last_error"),
  createdAt: timestamp("created_at", { withTimezone: true }).notNull().defaultNow(),
  deliveredAt: timestamp("delivered_at", { withTimezone: true }),
});

export const inspectionTemplates = pgTable("inspection_templates", {
  archived: boolean("archived").notNull().default(false),
  id: uuid("id").primaryKey(),
  orgId: uuid("org_id").notNull().references(() => organizations.id, { onDelete: "cascade" }),
  name: text("name").notNull(),
  items: jsonb("items").$type<Array<{ item_name: string; required: boolean }>>().notNull().default(sql`'[]'::jsonb`),
  createdAt: timestamp("created_at", { withTimezone: true }).notNull().defaultNow(),
  updatedAt: timestamp("updated_at", { withTimezone: true }).notNull().defaultNow(),
});

export const inspections = pgTable("inspections", {
  checklist: jsonb("checklist").$type<{ name: string; items: Array<{ item_name: string; required: boolean }> }>(),
  ownershipPeriodId: uuid("ownership_period_id").references(() => vehicleOwnershipPeriods.id),
  id: uuid("id").primaryKey(),
  orgId: uuid("org_id").notNull().references(() => organizations.id, { onDelete: "cascade" }),
  vehicleId: uuid("vehicle_id").notNull().references(() => vehicles.id),
  driverId: uuid("driver_id").notNull().references(() => users.id),
  templateId: uuid("template_id").notNull().references(() => inspectionTemplates.id),
  inspectionType: inspectionTypeEnum("inspection_type").notNull(),
  startedAt: timestamp("started_at", { withTimezone: true }).notNull().defaultNow(),
  completedAt: timestamp("completed_at", { withTimezone: true }),
  status: inspectionStatusEnum("status").notNull().default("in_progress"),
  items: jsonb("items").notNull().default(sql`'[]'::jsonb`),
  notes: text("notes"),
  createdAt: timestamp("created_at", { withTimezone: true }).notNull().defaultNow(),
}, (table) => ({
  orgIndex: index("inspections_org_idx").on(table.orgId),
  vehicleIndex: index("inspections_vehicle_idx").on(table.vehicleId),
}));

export const vehicleImportJobs = pgTable("vehicle_import_jobs", {
  id: uuid("id").primaryKey(),
  orgId: uuid("org_id").notNull().references(() => organizations.id, { onDelete: "cascade" }),
  createdBy: uuid("created_by").notNull().references(() => users.id),
  fileName: text("file_name").notNull(),
  totalRows: integer("total_rows").notNull(),
  status: vehicleImportStatusEnum("status").notNull().default("processing"),
  results: jsonb("results").notNull().default(sql`'[]'::jsonb`),
  createdAt: timestamp("created_at", { withTimezone: true }).notNull().defaultNow(),
  completedAt: timestamp("completed_at", { withTimezone: true }),
}, (table) => ({
  orgIndex: index("vehicle_import_jobs_org_idx").on(table.orgId),
}));

export const organizationWorkshops = pgTable("organization_workshops", {
  id: uuid("id").primaryKey(),
  orgId: uuid("org_id").notNull().references(() => organizations.id, { onDelete: "cascade" }),
  partnerId: uuid("partner_id").notNull().references(() => partners.id, { onDelete: "cascade" }),
  addedBy: uuid("added_by").notNull().references(() => users.id),
  addedAt: timestamp("added_at", { withTimezone: true }).notNull().defaultNow(),
}, (table) => ({
  uniqueOrganizationPartner: unique().on(table.orgId, table.partnerId),
  orgIndex: index("organization_workshops_org_idx").on(table.orgId),
}));

export const workshopMembers = pgTable("workshop_members", {
  id: uuid("id").primaryKey(),
  partnerId: uuid("partner_id").notNull().references(() => partners.id, { onDelete: "cascade" }),
  userId: uuid("user_id").notNull().unique().references(() => users.id, { onDelete: "cascade" }),
  invitedBy: uuid("invited_by").references(() => users.id),
  joinedAt: timestamp("joined_at", { withTimezone: true }).notNull().defaultNow(),
}, (table) => ({
  uniquePartnerMember: unique().on(table.partnerId, table.userId),
  partnerIndex: index("workshop_members_partner_idx").on(table.partnerId),
}));

export const authChallenges = pgTable("auth_challenges", {
  id: uuid("id").primaryKey(), userId: uuid("user_id").references(() => users.id),
  email: text("email").notNull(), purpose: text("purpose").notNull(), digest: text("digest").notNull(),
  attempts: integer("attempts").notNull().default(0), expiresAt: timestamp("expires_at", { withTimezone: true }).notNull(),
  consumedAt: timestamp("consumed_at", { withTimezone: true }), createdAt: timestamp("created_at", { withTimezone: true }).notNull().defaultNow(),
});
export const authLimits = pgTable("auth_limits", {
  key: text("key").primaryKey(), count: integer("count").notNull().default(0), expiresAt: timestamp("expires_at", { withTimezone: true }).notNull(),
}, (table) => [index("auth_limits_expires_at_idx").on(table.expiresAt)]);
export const authIdentities = pgTable("auth_identities", {
  appleCredential: text("apple_credential"),
  id: uuid("id").primaryKey(), userId: uuid("user_id").notNull().references(() => users.id),
  provider: text("provider").notNull(), subject: text("subject").notNull(), createdAt: timestamp("created_at", { withTimezone: true }).notNull().defaultNow(),
}, (t) => [unique().on(t.provider, t.subject)]);
export const authFlows = pgTable("auth_flows", {
  appleCredential: text("apple_credential"),
  id: uuid("id").primaryKey(), provider: text("provider").notNull(), secretHash: text("secret_hash").notNull(),
  state: text("state").notNull().unique(), nonce: text("nonce").notNull(), verifier: text("verifier").notNull(),
  claims: jsonb("claims").$type<{ subject: string; email?: string; verified: boolean; error?: string }>(),
  claimedAt: timestamp("claimed_at", { withTimezone: true }), consumedAt: timestamp("consumed_at", { withTimezone: true }),
  expiresAt: timestamp("expires_at", { withTimezone: true }).notNull(),
});

// Organization transport state; isolated from Personal user change feeds.
export const organizationChanges = pgTable("organization_changes", {
  seq: bigserial("seq", { mode: "number" }).primaryKey(),
  orgId: uuid("org_id").notNull().references(() => organizations.id),
  vehicleId: uuid("vehicle_id").notNull(),
  entityType: text("entity_type").notNull(),
  entityId: uuid("entity_id").notNull(),
  op: text("op").notNull(),
});

export const organizationOperations = pgTable("organization_operations", {
  id: uuid("id").primaryKey(),
  orgId: uuid("org_id").notNull().references(() => organizations.id),
  userId: uuid("user_id").notNull().references(() => users.id),
  fingerprint: text("fingerprint").notNull(),
  statusCode: integer("status_code"),
  result: jsonb("result"),
});

export const organizationReviews = pgTable("organization_reviews", {
  id: uuid("id").primaryKey(),
  orgId: uuid("org_id").notNull().references(() => organizations.id),
  userId: uuid("user_id").notNull().references(() => users.id),
  vehicleId: uuid("vehicle_id").notNull(),
  operation: jsonb("operation").notNull(),
  reason: text("reason").notNull(),
  status: text("status").notNull().default("pending"),
  reviewedBy: uuid("reviewed_by").references(() => users.id),
  reviewerNote: text("reviewer_note"),
  createdAt: timestamp("created_at", { withTimezone: true }).notNull().defaultNow(),
});

// Gift grants overlay the admin-assigned users.plan; expiry never mutates it.
export const promotions = pgTable("promotions", {
  id: uuid("id").primaryKey(),
  name: text("name").notNull(),
  kind: text("kind").notNull(),
  plan: planEnum("plan").notNull(),
  durationDays: integer("duration_days").notNull(),
  redeemBy: timestamp("redeem_by", { withTimezone: true }).notNull(),
  capacity: integer("capacity").notNull(),
  enabled: boolean("enabled").notNull().default(true),
  createdBy: uuid("created_by").notNull().references(() => users.id),
  createdAt: timestamp("created_at", { withTimezone: true }).notNull().defaultNow(),
});
export const promotionCodes = pgTable("promotion_codes", {
  id: uuid("id").primaryKey(),
  promotionId: uuid("promotion_id").notNull().references(() => promotions.id),
  codeHash: text("code_hash").notNull().unique(),
});
export const giftGrants = pgTable("gift_grants", {
  id: uuid("id").primaryKey(),
  userId: uuid("user_id").notNull().references(() => users.id),
  promotionId: uuid("promotion_id").notNull().references(() => promotions.id),
  codeId: uuid("code_id").notNull().references(() => promotionCodes.id),
  requestId: uuid("request_id").notNull(),
  singleUseCodeId: uuid("single_use_code_id").unique().references(() => promotionCodes.id),
  plan: planEnum("plan").notNull(),
  startsAt: timestamp("starts_at", { withTimezone: true }).notNull(),
  endsAt: timestamp("ends_at", { withTimezone: true }).notNull(),
}, (t) => ({
  promotionAccount: unique().on(t.userId, t.promotionId),
  requestAccount: unique().on(t.userId, t.requestId),
  userExpiry: index("gift_grants_user_expiry_idx").on(t.userId, t.endsAt),
  codeIndex: index("gift_grants_code_idx").on(t.codeId),
}));

// Play owns lifecycle; never overwrite the independent admin plan.
export const playSubscriptions = pgTable("play_subscriptions", {
  purchaseToken: text("purchase_token").primaryKey(),
  userId: uuid("user_id").notNull().references(() => users.id),
  productId: text("product_id").notNull(),
  basePlanId: text("base_plan_id").notNull(),
  plan: planEnum("plan").notNull(),
  state: text("state").notNull(),
  expiresAt: timestamp("expires_at", { withTimezone: true }).notNull(),
  autoRenewing: boolean("auto_renewing").notNull().default(false),
  acknowledged: boolean("acknowledged").notNull().default(false),
  updatedAt: timestamp("updated_at", { withTimezone: true }).notNull().defaultNow(),
}, t => ({ userIndex: index("play_subscriptions_user_idx").on(t.userId) }));

export const appleSubscriptions = pgTable("apple_subscriptions", {
  environment: text("environment", { enum: ["Production", "Sandbox"] }).notNull(),
  originalTransactionId: text("original_transaction_id").notNull(),
  userId: uuid("user_id").notNull().references(() => users.id),
  productId: text("product_id").notNull(),
  plan: planEnum("plan").notNull(),
  state: text("state").notNull(),
  expiresAt: timestamp("expires_at", { withTimezone: true }).notNull(),
  autoRenewing: boolean("auto_renewing").notNull().default(false),
  updatedAt: timestamp("updated_at", { withTimezone: true }).notNull().defaultNow(),
}, t => [primaryKey({ columns: [t.environment, t.originalTransactionId] }), index("apple_subscriptions_user_idx").on(t.userId)]);

export const subscriptionTerms = pgTable("subscription_terms", {
  id: uuid("id").primaryKey(), userId: uuid("user_id").references(() => users.id),
  organizationId: uuid("organization_id").references(() => organizations.id),
  plan: planEnum("plan").notNull(), source: text("source").notNull(),
  startsAt: timestamp("starts_at", { withTimezone: true }).notNull(),
  endsAt: timestamp("ends_at", { withTimezone: true }).notNull(),
  revokedAt: timestamp("revoked_at", { withTimezone: true }),
  payment: jsonb("payment").$type<Record<string, unknown>>(), reason: text("reason"),
  createdBy: uuid("created_by").notNull().references(() => users.id),
  requestFingerprint: text("request_fingerprint"),
  requestId: uuid("request_id").notNull().unique(), version: integer("version").notNull().default(1),
  createdAt: timestamp("created_at", { withTimezone: true }).notNull().defaultNow(),
});
export const subscriptionNotices = pgTable("subscription_notices", {
  id: text("id").primaryKey(), termId: uuid("term_id").notNull().references(() => subscriptionTerms.id),
  milestone: text("milestone").notNull(), sentAt: timestamp("sent_at", { withTimezone: true }),
  createdAt: timestamp("created_at", { withTimezone: true }).notNull().defaultNow(),
});

export const erpConnections = pgTable("erp_connections", {
  id: uuid("id").primaryKey(),
  orgId: uuid("org_id").notNull().references(() => organizations.id, { onDelete: "cascade" }),
  name: text("name").notNull(),
  createdAt: timestamp("created_at", { withTimezone: true }).notNull().defaultNow(),
  revokedAt: timestamp("revoked_at", { withTimezone: true }),
}, table => [index("erp_connections_org").on(table.orgId)]);

export const erpKeys = pgTable("erp_keys", {
  id: uuid("id").primaryKey(),
  connectionId: uuid("connection_id").notNull().references(() => erpConnections.id, { onDelete: "cascade" }),
  verifier: text("verifier").notNull(),
  createdAt: timestamp("created_at", { withTimezone: true }).notNull().defaultNow(),
  expiresAt: timestamp("expires_at", { withTimezone: true }).notNull(),
  lastUsedAt: timestamp("last_used_at", { withTimezone: true }),
  revokedAt: timestamp("revoked_at", { withTimezone: true }),
}, table => [index("erp_keys_connection").on(table.connectionId)]);

export const erpExpenseHeads = pgTable("erp_expense_heads", {
  orgId: uuid("org_id").primaryKey().references(() => organizations.id, { onDelete: "cascade" }),
  position: bigint("position", { mode: "bigint" }).notNull(),
});

export const erpExpenseVersions = pgTable("erp_expense_versions", {
  orgId: uuid("org_id").notNull().references(() => organizations.id, { onDelete: "cascade" }),
  expenseId: uuid("expense_id").notNull(),
  position: bigint("position", { mode: "bigint" }).notNull(),
  expense: jsonb("expense"),
}, table => [
  primaryKey({ columns: [table.orgId, table.expenseId, table.position] }),
  uniqueIndex("erp_expense_change_position").on(table.orgId, table.position).where(sql`position > 0`),
]);

export const accountDeletionCleanup = pgTable("account_deletion_cleanup", {
  id: uuid("id").primaryKey().defaultRandom(),
  kind: text("kind", { enum: ["media", "apple"] }).notNull(),
  payload: text("payload").notNull(),
  nextAttemptAt: timestamp("next_attempt_at", { withTimezone: true }).notNull().defaultNow(),
});
