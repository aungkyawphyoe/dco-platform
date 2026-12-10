import { readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));

function readSql(filename: string): string {
  return readFileSync(join(here, `../../drizzle/${filename}`), "utf8");
}

export function initSql(): string {
  return readSql("0000_init.sql");
}

export function maintenanceCatalogSql(): string {
  return readSql("0001_maintenance_catalog.sql");
}

export function maintenanceCatalogKmSql(): string {
  return readSql("0002_maintenance_catalog_km.sql");
}

export function fleetFoundationSql(): string {
  return readSql("0003_fleet_foundation.sql");
}

export function fuelLogOdometerSql(): string {
  return readSql("0004_fuel_log_odometer.sql");
}

export function documentExpiresOnSql(): string {
  return readSql("0005_document_expires_on.sql");
}

export function familyVehicleGrantsSql(): string {
  return readSql("0006_family_vehicle_grants.sql");
}

export function usersUsernameSql(): string {
  return readSql("0007_users_username.sql");
}

export function vehicleSharingSql(): string {
  return readSql("0008_vehicle_sharing.sql");
}

export function auditTrailSql(): string {
  return readSql("0009_audit_trail.sql");
}

export function documentCreatedBySql(): string {
  return readSql("0010_document_created_by.sql");
}

export function planTiersSql(): string {
  return readSql("0011_plan_tiers.sql");
}

export function authOnboardingSql(): string {
  return readSql("0012_auth_onboarding.sql");
}

export function maintenanceCatalogFleetSql(): string {
  return readSql("0013_maintenance_catalog_fleet.sql");
}

export function driverSurfaceRealignmentSql(): string {
  return readSql("0014_driver_surface_realignment.sql");
}

export async function applyInitSql(exec: (sql: string) => Promise<unknown>): Promise<void> {
  await exec(initSql());
  await exec(maintenanceCatalogSql());
  await exec(maintenanceCatalogKmSql());
  await exec(fleetFoundationSql());
  await exec(fuelLogOdometerSql());
  await exec(documentExpiresOnSql());
  await exec(familyVehicleGrantsSql());
  await exec(usersUsernameSql());
  await exec(vehicleSharingSql());
  await exec(auditTrailSql());
  await exec(documentCreatedBySql());
  await exec(planTiersSql());
  await exec(authOnboardingSql());
  await exec(maintenanceCatalogFleetSql());
  await exec(driverSurfaceRealignmentSql());
  await exec(readSql("0015_driver_shared_assignments.sql"));
  await exec(readSql("0016_record_revisions.sql"));
  await exec(readSql("0017_organization_sync.sql"));
  await exec(readSql("0018_derived_expenses.sql"));
  await exec(readSql("0019_plan_schedule_baselines.sql"));
  await exec(readSql("0020_organization_accounting.sql"));
  await exec(readSql("0021_maintenance_template_class.sql"));
  await exec(readSql("0022_fleet_analytics.sql"));
  await exec(readSql("0023_document_storage.sql"));
  await exec(readSql("0024_document_links.sql"));
  await exec(readSql("0025_license_optional_expiry.sql"));
  await exec(readSql("0026_promotions.sql"));
  await exec(readSql("0027_google_play.sql"));
  await exec(readSql("0028_rate_limit_cleanup.sql"));
  await exec(readSql("0029_security_boundaries.sql"));
  await exec(readSql("0030_subscription_management.sql"));
  await exec(readSql("0024_reminder_emails.sql"));
  await exec(readSql("0031_operational_currency.sql"));
  await exec(readSql("0032_currency_enforcement.sql"));
  await exec(readSql("0033_test_account_billing_cleanup.sql"));
  await exec(readSql("0034_flexible_currency.sql"));
  await exec(readSql("0035_retire_license_images.sql"));
  await exec(readSql("0036_names_only_maintenance_catalog.sql"));
  await exec(readSql("0037_reminder_rules.sql"));
  await exec(readSql("0038_analytics_service_items.sql"));
  await exec(readSql("0039_service_job_title.sql"));
  await exec(readSql("0040_vehicle_ownership_periods.sql"));
  await exec(readSql("0041_showroom_handover.sql"));
  await exec(readSql("0042_handover_correction.sql"));
  await exec(readSql("0043_legacy_ownership_reconciliation.sql"));
  await exec(readSql("0044_fuel_catalog_battery.sql"));
  await exec(readSql("0045_battery_level_before.sql"));
  await exec(readSql("0046_fleet_agreements.sql"));
  await exec(readSql("0047_fleet_agreement_notices.sql"));
  await exec(readSql("0048_expense_export_deletions.sql"));
  await exec(readSql("0049_fleet_incidents.sql"));
  await exec(readSql("0050_analytics_ownership.sql"));
  await exec(readSql("0051_fleet_incident_submissions.sql"));
  await exec(readSql("0052_fleet_vehicle_history.sql"));
  await exec(readSql("0053_trip_log.sql"));
  await exec(readSql("0054_trip_execution.sql"));
  await exec(readSql("0055_trip_details.sql"));
  await exec(readSql("0056_erp_expenses.sql"));
  await exec(readSql("0057_plan_item_delete_index.sql"));
  await exec(readSql("0058_odometer_readings.sql"));
  await exec(readSql("0059_apple_store.sql"));
  await exec(readSql("0060_account_deletion.sql"));
}
