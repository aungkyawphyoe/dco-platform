import { sql } from "drizzle-orm";
import { completeHandover, grantTestFleet } from "./helpers.js";
import { describe, expect, it } from "vitest";
import { createTestApp, testEnv, uuid } from "./helpers.js";

async function signup(app: { inject: Function }, label: string) {
  const email = `${label}-${uuid()}@test.local`;
  const response = await app.inject({
    method: "POST",
    url: "/v1/auth/signup",
    payload: { email, password: "password1", display_name: label },
  }) as { statusCode: number; json: () => { access_token: string; user: { id: string; plan: string } } };
  expect(response.statusCode).toBe(201);
  return { email, id: response.json().user.id, token: response.json().access_token };
}

async function adminToken(app: { inject: Function }) {
  const response = await app.inject({
    method: "POST",
    url: "/v1/auth/login",
    payload: { email: testEnv.BOOTSTRAP_ADMIN_EMAIL, password: testEnv.BOOTSTRAP_ADMIN_PASSWORD },
  }) as { statusCode: number; json: () => { access_token: string } };
  expect(response.statusCode).toBe(200);
  return response.json().access_token;
}

const auth = (token: string) => ({ authorization: `Bearer ${token}` });

describe("Vehicle sharing entitlement", () => {
  it("shares within plan limits, exposes entitlements, and revokes excess shares on downgrade", async () => {
    const { app } = await createTestApp();
    const platformAdmin = await adminToken(app);
    const owner = await signup(app, "share-owner");
    const member = await signup(app, "share-member");
    const second = await signup(app, "share-second");

    const vehicleId = uuid();
    const vehicle = await app.inject({
      method: "POST",
      url: "/v1/vehicles",
      headers: auth(owner.token),
      payload: {
        id: vehicleId, name: "Shared Car", make: "Toyota", model: "Corolla", year: 2021,
        license_plate: `SHR${vehicleId.slice(0, 4)}`, vin: vehicleId.replaceAll("-", "").slice(0, 17),
        fuel_type: "petrol", mileage: 12000,
      },
    });
    expect(vehicle.statusCode).toBe(201);

    // Free plan can share, but only one share per vehicle.
    const share = await app.inject({
      method: "POST",
      url: `/v1/vehicles/${vehicleId}/shares`,
      headers: auth(owner.token),
      payload: { method: "code_qr", access_level: "add_edit_own" },
    });
    expect(share.statusCode).toBe(201);
    const joined = await app.inject({
      method: "POST",
      url: "/v1/vehicles/shares/join",
      headers: auth(member.token),
      payload: { code: share.json().share_code },
    });
    expect(joined.statusCode).toBe(201);

    const deniedSecond = await app.inject({
      method: "POST",
      url: `/v1/vehicles/${vehicleId}/shares`,
      headers: auth(owner.token),
      payload: { method: "code_qr" },
    });
    expect(deniedSecond.statusCode).toBe(403);
    expect(deniedSecond.json().error.code).toBe("share_limit_reached");

    const memberVehicles = await app.inject({
      method: "GET",
      url: "/v1/vehicles/shared",
      headers: auth(member.token),
    });
    expect(memberVehicles.statusCode).toBe(200);
    expect(
      memberVehicles.json().items.some((v: { id: string }) => v.id === vehicleId),
    ).toBe(true);

    const ownerEntitlements = await app.inject({ method: "GET", url: "/v1/me/entitlements", headers: auth(owner.token) });
    expect(ownerEntitlements.statusCode).toBe(200);
    expect(ownerEntitlements.json().plan).toBe("free");
    expect(ownerEntitlements.json().features.vehicle_sharing).toBe(true);
    expect(ownerEntitlements.json().vehicle_sharing.limits.per_vehicle).toBe(1);
    expect(ownerEntitlements.json().vehicle_sharing.active_shares).toBe(1);

    const service = await app.inject({
      method: "POST",
      url: `/v1/vehicles/${vehicleId}/service-records`,
      headers: auth(member.token),
      payload: {
        id: uuid(), serviced_on: "2026-09-10", odometer: 12100, total_cost: 125,
        workshop_name: "Local Garage", items: [{ name: "Oil change", line_cost: 125 }],
      },
    });
    expect(service.statusCode).toBe(201);

    // Lite raises the per-vehicle cap so a second member can join.
    const lite = await app.inject({
      method: "PATCH",
      url: `/v1/admin/users/${owner.id}`,
      headers: auth(platformAdmin),
      payload: { plan: "lite" },
    });
    expect(lite.statusCode).toBe(200);

    const liteEntitlements = await app.inject({ method: "GET", url: "/v1/me/entitlements", headers: auth(owner.token) });
    expect(liteEntitlements.json().vehicle_sharing.limits.per_vehicle).toBe(3);

    const shareSecond = await app.inject({
      method: "POST",
      url: `/v1/vehicles/${vehicleId}/shares`,
      headers: auth(owner.token),
      payload: { method: "code_qr", access_level: "view" },
    });
    expect(shareSecond.statusCode).toBe(201);
    const joinSecond = await app.inject({
      method: "POST",
      url: "/v1/vehicles/shares/join",
      headers: auth(second.token),
      payload: { code: shareSecond.json().share_code },
    });
    expect(joinSecond.statusCode).toBe(201);

    // Downgrading back to free revokes shares beyond the free cap.
    const downgraded = await app.inject({
      method: "PATCH",
      url: `/v1/admin/users/${owner.id}`,
      headers: auth(platformAdmin),
      payload: { plan: "free" },
    });
    expect(downgraded.statusCode).toBe(200);

    const afterDowngrade = await app.inject({ method: "GET", url: "/v1/me/entitlements", headers: auth(owner.token) });
    expect(afterDowngrade.json().vehicle_sharing.limits.per_vehicle).toBe(1);
    expect(afterDowngrade.json().vehicle_sharing.active_shares).toBe(1);

    const noLongerShared = await app.inject({
      method: "GET",
      url: `/v1/vehicles/${vehicleId}/plan-items`,
      headers: auth(second.token),
    });
    expect(noLongerShared.statusCode).toBe(403);

    const stillShared = await app.inject({
      method: "GET",
      url: `/v1/vehicles/${vehicleId}/plan-items`,
      headers: auth(member.token),
    });
    expect(stillShared.statusCode).toBe(200);
    await app.close();
  });
});

describe("Enterprise Fleet access", () => {
  it("provisions and activates an org, issues Fleet audience tokens, and enforces role-scoped operations", async () => {
    const { app } = await createTestApp();
    const platformAdmin = await adminToken(app);
    const fleetOwner = await signup(app, "fleet-owner");
    const driverEmail = `driver-${uuid()}@test.local`;
    const mechanic = { email: `mechanic-${uuid()}@test.local` };

    const created = await app.inject({
      method: "POST",
      url: "/v1/admin/organizations",
      headers: auth(platformAdmin),
      payload: { name: "Northside Taxi", type: "taxi_fleet", admin_email: fleetOwner.email },
    });
    expect(created.statusCode).toBe(201);
    const org = created.json();
    expect(org.plan).toBe("enterprise");
    expect(org.status).toBe("pending");

    const blockedLogin = await app.inject({
      method: "POST",
      url: "/v1/auth/login",
      payload: { email: fleetOwner.email, password: "password1", surface: "fleet" },
    });
    expect(blockedLogin.statusCode).toBe(403);

    await grantTestFleet(app, platformAdmin, org.id);
    const activated = await app.inject({
      method: "PATCH",
      url: `/v1/admin/organizations/${org.id}/status`,
      headers: auth(platformAdmin),
      payload: { status: "active" },
    });
    expect(activated.statusCode).toBe(200);
    expect(activated.json().activated_by).toBeTruthy();

    const fleetLogin = await app.inject({
      method: "POST",
      url: "/v1/auth/login",
      payload: { email: fleetOwner.email, password: "password1", surface: "fleet" },
    });
    expect(fleetLogin.statusCode).toBe(200);
    const fleetToken = fleetLogin.json().access_token as string;
    const personalRouteDenied = await app.inject({ method: "GET", url: "/v1/vehicles", headers: auth(fleetToken) });
    expect(personalRouteDenied.statusCode).toBe(403);
    const context = await app.inject({ method: "GET", url: "/v1/organizations/me", headers: auth(fleetToken) });
    expect(context.statusCode).toBe(200);
    expect(context.json().fleet_access).toBe(true);
    const refreshed = await app.inject({ method: "POST", url: "/v1/auth/refresh", payload: { refresh_token: fleetLogin.json().refresh_token } });
    expect(refreshed.statusCode).toBe(200);
    const refreshedContext = await app.inject({ method: "GET", url: "/v1/organizations/me", headers: auth(refreshed.json().access_token) });
    expect(refreshedContext.statusCode).toBe(200);

    const addDriver = await app.inject({
      method: "POST",
      url: `/v1/organizations/${org.id}/members`,
      headers: auth(fleetToken),
      payload: { email: driverEmail, role: "org_driver", temporary_password: "TempPass123" },
    });
    expect(addDriver.statusCode).toBe(201);
    const driverId = addDriver.json().user_id as string;
    const addMechanic = await app.inject({
      method: "POST",
      url: `/v1/organizations/${org.id}/members`,
      headers: auth(fleetToken),
      payload: { email: mechanic.email, role: "org_mechanic", temporary_password: "TempPass123" },
    });
    expect(addMechanic.statusCode).toBe(201);
    const temporaryMechanic = await app.inject({ method: "POST", url: "/v1/auth/login", payload: { email: mechanic.email, password: "TempPass123" } });
    const mechanicPassword = await app.inject({ method: "POST", url: "/v1/auth/change-password", headers: auth(temporaryMechanic.json().access_token), payload: { current_password: "TempPass123", new_password: "password1" } });
    expect(mechanicPassword.statusCode).toBe(204);
    const newStaffInvite = await app.inject({
      method: "POST",
      url: `/v1/organizations/${org.id}/members`,
      headers: auth(fleetToken),
      payload: { email: `new-staff-${uuid()}@test.local`, role: "org_manager" },
    });
    expect(newStaffInvite.statusCode).toBe(201);
    expect(newStaffInvite.json().account_created).toBe(true);
    expect(typeof newStaffInvite.json().temporary_password).toBe("string");
    expect(newStaffInvite.json().account_invitation_sent).toBeUndefined();
    expect(newStaffInvite.json().organization_invitation_sent).toBeUndefined();

    const vehicleId = uuid();
    const addedVehicle = await app.inject({
      method: "POST",
      url: `/v1/organizations/${org.id}/vehicles`,
      headers: auth(fleetToken),
      payload: {
        id: vehicleId, name: "Taxi 1", make: "Toyota", model: "Camry", year: 2022,
        license_plate: `TAX${vehicleId.slice(0, 4)}`, vin: vehicleId.replaceAll("-", "").slice(0, 17),
        fuel_type: "hybrid_plugin", mileage: 100, lifecycle_template: "taxi_fleet",
      },
    });
    expect(addedVehicle.statusCode).toBe(201);
    expect(addedVehicle.json().status).toBe("available");

    const assignment = await app.inject({
      method: "POST",
      url: `/v1/organizations/${org.id}/assignments`,
      headers: auth(fleetToken),
      payload: { vehicle_id: vehicleId, driver_id: driverId },
    });
    expect(assignment.statusCode).toBe(201);

    const driverFleetLogin = await app.inject({
      method: "POST",
      url: "/v1/auth/login",
      payload: { email: driverEmail, password: "TempPass123", surface: "fleet" },
    });
    expect(driverFleetLogin.statusCode).toBe(403);
    expect(driverFleetLogin.json().error.code).toBe("portal_access_restricted");

    const driverLogin = await app.inject({
      method: "POST",
      url: "/v1/auth/login",
      payload: { email: driverEmail, password: "TempPass123" },
    });
    expect(driverLogin.statusCode).toBe(200);
    const tempDriverToken = driverLogin.json().access_token as string;
    const changePw = await app.inject({
      method: "POST",
      url: "/v1/auth/change-password",
      headers: auth(tempDriverToken),
      payload: { current_password: "TempPass123", new_password: "password1" },
    });
    expect(changePw.statusCode).toBe(204);
    const driverRelogin = await app.inject({
      method: "POST",
      url: "/v1/auth/login",
      payload: { email: driverEmail, password: "password1" },
    });
    expect(driverRelogin.statusCode).toBe(200);
    const driverToken = driverRelogin.json().access_token as string;
    const driverVehicles = await app.inject({ method: "GET", url: `/v1/organizations/${org.id}/vehicles`, headers: auth(driverToken) });
    expect(driverVehicles.statusCode).toBe(403);
    expect(driverVehicles.json().error.code).toBe("forbidden");
    const driverVehicle = await app.inject({ method: "GET", url: "/v1/drivers/my-vehicle", headers: auth(driverToken) });
    expect(driverVehicle.statusCode).toBe(200);
    const workOrder = await app.inject({
      method: "POST",
      url: `/v1/organizations/${org.id}/work-orders`,
      headers: auth(driverToken),
      payload: { vehicle_id: vehicleId, odometer_km: 120, issue_type: "wear_tear", description: "Brakes are squeaking", urgency: "medium" },
    });
    expect(workOrder.statusCode).toBe(201);
    const ownReports = await app.inject({ method: "GET", url: "/v1/drivers/my-work-orders", headers: auth(driverToken) });
    expect(ownReports.json().items).toHaveLength(1);

    const mechanicLogin = await app.inject({
      method: "POST",
      url: "/v1/auth/login",
      payload: { email: mechanic.email, password: "password1", surface: "fleet" },
    });
    const ordersUrl = `/v1/organizations/${org.id}/work-orders`;
    const vehicleOrdersUrl = `${ordersUrl}?vehicle_id=${vehicleId}`;
    const mechanicHeaders = auth(mechanicLogin.json().access_token);
    const ordersBeforeAssignment = await app.inject({ url: vehicleOrdersUrl, headers: mechanicHeaders });
    expect(ordersBeforeAssignment.statusCode).toBe(200);
    expect(ordersBeforeAssignment.json().items).toEqual([]);
    const service = await app.inject({
      method: "POST",
      url: `/v1/organizations/${org.id}/vehicles/${vehicleId}/service-records`,
      headers: auth(mechanicLogin.json().access_token),
      payload: { serviced_on: "2026-09-10", odometer: 125, total_cost: 80, items: [{ name: "Brake inspection" }] },
    });
    expect(service.statusCode).toBe(201);

    const resolved = await app.inject({
      method: "PATCH",
      url: `/v1/organizations/${org.id}/work-orders/${workOrder.json().id}`,
      headers: auth(fleetToken),
      payload: { status: "in_progress", assigned_to: addMechanic.json().user_id },
    });
    expect(resolved.statusCode).toBe(200);

    const assignedOrders = await app.inject({ url: vehicleOrdersUrl, headers: mechanicHeaders });
    expect(assignedOrders.statusCode).toBe(200);
    expect(assignedOrders.json().items.map((order: { id: string }) => order.id)).toEqual([workOrder.json().id]);
    const otherVehicleOrders = await app.inject({ url: `${ordersUrl}?vehicle_id=${uuid()}`, headers: auth(fleetToken) });
    expect(otherVehicleOrders.statusCode).toBe(200);
    expect(otherVehicleOrders.json().items).toEqual([]);
    const malformedVehicle = await app.inject({ url: `${ordersUrl}?vehicle_id=invalid`, headers: auth(fleetToken) });
    expect(malformedVehicle.statusCode).toBe(422);

    // Owner-audience tokens (the mobile app) may read shared fleet context but
    // must not reach management routes — those are Fleet Portal (dco-fleet) only.
    const mobileSurfaceLogin = await app.inject({
      method: "POST",
      url: "/v1/auth/login",
      payload: { email: fleetOwner.email, password: "password1" },
    });
    expect(mobileSurfaceLogin.statusCode).toBe(200);
    const mobileStyleToken = mobileSurfaceLogin.json().access_token as string;
    const membersViaOwnerAudience = await app.inject({ method: "GET", url: `/v1/organizations/${org.id}/members`, headers: auth(mobileStyleToken) });
    expect(membersViaOwnerAudience.statusCode).toBe(403);
    expect(membersViaOwnerAudience.json().error.code).toBe("forbidden");
    const orgContextViaOwnerAudience = await app.inject({ method: "GET", url: "/v1/organizations/me", headers: auth(mobileStyleToken) });
    expect(orgContextViaOwnerAudience.statusCode).toBe(200);

    const suspended = await app.inject({
      method: "PATCH",
      url: `/v1/admin/organizations/${org.id}/status`,
      headers: auth(platformAdmin),
      payload: { status: "suspended" },
    });
    expect(suspended.statusCode).toBe(200);
    const afterSuspension = await app.inject({ method: "GET", url: `/v1/organizations/${org.id}/vehicles`, headers: auth(fleetToken) });
    expect(afterSuspension.statusCode).toBe(403);
    await app.close();
  });

  it("supports CSV inventory, inspections, and analytics", async () => {
    const { app } = await createTestApp();
    const platformAdmin = await adminToken(app);
    const fleetOwner = await signup(app, "ops-owner");
    const driverEmail = `ops-driver-${uuid()}@test.local`;
    const created = await app.inject({
      method: "POST", url: "/v1/admin/organizations", headers: auth(platformAdmin),
      payload: { name: "Ops Fleet", type: "taxi_fleet", admin_email: fleetOwner.email },
    });
    const orgId = created.json().id as string;
    await grantTestFleet(app, platformAdmin, orgId);
    await app.inject({ method: "PATCH", url: `/v1/admin/organizations/${orgId}/status`, headers: auth(platformAdmin), payload: { status: "active" } });
    const ownerFleetLogin = await app.inject({ method: "POST", url: "/v1/auth/login", payload: { email: fleetOwner.email, password: "password1", surface: "fleet" } });
    const ownerToken = ownerFleetLogin.json().access_token as string;
    const addOpsDriver = await app.inject({ method: "POST", url: `/v1/organizations/${orgId}/members`, headers: auth(ownerToken), payload: { email: driverEmail, role: "org_driver", temporary_password: "TempPass123" } });
    expect(addOpsDriver.statusCode).toBe(201);
    const driverId = addOpsDriver.json().user_id as string;

    const boundary = "dco-fleet-csv-boundary";
    const vin = uuid().replaceAll("-", "").slice(0, 17);
    const csv = `name,make,model,year,plate,vin,fuel_type,mileage,lifecycle_template\nTaxi CSV,Toyota,Camry,2022,CSV123,${vin},petrol,100,taxi_fleet\n`;
    const csvPayload = `--${boundary}\r\nContent-Disposition: form-data; name="file"; filename="fleet.csv"\r\nContent-Type: text/csv\r\n\r\n${csv}\r\n--${boundary}--\r\n`;
    const imported = await app.inject({
      method: "POST",
      url: `/v1/organizations/${orgId}/vehicles/import`,
      headers: { ...auth(ownerToken), "content-type": `multipart/form-data; boundary=${boundary}` },
      payload: csvPayload,
    });
    expect(imported.statusCode).toBe(202);
    const importJobId = imported.json().job_id as string;
    let importResult = await app.inject({
      method: "GET", url: `/v1/organizations/${orgId}/vehicles/import/${importJobId}`, headers: auth(ownerToken),
    });
    for (let attempt = 0; attempt < 20 && importResult.json().status === "processing"; attempt += 1) {
      await new Promise((resolve) => setTimeout(resolve, 10));
      importResult = await app.inject({
        method: "GET", url: `/v1/organizations/${orgId}/vehicles/import/${importJobId}`, headers: auth(ownerToken),
      });
    }
    expect(importResult.json().status).toBe("completed");
    expect(importResult.json().success_count).toBe(1);
    const vehicleId = importResult.json().rows[0].vehicle_id as string;

    const assignment = await app.inject({
      method: "POST", url: `/v1/organizations/${orgId}/assignments`, headers: auth(ownerToken),
      payload: { vehicle_id: vehicleId, driver_id: driverId },
    });
    expect(assignment.statusCode).toBe(201);
    const opsTempLogin = await app.inject({
      method: "POST",
      url: "/v1/auth/login",
      payload: { email: driverEmail, password: "TempPass123" },
    });
    expect(opsTempLogin.statusCode).toBe(200);
    const changePw2 = await app.inject({
      method: "POST",
      url: "/v1/auth/change-password",
      headers: auth(opsTempLogin.json().access_token as string),
      payload: { current_password: "TempPass123", new_password: "password1" },
    });
    expect(changePw2.statusCode).toBe(204);
    const driverLogin = await app.inject({
      method: "POST",
      url: "/v1/auth/login",
      payload: { email: driverEmail, password: "password1" },
    });
    expect(driverLogin.statusCode).toBe(200);
    const driverToken = driverLogin.json().access_token as string;
    const driverContext = await app.inject({ method: "GET", url: "/v1/drivers/my-vehicle", headers: auth(driverToken) });
    expect(driverContext.statusCode).toBe(200);
    expect(driverContext.json().vehicle.id).toBe(vehicleId);

    const managerEmail = `ops-manager-${uuid()}@test.local`;
    const manager = await app.inject({
      method: "POST", url: `/v1/organizations/${orgId}/members`, headers: auth(ownerToken),
      payload: { email: managerEmail, role: "org_manager" },
    });
    expect(manager.statusCode).toBe(201);
    const login = async (password: string) => app.inject({
      method: "POST", url: "/v1/auth/login", payload: { email: managerEmail, password, surface: "fleet" },
    });
    const temporary = manager.json().temporary_password;
    const changed = await app.inject({
      method: "POST", url: "/v1/auth/change-password", headers: auth((await login(temporary)).json().access_token),
      payload: { current_password: temporary, new_password: "ManagerPass123!" },
    });
    expect(changed.statusCode).toBe(204);
    const managerHeaders = auth((await login("ManagerPass123!")).json().access_token);
    const templates = `/v1/organizations/${orgId}/inspection-templates`;
    const checklist = { name: "Pre-trip", items: [
      { item_name: "Tires", required: true }, { item_name: "Lights", required: true },
      { item_name: "Mirror", required: false },
    ] };
    const template = await app.inject({ method: "POST", url: templates, headers: managerHeaders, payload: checklist });
    expect(template.statusCode).toBe(201);
    const url = `${templates}/${template.json().id}`;
    const start = () => app.inject({
      method: "POST", url: `/v1/organizations/${orgId}/inspections`, headers: auth(driverToken),
      payload: { vehicle_id: vehicleId, template_id: template.json().id, inspection_type: "pre_trip" },
    });
    const inspection = await start();
    expect(inspection.statusCode).toBe(201);
    expect(inspection.json().checklist).toEqual(checklist);
    expect((await app.inject({ method: "PATCH", url, headers: auth(driverToken), payload: { archived: true } })).statusCode).toBe(403);
    const edited = await app.inject({ method: "PATCH", url, headers: managerHeaders,
      payload: { name: "Revised", items: [{ item_name: "Brakes" }] } });
    expect(edited.statusCode).toBe(200);
    const archived = await app.inject({ method: "PATCH", url, headers: managerHeaders, payload: { archived: true } });
    expect(archived.json().archived).toBe(true);
    const list = (headers: ReturnType<typeof auth>) => app.inject({ method: "GET", url: templates + "?include_archived=true", headers });
    expect((await list(auth(driverToken))).json().items).toEqual([]);
    expect((await list(managerHeaders)).json().items[0].archived).toBe(true);
    expect((await start()).statusCode).toBe(404);
    const incomplete = await app.inject({
      method: "PATCH", url: `/v1/organizations/${orgId}/inspections/${inspection.json().id}`, headers: auth(driverToken),
      payload: { items: [{ item_name: "Tires", result: "ok" }] },
    });
    expect(incomplete.statusCode).toBe(400);
    const failed = await app.inject({
      method: "PATCH", url: `/v1/organizations/${orgId}/inspections/${inspection.json().id}`, headers: auth(driverToken),
      payload: { items: [{ item_name: "Tires", result: "not_ok" }, { item_name: "Lights", result: "ok" }] },
    });
    expect(failed.statusCode).toBe(200);
    expect(failed.json().status).toBe("failed");
    const driverInspections = await app.inject({ method: "GET", url: "/v1/drivers/my-inspections", headers: auth(driverToken) });
    expect(driverInspections.json().items).toHaveLength(1);
    expect(driverInspections.json().items[0].checklist).toEqual(checklist);
    const retry = await app.inject({
      method: "PATCH", url: `/v1/organizations/${orgId}/inspections/${inspection.json().id}`, headers: auth(driverToken),
      payload: { items: [{ item_name: "Tires", result: "ok" }, { item_name: "Lights", result: "ok" }] },
    });
    expect(retry.statusCode).toBe(404);
    const sideEffects = await app.db.execute(sql`
      SELECT (SELECT count(*)::int FROM work_orders WHERE org_id = ${orgId}) AS orders,
             (SELECT count(*)::int FROM fleet_incidents WHERE org_id = ${orgId}) AS incidents
    `);
    expect(sideEffects.rows[0]).toEqual({ orders: 0, incidents: 0 });
    const restored = await app.inject({ method: "PATCH", url, headers: auth(ownerToken), payload: { archived: false } });
    expect(restored.json()).toMatchObject({ archived: false, name: "Revised" });
    expect((await list(auth(driverToken))).json().items[0].name).toBe("Revised");

    const history = await app.inject({ method: "GET", url: `/v1/organizations/${orgId}/inspections`, headers: auth(ownerToken) });
    expect(history.statusCode).toBe(200);
    expect(history.json().items).toEqual([expect.objectContaining({
      id: inspection.json().id,
      checklist,
      vehicle_id: vehicleId,
      vehicle_name: "Taxi CSV",
      vehicle_license_plate: "CSV123",
      status: "failed",
      items: expect.arrayContaining([expect.objectContaining({ item_name: "Tires", result: "not_ok" })]),
    })]);
    const outsider = await signup(app, "inspection-outsider");
    const otherOrg = await app.inject({
      method: "POST", url: "/v1/admin/organizations", headers: auth(platformAdmin),
      payload: { name: "Other Inspection Fleet", type: "taxi_fleet", admin_email: outsider.email },
    });
    expect(otherOrg.statusCode).toBe(201);
    await grantTestFleet(app, platformAdmin, otherOrg.json().id);
    await app.inject({ method: "PATCH", url: `/v1/admin/organizations/${otherOrg.json().id}/status`, headers: auth(platformAdmin), payload: { status: "active" } });
    const outsiderLogin = await app.inject({ method: "POST", url: "/v1/auth/login", payload: { email: outsider.email, password: "password1", surface: "fleet" } });
    expect(outsiderLogin.statusCode).toBe(200);
    const forbiddenHistory = await app.inject({ method: "GET", url: `/v1/organizations/${orgId}/inspections`, headers: auth(outsiderLogin.json().access_token) });
    expect(forbiddenHistory.statusCode).toBe(403);

    const fleetAnalytics = await app.inject({ method: "GET", url: `/v1/organizations/${orgId}/analytics/fleet`, headers: auth(ownerToken) });
    expect(fleetAnalytics.statusCode).toBe(200);
    expect(fleetAnalytics.json().active_assignments).toBe(1);
    expect(fleetAnalytics.json().open_work_orders).toBe(0);
    const exportReport = await app.inject({ method: "GET", url: `/v1/organizations/${orgId}/reports/export?type=vehicles`, headers: auth(ownerToken) });
    expect(exportReport.statusCode).toBe(200);
    expect(exportReport.headers["content-type"]).toContain("text/csv");
    await app.close();
  });

  it("transfers showroom inventory to a buyer with warranty history", async () => {
    const { app } = await createTestApp();
    const platformAdmin = await adminToken(app);
    const fleetOwner = await signup(app, "dealer-owner");
    const buyer = await signup(app, "buyer");
    const created = await app.inject({
      method: "POST", url: "/v1/admin/organizations", headers: auth(platformAdmin),
      payload: { name: "Used Cars", type: "showroom", admin_email: fleetOwner.email },
    });
    const orgId = created.json().id as string;
    await grantTestFleet(app, platformAdmin, orgId);
    await app.inject({ method: "PATCH", url: `/v1/admin/organizations/${orgId}/status`, headers: auth(platformAdmin), payload: { status: "active" } });
    const fleetLogin = await app.inject({ method: "POST", url: "/v1/auth/login", payload: { email: fleetOwner.email, password: "password1", surface: "fleet" } });
    const fleetToken = fleetLogin.json().access_token as string;
    const vehicleId = uuid();
    const vehicle = await app.inject({
      method: "POST", url: `/v1/organizations/${orgId}/vehicles`, headers: auth(fleetToken),
      payload: {
        id: vehicleId, name: "Showroom Car", make: "Honda", model: "Civic", year: 2023,
        license_plate: `SHW${vehicleId.slice(0, 4)}`, vin: vehicleId.replaceAll("-", "").slice(0, 17),
        fuel_type: "petrol", mileage: 1200, lifecycle_template: "showroom",
      },
    });
    expect(vehicle.json().status).toBe("inventory");
    await app.inject({ method: "PATCH", url: `/v1/organizations/${orgId}/vehicles/${vehicleId}`, headers: auth(fleetToken), payload: { status: "listed" } });
    await app.inject({ method: "PATCH", url: `/v1/organizations/${orgId}/vehicles/${vehicleId}`, headers: auth(fleetToken), payload: { status: "reserved" } });
    const statusPath = `/v1/organizations/${orgId}/vehicles/${vehicleId}`;
    const staleStatus = await app.inject({ method: "PATCH", url: statusPath, headers: auth(fleetToken),
      payload: { status: "listed", expected_status: "listed" } });
    expect(staleStatus.statusCode).toBe(409);
    expect(staleStatus.json().error.code).toBe("vehicle_status_changed");
    const bypassHandover = await app.inject({ method: "PATCH", url: statusPath, headers: auth(fleetToken),
      payload: { status: "sold", expected_status: "reserved" } });
    expect(bypassHandover.statusCode).toBe(409);
    expect(bypassHandover.json().error.code).toBe("handover_required");
    const inventory = await app.inject({ method: "GET", url: `/v1/organizations/${orgId}/vehicles`, headers: auth(fleetToken) });
    expect(inventory.json().items.find((item: { id: string }) => item.id === vehicleId).status).toBe("reserved");
    const template = await app.inject({
      method: "POST", url: `/v1/organizations/${orgId}/warranty-templates`, headers: auth(fleetToken),
      payload: { name: "One year", duration_years: 1, mileage_limit_km: 20000, coverage_categories: ["Engine"] },
    });
    expect(template.statusCode).toBe(201);
    const transfer = await completeHandover(app, {
      orgId, token: fleetToken, vehicleId, buyerEmail: buyer.email,
      saleDate: "2026-09-10", currentMileageKm: 1200, warrantyTemplateId: template.json().id,
    });
    expect(transfer.statusCode, transfer.body).toBe(201);
    const buyerVehicles = await app.inject({ method: "GET", url: "/v1/vehicles", headers: auth(buyer.token) });
    expect(buyerVehicles.json().items.map((item: { id: string }) => item.id)).toContain(vehicleId);
    const warranty = await app.inject({ method: "GET", url: `/v1/vehicles/${vehicleId}/warranty`, headers: auth(buyer.token) });
    expect(warranty.statusCode).toBe(200);
    expect(warranty.json().status).toBe("active");
    const transferred = await app.inject({ method: "GET", url: `/v1/organizations/${orgId}/transferred`, headers: auth(fleetToken) });
    expect(transferred.json().items).toHaveLength(1);
    await app.close();
  });
});

describe("Approved workshop warranty access", () => {
  it("provisions workshop accounts, scopes in-warranty vehicles, and logs service", async () => {
    const { app } = await createTestApp();
    const platformAdmin = await adminToken(app);
    const fleetOwner = await signup(app, "ws-owner");
    const buyer = await signup(app, "ws-buyer");
    const workshopUser = await signup(app, "ws-worker");

    const created = await app.inject({
      method: "POST", url: "/v1/admin/organizations", headers: auth(platformAdmin),
      payload: { name: "City Motors", type: "showroom", admin_email: fleetOwner.email },
    });
    const orgId = created.json().id as string;
    await grantTestFleet(app, platformAdmin, orgId);
    await app.inject({ method: "PATCH", url: `/v1/admin/organizations/${orgId}/status`, headers: auth(platformAdmin), payload: { status: "active" } });
    const fleetLogin = await app.inject({ method: "POST", url: "/v1/auth/login", payload: { email: fleetOwner.email, password: "password1", surface: "fleet" } });
    const fleetToken = fleetLogin.json().access_token as string;

    const partner = await app.inject({
      method: "POST", url: "/v1/admin/partners", headers: auth(platformAdmin),
      payload: { name: "Approved Garage", type: "workshop", status: "verified" },
    });
    expect(partner.statusCode).toBe(201);
    const partnerId = partner.json().id as string;
    const unverified = await app.inject({
      method: "POST", url: "/v1/admin/partners", headers: auth(platformAdmin),
      payload: { name: "Draft Garage", type: "workshop", status: "draft" },
    });
    const unverifiedId = unverified.json().id as string;

    const notVerified = await app.inject({
      method: "POST", url: `/v1/organizations/${orgId}/workshops`, headers: auth(fleetToken), payload: { partner_id: unverifiedId },
    });
    expect(notVerified.statusCode).toBe(409);
    expect(notVerified.json().error.code).toBe("workshop_not_verified");

    const approved = await app.inject({
      method: "POST", url: `/v1/organizations/${orgId}/workshops`, headers: auth(fleetToken), payload: { partner_id: partnerId },
    });
    expect(approved.statusCode).toBe(201);
    const duplicate = await app.inject({
      method: "POST", url: `/v1/organizations/${orgId}/workshops`, headers: auth(fleetToken), payload: { partner_id: partnerId },
    });
    expect(duplicate.statusCode).toBe(409);
    const workshopList = await app.inject({ method: "GET", url: `/v1/organizations/${orgId}/workshops`, headers: auth(fleetToken) });
    expect(workshopList.json().items).toHaveLength(1);

    const unapprovedTemplate = await app.inject({
      method: "POST", url: `/v1/organizations/${orgId}/warranty-templates`, headers: auth(fleetToken),
      payload: { name: "One year draft", duration_years: 1, mileage_limit_km: 1000, approved_workshop_ids: [unverifiedId] },
    });
    expect(unapprovedTemplate.statusCode).toBe(422);
    expect(unapprovedTemplate.json().error.code).toBe("workshop_not_approved");

    const blockedLogin = await app.inject({
      method: "POST", url: "/v1/auth/login", payload: { email: workshopUser.email, password: "password1", surface: "workshop" },
    });
    expect(blockedLogin.statusCode).toBe(403);
    expect(blockedLogin.json().error.code).toBe("workshop_access_required");

    const linked = await app.inject({
      method: "POST", url: `/v1/admin/partners/${partnerId}/workshop-accounts`, headers: auth(platformAdmin), payload: { email: workshopUser.email },
    });
    expect(linked.statusCode).toBe(201);
    expect(linked.json().account_created).toBe(false);
    expect(linked.json().temporary_password).toBeNull();

    const workshopLogin = await app.inject({
      method: "POST", url: "/v1/auth/login", payload: { email: workshopUser.email, password: "password1", surface: "workshop" },
    });
    expect(workshopLogin.statusCode).toBe(200);
    const workshopToken = workshopLogin.json().access_token as string;
    const refreshed = await app.inject({ method: "POST", url: "/v1/auth/refresh", payload: { refresh_token: workshopLogin.json().refresh_token } });
    expect(refreshed.statusCode).toBe(200);
    const refreshedVehicles = await app.inject({ method: "GET", url: "/v1/workshops/my-vehicles", headers: auth(refreshed.json().access_token) });
    expect(refreshedVehicles.statusCode).toBe(200);

    const ownerOnWorkshopRoute = await app.inject({ method: "GET", url: "/v1/workshops/my-vehicles", headers: auth(fleetToken) });
    expect(ownerOnWorkshopRoute.statusCode).toBe(403);
    const workshopOnOwnerRoute = await app.inject({ method: "GET", url: "/v1/vehicles", headers: auth(workshopToken) });
    expect(workshopOnOwnerRoute.statusCode).toBe(403);
    const emptyBeforeSale = await app.inject({ method: "GET", url: "/v1/workshops/my-vehicles", headers: auth(workshopToken) });
    expect(emptyBeforeSale.json().items).toHaveLength(0);

    const template = await app.inject({
      method: "POST", url: `/v1/organizations/${orgId}/warranty-templates`, headers: auth(fleetToken),
      payload: { name: "One year", duration_years: 1, mileage_limit_km: 1000, coverage_categories: ["Engine"], approved_workshop_ids: [partnerId] },
    });
    expect(template.statusCode).toBe(201);
    expect(template.json().approved_workshop_ids).toEqual([partnerId]);

    const vehicleId = uuid();
    const vehicle = await app.inject({
      method: "POST", url: `/v1/organizations/${orgId}/vehicles`, headers: auth(fleetToken),
      payload: {
        id: vehicleId, name: "Showroom WS", make: "Honda", model: "Civic", year: 2023,
        license_plate: `WSH${vehicleId.slice(0, 4)}`, vin: vehicleId.replaceAll("-", "").slice(0, 17),
        fuel_type: "petrol", mileage: 1200, lifecycle_template: "showroom",
      },
    });
    expect(vehicle.statusCode).toBe(201);
    await app.inject({ method: "PATCH", url: `/v1/organizations/${orgId}/vehicles/${vehicleId}`, headers: auth(fleetToken), payload: { status: "listed" } });
    await app.inject({ method: "PATCH", url: `/v1/organizations/${orgId}/vehicles/${vehicleId}`, headers: auth(fleetToken), payload: { status: "reserved" } });
    const transfer = await completeHandover(app, {
      orgId, token: fleetToken, vehicleId, buyerEmail: buyer.email,
      saleDate: "2026-09-15", currentMileageKm: 1200, warrantyTemplateId: template.json().id,
    });
    expect(transfer.statusCode, transfer.body).toBe(201);
    const warranty = await app.inject({ method: "GET", url: `/v1/vehicles/${vehicleId}/warranty`, headers: auth(buyer.token) });
    expect(warranty.json().status).toBe("active");

    const inWarranty = await app.inject({ method: "GET", url: "/v1/workshops/my-vehicles", headers: auth(workshopToken) });
    expect(inWarranty.statusCode).toBe(200);
    expect(inWarranty.json().items).toHaveLength(1);
    expect(inWarranty.json().items[0].vehicle.id).toBe(vehicleId);
    expect(inWarranty.body).not.toContain(buyer.email);

    const regression = await app.inject({
      method: "POST", url: `/v1/workshops/${vehicleId}/service`, headers: auth(workshopToken),
      payload: { serviced_on: "2026-09-20", odometer_km: 1100, total_cost: 100, items: [{ name: "Oil change" }] },
    });
    expect(regression.statusCode).toBe(400);
    expect(regression.json().error.code).toBe("odometer_regression");
    const tomorrow = new Date(Date.now() + 86_400_000).toISOString().slice(0, 10);
    const future = await app.inject({
      method: "POST", url: `/v1/workshops/${vehicleId}/service`, headers: auth(workshopToken),
      payload: { serviced_on: tomorrow, odometer_km: 1300, total_cost: 100, items: [{ name: "Oil change" }] },
    });
    expect(future.statusCode).toBe(422);

    await app.db.execute(sql`UPDATE operational_currency_control SET enabled=true`);
    const currencyChoice = await app.inject({method:'PUT',url:'/v1/me/currency',headers:auth(buyer.token),payload:{currency:'THB',expected_currency:'MMK'}});
    expect(currencyChoice.statusCode,currencyChoice.body).toBe(200);
    const workshopCurrencies = await app.inject({method:'GET',url:'/v1/workshops/my-vehicles',headers:auth(workshopToken)});
    expect(workshopCurrencies.json().items[0].currency).toBe('THB');
    const service = await app.inject({
      method: "POST", url: `/v1/workshops/${vehicleId}/service`, headers: auth(workshopToken),
      payload: { serviced_on: "2026-09-20", odometer_km: 1500, total_cost: 240, currency: "THB", notes: "Warranty service", items: [{ name: "Oil change", line_cost: 140 }, { name: "Filter", line_cost: 100 }] },
    });
    expect(service.statusCode).toBe(201);
    expect(service.json().workshop_name).toBe("Approved Garage");
    expect(service.json().currency).toBe("THB");
    const buyerRecords = await app.inject({ method: "GET", url: `/v1/vehicles/${vehicleId}/service-records`, headers: auth(buyer.token) });
    expect(buyerRecords.statusCode).toBe(200);
    expect(buyerRecords.json().items).toHaveLength(1);
    expect(buyerRecords.json().items[0].workshop_name).toBe("Approved Garage");
    const buyerVehicle = await app.inject({ method: "GET", url: `/v1/vehicles/${vehicleId}`, headers: auth(buyer.token) });
    expect(buyerVehicle.json().mileage).toBe(1500);

    const removed = await app.inject({
      method: "DELETE", url: `/v1/organizations/${orgId}/workshops/${partnerId}`, headers: auth(fleetToken),
    });
    expect(removed.statusCode).toBe(204);
    const afterRemoval = await app.inject({ method: "GET", url: `/v1/organizations/${orgId}/workshops`, headers: auth(fleetToken) });
    expect(afterRemoval.json().items).toHaveLength(0);
    const noLongerVisible = await app.inject({ method: "GET", url: "/v1/workshops/my-vehicles", headers: auth(workshopToken) });
    expect(noLongerVisible.json().items).toHaveLength(0);
    const noFurtherService = await app.inject({
      method: "POST", url: `/v1/workshops/${vehicleId}/service`, headers: auth(workshopToken),
      payload: { serviced_on: "2026-09-21", odometer_km: 1600, total_cost: 50, items: [{ name: "Check" }] },
    });
    expect(noFurtherService.statusCode).toBe(404);
    await app.close();
  });
});

describe("Driver provisioning", () => {
  it("provisions drivers via Members with temporary passwords, rejects personal-email reuse", async () => {
    const { app } = await createTestApp();
    const platformAdmin = await adminToken(app);
    const fleetOwner = await signup(app, "fleet-owner");

    const created = await app.inject({
      method: "POST",
      url: "/v1/admin/organizations",
      headers: auth(platformAdmin),
      payload: { name: "Driver Test Fleet", type: "taxi_fleet", admin_email: fleetOwner.email },
    });
    expect(created.statusCode).toBe(201);
    const org = created.json();

    await grantTestFleet(app, platformAdmin, org.id);
    await app.inject({
      method: "PATCH",
      url: `/v1/admin/organizations/${org.id}/status`,
      headers: auth(platformAdmin),
      payload: { status: "active" },
    });

    const fleetLogin = await app.inject({
      method: "POST",
      url: "/v1/auth/login",
      payload: { email: fleetOwner.email, password: "password1", surface: "fleet" },
    });
    expect(fleetLogin.statusCode).toBe(200);
    const fleetToken = fleetLogin.json().access_token as string;

    // Driver creation now happens via Members provisioning (email + temp password).
    const driverEmail = "driver-john@example.com";
    const createDriver = await app.inject({
      method: "POST",
      url: `/v1/organizations/${org.id}/members`,
      headers: auth(fleetToken),
      payload: { email: driverEmail, role: "org_driver", temporary_password: "TempPass123" },
    });
    expect(createDriver.statusCode).toBe(201);
    const driver = createDriver.json();
    expect(driver.account_created).toBe(true);
    expect(driver.temporary_password).toBe("TempPass123");
    expect(driver.role).toBe("org_driver");
    const driverId = driver.user_id;

    // The old username-based driver creation route is gone.
    const oldRoute = await app.inject({
      method: "POST",
      url: `/v1/organizations/${org.id}/drivers`,
      headers: auth(fleetToken),
      payload: { username: "driver_john", display_name: "John Doe", password: "InitialPass123" },
    });
    expect(oldRoute.statusCode).toBe(404);

    // Reusing a personal account email for a driver invite is rejected.
    const personal = await signup(app, "existing-personal");
    const reuse = await app.inject({
      method: "POST",
      url: `/v1/organizations/${org.id}/members`,
      headers: auth(fleetToken),
      payload: { email: personal.email, role: "org_driver" },
    });
    expect(reuse.statusCode).toBe(409);
    expect(reuse.json().error.code).toBe("personal_account_exists");

    const loginDriver = await app.inject({
      method: "POST",
      url: "/v1/auth/login",
      payload: { email: driverEmail, password: "TempPass123" },
    });
    expect(loginDriver.statusCode).toBe(200);
    const driverToken = loginDriver.json().access_token as string;

    const fleetReject = await app.inject({
      method: "POST",
      url: "/v1/auth/login",
      payload: { email: driverEmail, password: "TempPass123", surface: "fleet" },
    });
    expect(fleetReject.statusCode).toBe(403);
    expect(fleetReject.json().error.code).toBe("portal_access_restricted");

    const myVehicle = await app.inject({ method: "GET", url: "/v1/drivers/my-vehicle", headers: auth(driverToken) });
    expect(myVehicle.statusCode).toBe(403);
    expect(myVehicle.json().error.code).toBe("password_change_required");

    const changePw = await app.inject({
      method: "POST",
      url: "/v1/auth/change-password",
      headers: auth(driverToken),
      payload: { current_password: "TempPass123", new_password: "NewPass456" },
    });
    expect(changePw.statusCode).toBe(204);

    const freshDriver = await app.inject({ method: "POST", url: "/v1/auth/login", payload: { email: driverEmail, password: "NewPass456" } });
    const myVehicleAfter = await app.inject({ method: "GET", url: "/v1/drivers/my-vehicle", headers: auth(freshDriver.json().access_token) });
    expect(myVehicleAfter.statusCode).toBe(200);
    expect(myVehicleAfter.json().assignment).toBeNull();

    const deactivate = await app.inject({
      method: "POST",
      url: `/v1/organizations/${org.id}/members/${driverId}/status`,
      headers: auth(fleetToken),
      payload: { status: "deactivated" },
    });
    expect(deactivate.statusCode).toBe(200);
    expect(deactivate.json().status).toBe("deactivated");

    const loginDeactivated = await app.inject({
      method: "POST",
      url: "/v1/auth/login",
      payload: { email: driverEmail, password: "NewPass456" },
    });
    expect(loginDeactivated.statusCode).toBe(200);
    const blockedFleet = await app.inject({ method: "GET", url: "/v1/drivers/my-vehicle", headers: auth(loginDeactivated.json().access_token) });
    expect(blockedFleet.statusCode).toBe(403);
    expect(blockedFleet.json().error.code).toBe("membership_inactive");

    const reactivate = await app.inject({
      method: "POST",
      url: `/v1/organizations/${org.id}/members/${driverId}/status`,
      headers: auth(fleetToken),
      payload: { status: "active" },
    });
    expect(reactivate.statusCode).toBe(200);
    expect(reactivate.json().status).toBe("active");

    const loginReactivated = await app.inject({
      method: "POST",
      url: "/v1/auth/login",
      payload: { email: driverEmail, password: "NewPass456" },
    });
    expect(loginReactivated.statusCode).toBe(200);

    const resetUrl = `/v1/organizations/${org.id}/members/${driverId}/reset-password`;
    const previousSession = loginReactivated.json();
    expect((await app.inject({
      method: "POST", url: resetUrl, headers: auth(previousSession.access_token),
    })).statusCode).toBe(403);
    expect((await app.inject({
      method: "POST", url: `/v1/organizations/${uuid()}/members/${driverId}/reset-password`, headers: auth(fleetToken),
    })).statusCode).toBe(403);
    expect((await app.inject({
      method: "POST", url: `/v1/organizations/${org.id}/members/${fleetOwner.id}/reset-password`, headers: auth(fleetToken),
    })).statusCode).toBe(403);

    const reset = await app.inject({ method: "POST", url: resetUrl, headers: auth(fleetToken) });
    expect(reset.statusCode).toBe(200);
    expect((await app.inject({
      method: "GET", url: "/v1/drivers/my-vehicle", headers: auth(previousSession.access_token),
    })).statusCode).toBe(401);
    expect((await app.inject({
      method: "POST", url: "/v1/auth/refresh", payload: { refresh_token: previousSession.refresh_token },
    })).statusCode).toBe(401);
    expect((await app.inject({
      method: "POST", url: "/v1/auth/login", payload: { email: driverEmail, password: "NewPass456" },
    })).statusCode).toBe(401);
    const temporarySession = await app.inject({
      method: "POST", url: "/v1/auth/login",
      payload: { email: driverEmail, password: reset.json().temporary_password },
    });
    expect(temporarySession.statusCode).toBe(200);
    expect(temporarySession.json().user.must_change_password).toBe(true);

    await app.close();
  });
});

describe("Driver surface realignment (WP1)", () => {
  async function setupFleet(label: string) {
    const { app, db, client } = await createTestApp();
    const platformAdmin = await adminToken(app);
    const fleetOwner = await signup(app, `${label}-owner`);
    const created = await app.inject({
      method: "POST", url: "/v1/admin/organizations", headers: auth(platformAdmin),
      payload: { name: `${label} Fleet`, type: "taxi_fleet", admin_email: fleetOwner.email },
    });
    const orgId = created.json().id as string;
    await grantTestFleet(app, platformAdmin, orgId);
    await app.inject({ method: "PATCH", url: `/v1/admin/organizations/${orgId}/status`, headers: auth(platformAdmin), payload: { status: "active" } });
    const ownerFleetLogin = await app.inject({ method: "POST", url: "/v1/auth/login", payload: { email: fleetOwner.email, password: "password1", surface: "fleet" } });
    const fleetToken = ownerFleetLogin.json().access_token as string;
    return { app, db, client, orgId, fleetOwner, fleetToken };
  }

  async function provisionDriver(app: Awaited<ReturnType<typeof createTestApp>>["app"], orgId: string, fleetToken: string, label: string) {
    const email = `${label}-${uuid()}@test.local`;
    const invite = await app.inject({
      method: "POST", url: `/v1/organizations/${orgId}/members`, headers: auth(fleetToken),
      payload: { email, role: "org_driver", temporary_password: "TempPass123" },
    });
    expect(invite.statusCode).toBe(201);
    const driverId = invite.json().user_id as string;
    const login = await app.inject({ method: "POST", url: "/v1/auth/login", payload: { email, password: "TempPass123" } });
    expect(login.statusCode).toBe(200);
    const token = login.json().access_token as string;
    const changePw = await app.inject({
      method: "POST", url: "/v1/auth/change-password", headers: auth(token),
      payload: { current_password: "TempPass123", new_password: "NewPass456" },
    });
    expect(changePw.statusCode).toBe(204);
    const fresh = await app.inject({ method: "POST", url: "/v1/auth/login", payload: { email, password: "NewPass456" } });
    return { email, driverId, token: fresh.json().access_token as string };
  }

  it("blocks a driver's personal garage with 403 personal_garage_forbidden", async () => {
    const { app, orgId, fleetToken } = await setupFleet("garage-gate");
    const { token } = await provisionDriver(app, orgId, fleetToken, "gate-driver");
    const personalVehicles = await app.inject({ method: "GET", url: "/v1/vehicles", headers: auth(token) });
    expect(personalVehicles.statusCode).toBe(403);
    expect(personalVehicles.json().error.code).toBe("personal_garage_forbidden");
    await app.close();
  });

  it("requires completion_cost on WO completion and auto-creates a service record", async () => {
    const { app, orgId, fleetOwner, fleetToken } = await setupFleet("wo-complete");
    const { driverId, token: driverToken } = await provisionDriver(app, orgId, fleetToken, "wo-driver");
    const vehicleId = uuid();
    await app.inject({
      method: "POST", url: `/v1/organizations/${orgId}/vehicles`, headers: auth(fleetToken),
      payload: {
        id: vehicleId, name: "WO Taxi", make: "Toyota", model: "Camry", year: 2022,
        license_plate: `WOC${vehicleId.slice(0, 4)}`, vin: vehicleId.replaceAll("-", "").slice(0, 17),
        fuel_type: "petrol", mileage: 500, lifecycle_template: "taxi_fleet",
      },
    });
    await app.inject({
      method: "POST", url: `/v1/organizations/${orgId}/assignments`, headers: auth(fleetToken),
      payload: { vehicle_id: vehicleId, driver_id: driverId },
    });
    const workOrder = await app.inject({
      method: "POST", url: `/v1/organizations/${orgId}/work-orders`, headers: auth(driverToken),
      payload: { vehicle_id: vehicleId, odometer_km: 520, issue_type: "wear_tear", description: "Brakes are grinding badly", urgency: "high" },
    });
    expect(workOrder.statusCode).toBe(201);
    const woId = workOrder.json().id as string;
    await app.inject({
      method: "PATCH", url: `/v1/organizations/${orgId}/work-orders/${woId}`, headers: auth(fleetToken),
      payload: { status: "in_progress" },
    });
    const missingCost = await app.inject({
      method: "PATCH", url: `/v1/organizations/${orgId}/work-orders/${woId}`, headers: auth(fleetToken),
      payload: { status: "completed" },
    });
    expect(missingCost.statusCode).toBe(400);
    expect(missingCost.json().error.code).toBe("completion_cost_required");
    const completed = await app.inject({
      method: "PATCH", url: `/v1/organizations/${orgId}/work-orders/${woId}`, headers: auth(fleetToken),
      payload: { status: "completed", completion_cost: 120.5, parts: [{ name: "Brake pads (free-text)" }], resolution_notes: "Replaced pads" },
    });
    expect(completed.statusCode).toBe(200);
    expect(completed.json().completion_cost).toBe(120.5);
    const serviceRecord = completed.json().service_record;
    expect(serviceRecord.odometer).toBe(520);
    expect(serviceRecord.total_cost).toBe(120.5);
    const ledger = await app.inject({ method: "GET", url: `/v1/organizations/${orgId}/records/vehicles/${vehicleId}/expenses`, headers: auth(fleetToken) });
    expect(ledger.json().items).toHaveLength(1);
    expect(ledger.json().items[0]).toMatchObject({ amount: 120.5, source_kind: "service_record", source_id: serviceRecord.id });

    expect(serviceRecord.parts[0].name).toBe("Brake pads (free-text)");
    expect(serviceRecord.parts[0].part_id).toBeNull();
    // Auto record is portal-only; it must not show up in the driver's history.
    const driverHistory = await app.inject({ method: "GET", url: `/v1/organizations/${orgId}/vehicles/${vehicleId}/service-records`, headers: auth(driverToken) });
    expect(driverHistory.statusCode).toBe(403);
    await app.close();
  });

  it("keeps a single accounting entry when a Driver corrects a service", async () => {
    const { app, fleetToken, orgId } = await setupFleet("costs");
    const vehicleId = uuid();
    const added = await app.inject({ method: "POST", url: `/v1/organizations/${orgId}/vehicles`, headers: auth(fleetToken),
      payload: { id: vehicleId, name: "Cost car", make: "Toyota", model: "Camry", year: 2022,
        license_plate: vehicleId.slice(0, 8), vin: vehicleId.replaceAll("-", "").slice(0, 17),
        fuel_type: "petrol", mileage: 100, lifecycle_template: "taxi_fleet" } });
    expect(added.statusCode).toBe(201);
    const driver = await provisionDriver(app, orgId, fleetToken, "cost-driver");
    await app.inject({ method: "POST", url: `/v1/organizations/${orgId}/assignments`, headers: auth(fleetToken),
      payload: { vehicle_id: vehicleId, driver_id: driver.driverId } });
    const base = `/v1/organizations/${orgId}/records`;
    const id = uuid();
    const planId = uuid();
    const plan = await app.inject({ method: "POST", url: `${base}/vehicles/${vehicleId}/plan-items`, headers: auth(fleetToken),
      payload: { next_due_on: "2027-01-01", next_due_mileage: 15000, id: planId, name: "Oil", interval_days: 30, interval_distance: 1000 } });
    expect(plan.statusCode).toBe(201);
    const baseline = plan.json();
    const created = await app.inject({ method: "POST", url: `${base}/vehicles/${vehicleId}/service-records`, headers: auth(driver.token),
      payload: { id, serviced_on: "2026-10-18", odometer: 1000, total_cost: 25, items: [{ name: "Repair", plan_item_id: planId }] } });
    expect(created.statusCode).toBe(201);
    const changed = await app.inject({ method: "PATCH", url: `${base}/service-records/${id}`, headers: { ...auth(driver.token), "if-match": "1" }, payload: { total_cost: 40, serviced_on: "2026-10-01" } });
    expect(changed.statusCode).toBe(200);
    const costs = await app.inject({ method: "GET", url: `${base}/vehicles/${vehicleId}/expenses`, headers: auth(driver.token) });
    expect(costs.json().items).toHaveLength(1);
    expect(costs.json().items[0]).toMatchObject({ amount: 40, source_kind: "service_record", source_id: id });
    const direct = await app.inject({ method: "PATCH", url: `${base}/expenses/${id}`, headers: { ...auth(driver.token), "if-match": "2" }, payload: { amount: 1 } });
    expect(direct.json().error.code).toBe("derived_expense");
    const schedule = await app.inject({ method: "GET", url: `${base}/vehicles/${vehicleId}/plan-items`, headers: auth(driver.token) });
    expect(schedule.json().items.find((p: { id: string }) => p.id === planId)).toMatchObject({ next_due_on: "2026-10-31", next_due_mileage: 2000 });
    const deleted = await app.inject({ method: "DELETE", url: `${base}/service-records/${id}`, headers: { ...auth(driver.token), "if-match": "2" } });
    expect(deleted.statusCode).toBe(204);
    const afterDelete = await app.inject({ method: "GET", url: `${base}/vehicles/${vehicleId}/expenses`, headers: auth(driver.token) });
    expect(afterDelete.json().items).toHaveLength(0);
    const restored = await app.inject({ method: "GET", url: `${base}/vehicles/${vehicleId}/plan-items`, headers: auth(driver.token) });
    expect(restored.json().items.find((p: { id: string }) => p.id === planId)).toMatchObject({ next_due_on: baseline.next_due_on, next_due_mileage: baseline.next_due_mileage });
    await app.close();
  });

  it("uses shared expense forms with full assigned-vehicle history and author-only corrections", async () => {
    const { app, orgId, fleetToken } = await setupFleet("record-parity");
    const first = await provisionDriver(app, orgId, fleetToken, "record-first");
    const second = await provisionDriver(app, orgId, fleetToken, "record-second");
    const vehicleId = uuid();
    const added = await app.inject({ method: "POST", url: `/v1/organizations/${orgId}/vehicles`, headers: auth(fleetToken),
      payload: { id: vehicleId, name: "Shared car", make: "Toyota", model: "Camry", year: 2022,
        license_plate: vehicleId.slice(0, 8), vin: vehicleId.replaceAll("-", "").slice(0, 17),
        fuel_type: "petrol", mileage: 100, lifecycle_template: "taxi_fleet" } });
    expect(added.statusCode).toBe(201);
    for (const driver of [first, second]) {
      expect((await app.inject({ method: "POST", url: `/v1/organizations/${orgId}/assignments`, headers: auth(fleetToken),
        payload: { vehicle_id: vehicleId, driver_id: driver.driverId } })).statusCode).toBe(201);
    }
    const base = `/v1/organizations/${orgId}/records`;
    const expenseId = uuid();
    const created = await app.inject({ method: "POST", url: `${base}/vehicles/${vehicleId}/expenses`, headers: auth(first.token),
      payload: { id: expenseId, category: "tolls", amount: 12, incurred_on: "2026-10-18" } });
    expect(created.statusCode).toBe(201);
    const visible = await app.inject({ method: "GET", url: `${base}/vehicles/${vehicleId}/expenses`, headers: auth(second.token) });
    expect(visible.statusCode).toBe(200);
    expect(visible.json().items[0].amount).toBe(12);
    const reusedId = await app.inject({ method: "POST", url: `${base}/vehicles/${vehicleId}/expenses`, headers: auth(second.token),
      payload: { id: expenseId, category: "tolls", amount: 99, incurred_on: "2026-10-18" } });
    expect(reusedId.statusCode).toBe(409);

    expect((await app.inject({ method: "PATCH", url: `${base}/expenses/${expenseId}`, headers: auth(second.token), payload: { amount: 20 } })).statusCode).toBe(403);
    expect((await app.inject({ method: "PATCH", url: `${base}/expenses/${expenseId}`, headers: { ...auth(first.token), "if-match": "1" }, payload: { amount: 15 } })).statusCode).toBe(200);
    const stale = await app.inject({ method: "PATCH", url: `${base}/expenses/${expenseId}`, headers: { ...auth(first.token), "if-match": "1" }, payload: { amount: 30 } });
    expect(stale.statusCode).toBe(409);
    expect(stale.json().error.code).toBe("revision_conflict");
    const corrected = await app.inject({ method: "PATCH", url: `${base}/expenses/${expenseId}`, headers: { ...auth(fleetToken), "if-match": "2" }, payload: { amount: 18 } });
    expect(corrected.statusCode).toBe(200);
    expect(corrected.json().revision).toBe(3);
    expect(corrected.json().admin_corrected_by).toBeTruthy();
    const locked = await app.inject({ method: "PATCH", url: `${base}/expenses/${expenseId}`, headers: { ...auth(first.token), "if-match": "3" }, payload: { amount: 30 } });
    expect(locked.statusCode).toBe(409);
    expect(locked.json().error.code).toBe("admin_corrected");
    expect((await app.inject({ method: "GET", url: `/v1/organizations/${uuid()}/records/vehicles/${vehicleId}/expenses`, headers: auth(first.token) })).statusCode).toBe(403);
    expect((await app.inject({ method: "POST", url: `${base}/vehicles/${vehicleId}/plan-items`, headers: auth(first.token), payload: { next_due_on: "2027-01-01", next_due_mileage: 15000, id: uuid(), name: "Oil", interval_days: 90 } })).statusCode).toBe(403);
    expect((await app.inject({ method: "POST", url: `${base}/vehicles/${vehicleId}/plan-items`, headers: auth(fleetToken), payload: { next_due_on: "2027-01-01", next_due_mileage: 15000, id: uuid(), name: "Oil", interval_days: 90 } })).statusCode).toBe(201);
    const readingId = uuid();
    const readingUpload = await app.inject({ method: "POST", url: `/v1/organizations/${orgId}/sync/push`, headers: auth(first.token), payload: {
      operations: [{ operation_id: uuid(), entity_type: "service_record", entity_id: readingId, vehicle_id: vehicleId, op: "upsert", expected_revision: null,
        payload: { is_reading: true, serviced_on: "2026-10-18", odometer: 34000, total_cost: 0, items: [] } }],
    } });
    expect(readingUpload.json().results[0], readingUpload.body).toMatchObject({ status: "applied" });
    const snapshot = await app.inject({ method: "GET", url: `/v1/organizations/${orgId}/sync/changes?cursor=`, headers: auth(first.token) });
    expect(snapshot.statusCode).toBe(200);
    expect(snapshot.json().assigned_vehicle_ids).toEqual([vehicleId]);
    expect(snapshot.json().changes.some((c: { entity_id: string }) => c.entity_id === expenseId)).toBe(true);
    expect(snapshot.json().changes).toContainEqual(expect.objectContaining({ entity_type: "service_record", entity_id: readingId,
      payload: expect.objectContaining({ is_reading: true, odometer: 34000, items: [] }),
    }));
    expect(snapshot.json().changes).toContainEqual(expect.objectContaining({ entity_type: "vehicle", entity_id: vehicleId,
      payload: expect.objectContaining({ mileage: 34000 }),
    }));
    expect(snapshot.json().changes).not.toContainEqual(expect.objectContaining({ entity_type: "expense", entity_id: readingId }));
    const mediaId = uuid();
    const boundary = "document-boundary";
    const bytes = `--${boundary}\r\nContent-Disposition: form-data; name="id"\r\n\r\n${mediaId}\r\n--${boundary}\r\nContent-Disposition: form-data; name="purpose"\r\n\r\ndocument\r\n--${boundary}\r\nContent-Disposition: form-data; name="vehicle_id"\r\n\r\n${vehicleId}\r\n--${boundary}\r\nContent-Disposition: form-data; name="file"; filename="receipt.pdf"\r\nContent-Type: application/pdf\r\n\r\n%PDF-1.7\r\n--${boundary}--\r\n`;
    const uploaded = await app.inject({ method: "POST", url: "/v1/media", headers: { ...auth(first.token), "content-type": `multipart/form-data; boundary=${boundary}` }, payload: bytes });
    expect(uploaded.statusCode).toBe(201);
    const document = await app.inject({ method: "POST", url: `${base}/vehicles/${vehicleId}/documents`, headers: auth(first.token),
      payload: { id: uuid(), name: "Registration", category: "other", media_id: mediaId } });
    expect(document.statusCode).toBe(201);
    expect((await app.inject({ method: "GET", url: `/v1/organizations/${orgId}/media/${mediaId}/content`, headers: auth(second.token) })).statusCode).toBe(200);
    const signedUrl = new URL(uploaded.json().download_url);
    expect((await app.inject({ method: "GET", url: signedUrl.pathname + signedUrl.search })).statusCode).toBe(403);
    const offline = { operation_id: uuid(), entity_type: "expense", entity_id: uuid(), vehicle_id: vehicleId, op: "upsert", expected_revision: null,
      payload: { category: "parking", amount: 8, incurred_on: "2026-10-18" } };
    const assignments = await app.inject({ method: "GET", url: `/v1/organizations/${orgId}/assignments`, headers: auth(fleetToken) });
    const assignment = assignments.json().items.find((a: { driver_id: string }) => a.driver_id === first.driverId);
    await app.inject({ method: "DELETE", url: `/v1/organizations/${orgId}/assignments/${assignment.id}`, headers: auth(fleetToken) });
    const otherExpenseId = uuid();
    await app.inject({ method: "POST", url: `${base}/vehicles/${vehicleId}/expenses`, headers: auth(second.token),
      payload: { id: otherExpenseId, category: "tolls", amount: 4, incurred_on: "2026-10-18" } });
    const forbiddenReview = await app.inject({ method: "POST", url: `/v1/organizations/${orgId}/sync/push`, headers: auth(first.token),
      payload: { operations: [{ ...offline, operation_id: uuid(), entity_id: otherExpenseId, expected_revision: 1 }] } });
    expect(forbiddenReview.json().results[0].status).toBe("rejected");
    expect(forbiddenReview.json().results[0].error.error.code).toBe("insufficient_permission");
    const upload = await app.inject({ method: "POST", url: `/v1/organizations/${orgId}/sync/push`, headers: auth(first.token), payload: { operations: [offline] } });
    expect(upload.statusCode).toBe(200);
    expect(upload.json().results[0].status).toBe("review");
    const repeated = await app.inject({ method: "POST", url: `/v1/organizations/${orgId}/sync/push`, headers: auth(first.token), payload: { operations: [offline] } });
    expect(repeated.json().results[0].status).toBe("review");
    const beforeReview = await app.inject({ method: "GET", url: `${base}/vehicles/${vehicleId}/expenses`, headers: auth(second.token) });
    expect(beforeReview.json().items).toHaveLength(2);
    const accepted = await app.inject({ method: "POST", url: `/v1/organizations/${orgId}/reviews/${offline.operation_id}/decision`, headers: auth(fleetToken), payload: { decision: "accept", expected_revision: null } });
    expect(accepted.statusCode).toBe(200);
    expect(accepted.json().status).toBe("accepted");
    const afterReview = await app.inject({ method: "GET", url: `${base}/vehicles/${vehicleId}/expenses`, headers: auth(second.token) });
    expect(afterReview.json().items).toHaveLength(3);
    expect(afterReview.json().items.find((e: { id: string }) => e.id === offline.entity_id).created_by).toBe(first.driverId);
    const total = await app.inject({ method: "GET", url: `/v1/organizations/${orgId}/analytics/vehicle/${vehicleId}`, headers: auth(fleetToken) });
    expect(total.statusCode).toBe(200);
    expect(total.json().tco).toBe(30); // Includes tolls and parking, once each.

    const revoked = await app.inject({ method: "GET", url: `/v1/organizations/${orgId}/sync/changes?cursor=${snapshot.json().cursor}`, headers: auth(first.token) });
    expect(revoked.json().assigned_vehicle_ids).toEqual([]);
    expect((await app.inject({ method: "GET", url: `/v1/organizations/${orgId}/media/${mediaId}/content`, headers: auth(first.token) })).statusCode).toBe(404);
    expect((await app.inject({ method: "GET", url: "/v1/sync/changes?cursor=", headers: auth(first.token) })).statusCode).toBe(403);

    expect(revoked.json().changes.every((change: { entity_type: string }) => change.entity_type === "fuel_type")).toBe(true);
    await app.close();
  });

  it("supports shared vehicles and multiple vehicles per driver without duplicate active links", async () => {
    const { app, client, orgId, fleetToken } = await setupFleet("shared-assignments");
    const first = await provisionDriver(app, orgId, fleetToken, "first-driver");
    const second = await provisionDriver(app, orgId, fleetToken, "second-driver");
    const vehicleIds = [uuid(), uuid()];
    for (const id of vehicleIds) {
      const vehicle = await app.inject({
        method: "POST", url: `/v1/organizations/${orgId}/vehicles`, headers: auth(fleetToken),
        payload: { id, name: "Pool car", make: "Toyota", model: "Camry", year: 2022,
          license_plate: id.slice(0, 8), vin: id.replaceAll("-", "").slice(0, 17), fuel_type: "petrol", mileage: 100, lifecycle_template: "taxi_fleet" },
      });
      expect(vehicle.statusCode).toBe(201);
    }
    const assign = (vehicleId: string, driverId: string) => app.inject({
      method: "POST", url: `/v1/organizations/${orgId}/assignments`, headers: auth(fleetToken),
      payload: { vehicle_id: vehicleId, driver_id: driverId },
    });
    const original = await assign(vehicleIds[0], first.driverId);
    expect(original.statusCode).toBe(201);
    expect((await assign(vehicleIds[1], first.driverId)).statusCode).toBe(201);
    expect((await assign(vehicleIds[0], second.driverId)).statusCode).toBe(201);
    const duplicate = await assign(vehicleIds[0], first.driverId);
    expect(duplicate.statusCode).toBe(409);
    expect(duplicate.json().error.code).toBe("assignment_already_active");
    const unassigned = await app.inject({
      method: "DELETE", url: `/v1/organizations/${orgId}/assignments/${original.json().id}`,
      headers: auth(fleetToken),
    });
    expect(unassigned.statusCode).toBe(200);
    expect((await assign(vehicleIds[0], first.driverId)).statusCode).toBe(201);
    // Replay the startup migrations with multiple active links already present.
    const { applyInitSql } = await import("../src/db/migrate.js");
    await applyInitSql(client);
    const list = await app.inject({ method: "GET", url: `/v1/organizations/${orgId}/assignments`, headers: auth(fleetToken) });
    expect(list.statusCode).toBe(200);
    expect(list.json().items.filter((a: { status: string; driver_id: string }) => a.status === "active" && a.driver_id === first.driverId)).toHaveLength(2);
    await app.close();
  });

  it("lets a driver log a do-myself service record and advance a plan item", async () => {
    const { app, orgId, fleetToken } = await setupFleet("driver-sr");
    const { driverId, token: driverToken } = await provisionDriver(app, orgId, fleetToken, "sr-driver");
    const vehicleId = uuid();
    await app.inject({
      method: "POST", url: `/v1/organizations/${orgId}/vehicles`, headers: auth(fleetToken),
      payload: {
        id: vehicleId, name: "SR Taxi", make: "Honda", model: "Civic", year: 2021,
        license_plate: `SRS${vehicleId.slice(0, 4)}`, vin: vehicleId.replaceAll("-", "").slice(0, 17),
        fuel_type: "petrol", mileage: 800, lifecycle_template: "taxi_fleet",
      },
    });
    await app.inject({
      method: "POST", url: `/v1/organizations/${orgId}/assignments`, headers: auth(fleetToken),
      payload: { vehicle_id: vehicleId, driver_id: driverId },
    });
    const planItem = await app.inject({
      method: "POST", url: `/v1/organizations/${orgId}/records/vehicles/${vehicleId}/plan-items`, headers: auth(fleetToken),
      payload: { next_due_on: "2027-01-01", next_due_mileage: 15000, id: uuid(), name: "Oil change", interval_days: 90, interval_distance: 10000 },
    });
    expect(planItem.statusCode).toBe(201);
    const planItemId = planItem.json().id as string;
    const regression = await app.inject({
      method: "POST", url: `/v1/drivers/vehicles/${vehicleId}/service-records`, headers: auth(driverToken),
      payload: { serviced_on: "2026-10-01", odometer_km: 100, total_cost: 50, plan_item_id: planItemId },
    });
    expect(regression.statusCode).toBe(400);
    expect(regression.json().error.code).toBe("odometer_regression");
    const logged = await app.inject({
      method: "POST", url: `/v1/drivers/vehicles/${vehicleId}/service-records`, headers: auth(driverToken),
      payload: { serviced_on: "2026-10-01", odometer_km: 950, total_cost: 75, plan_item_id: planItemId },
    });
    expect(logged.statusCode).toBe(201);
    expect(logged.json().items[0].name).toBe("Oil change");
    expect(logged.json().items[0].plan_item_id).toBe(planItemId);
    const planAfter = await app.inject({ method: "GET", url: `/v1/organizations/${orgId}/vehicles/${vehicleId}/plan-items`, headers: auth(fleetToken) });
    const advanced = planAfter.json().items.find((item: { id: string }) => item.id === planItemId);
    expect(advanced.next_due_mileage).toBe(950 + 10000);
    await app.close();
  });

  it("returns a driver's own service records and fuel logs for the assigned vehicle", async () => {
    const { app, orgId, fleetToken } = await setupFleet("driver-history");
    const { driverId, token: driverToken } = await provisionDriver(app, orgId, fleetToken, "hist-driver");
    const otherDriver = await provisionDriver(app, orgId, fleetToken, "hist-other");
    const vehicleId = uuid();
    await app.inject({
      method: "POST", url: `/v1/organizations/${orgId}/vehicles`, headers: auth(fleetToken),
      payload: {
        id: vehicleId, name: "History Van", make: "Ford", model: "Transit", year: 2022,
        license_plate: `HST${vehicleId.slice(0, 4)}`, vin: vehicleId.replaceAll("-", "").slice(0, 17),
        fuel_type: "petrol", mileage: 400, lifecycle_template: "commercial",
      },
    });
    await app.inject({
      method: "POST", url: `/v1/organizations/${orgId}/assignments`, headers: auth(fleetToken),
      payload: { vehicle_id: vehicleId, driver_id: driverId },
    });
    const logged = await app.inject({
      method: "POST", url: `/v1/drivers/vehicles/${vehicleId}/service-records`, headers: auth(driverToken),
      payload: { serviced_on: "2026-10-05", odometer_km: 600, total_cost: 40, name: "Tire rotation" },
    });
    expect(logged.statusCode).toBe(201);

    const history = await app.inject({ method: "GET", url: `/v1/drivers/vehicles/${vehicleId}/service-records`, headers: auth(driverToken) });
    expect(history.statusCode).toBe(200);
    expect(history.json().items).toHaveLength(1);
    expect(history.json().items[0].items[0].name).toBe("Tire rotation");
    expect(history.json().items[0].serviced_on).toBe("2026-10-05");

    const fuelTypes = await app.inject({ method: "GET", url: "/v1/drivers/fuel-types", headers: auth(driverToken) });
    expect(fuelTypes.statusCode).toBe(200);
    expect(fuelTypes.json().items).toHaveLength(0);
    const fuelType = await app.inject({
      method: "POST", url: "/v1/drivers/fuel-types", headers: auth(driverToken),
      payload: { name: "Diesel", kind: "liquid", unit: "L" },
    });
    expect(fuelType.statusCode).toBe(201);
    const fuelTypeId = fuelType.json().id as string;
    const fuel = await app.inject({
      method: "POST", url: `/v1/organizations/${orgId}/fuel-logs`, headers: auth(driverToken),
      payload: { vehicle_id: vehicleId, fuel_type_id: fuelTypeId, logged_on: "2026-10-06", amount: 40, cost: 60, odometer_km: 620 },
    });
    expect(fuel.statusCode).toBe(201);

    const logs = await app.inject({ method: "GET", url: `/v1/drivers/vehicles/${vehicleId}/fuel-logs`, headers: auth(driverToken) });
    expect(logs.statusCode).toBe(200);
    expect(logs.json().items).toHaveLength(1);
    expect(logs.json().items[0].cost).toBe(60);

    const otherLogs = await app.inject({ method: "GET", url: `/v1/drivers/vehicles/${vehicleId}/fuel-logs`, headers: auth(otherDriver.token) });
    expect(otherLogs.statusCode).toBe(403);
    const otherHistory = await app.inject({ method: "GET", url: `/v1/drivers/vehicles/${vehicleId}/service-records`, headers: auth(otherDriver.token) });
    expect(otherHistory.statusCode).toBe(403);

    const stranger = await signup(app, "hist-stranger");
    const unassignedLogs = await app.inject({ method: "GET", url: `/v1/drivers/vehicles/${vehicleId}/fuel-logs`, headers: auth(stranger.token) });
    expect(unassignedLogs.statusCode).toBe(403);
    const unassignedHistory = await app.inject({ method: "GET", url: `/v1/drivers/vehicles/${vehicleId}/service-records`, headers: auth(stranger.token) });
    expect(unassignedHistory.statusCode).toBe(403);
    await app.close();
  });
});

describe("Per-vehicle reminder setup", () => {
  it("saves explicit targets, edits reminders and rejects duplicate or invalid setup", async () => {
    const { app, client } = await createTestApp();
    try {
      const admin = await adminToken(app);
      const owner = await signup(app, "reminder-manager");
      const created = await app.inject({ method: "POST", url: "/v1/admin/organizations", headers: auth(admin),
        payload: { name: "Reminder Fleet", type: "taxi_fleet", admin_email: owner.email } });
      expect(created.statusCode).toBe(201);
      const orgId = created.json().id;
      await grantTestFleet(app, admin, orgId);
      await app.inject({ method: "PATCH", url: `/v1/admin/organizations/${orgId}/status`, headers: auth(admin), payload: { status: "active" } });
      const login = await app.inject({ method: "POST", url: "/v1/auth/login", payload: { email: owner.email, password: "password1", surface: "fleet" } });
      const headers = auth(login.json().access_token);
      const vehicleId = uuid();
      const vehicle = await app.inject({ method: "POST", url: `/v1/organizations/${orgId}/vehicles`, headers,
        payload: { id: vehicleId, name: "Motorcycle", make: "Honda", model: "Wave", year: 2021,
          license_plate: `SET${vehicleId.slice(0,4)}`, vin: vehicleId.replaceAll("-", "").slice(0,17), fuel_type: "petrol", mileage: 32000, lifecycle_template: "taxi_fleet" } });
      expect(vehicle.statusCode).toBe(201);
      const catalog = await app.inject({ method: "GET", url: `/v1/organizations/${orgId}/maintenance-catalog`, headers });
      expect(catalog.statusCode).toBe(200);
      expect(catalog.json().items).toHaveLength(17);
      expect(catalog.json().items).not.toContainEqual(expect.objectContaining({ catalog_key: "mileage_update" }));
      const catalogUrl = `/v1/organizations/${orgId}/maintenance-catalog`;
      const customCatalog = await app.inject({ method: "POST", url: catalogUrl, headers, payload: { name: "  Hydraulic fluid  " } });
      expect(customCatalog.statusCode).toBe(201);
      expect(customCatalog.json()).toMatchObject({ name: "Hydraulic fluid", source: "org" });
      expect((await app.inject({ method: "GET", url: catalogUrl, headers })).json().items).toContainEqual(customCatalog.json());
      expect((await app.inject({ method: "POST", url: catalogUrl, headers, payload: { name: "   " } })).statusCode).toBe(422);
      expect((await app.inject({ method: "POST", url: catalogUrl, headers: auth(owner.token), payload: { name: "Forbidden" } })).statusCode).toBe(403);
      const otherOwner = await signup(app, "other-catalog-owner");
      const otherOrg = await app.inject({ method: "POST", url: "/v1/admin/organizations", headers: auth(admin),
        payload: { name: "Other Fleet", type: "taxi_fleet", admin_email: otherOwner.email } });
      const otherOrgId = otherOrg.json().id;
      await grantTestFleet(app, admin, otherOrgId);
      await app.inject({ method: "PATCH", url: `/v1/admin/organizations/${otherOrgId}/status`, headers: auth(admin), payload: { status: "active" } });
      const otherLogin = await app.inject({ method: "POST", url: "/v1/auth/login", payload: { email: otherOwner.email, password: "password1", surface: "fleet" } });
      const otherHeaders = auth(otherLogin.json().access_token);
      const otherCatalogUrl = `/v1/organizations/${otherOrgId}/maintenance-catalog`;
      expect((await app.inject({ method: "GET", url: otherCatalogUrl, headers: otherHeaders })).json().items).not.toContainEqual(customCatalog.json());
      expect((await app.inject({ method: "POST", url: catalogUrl, headers: otherHeaders, payload: { name: "Forbidden" } })).statusCode).toBe(403);
      const foreignItem = await app.inject({ method: "POST", url: otherCatalogUrl, headers: otherHeaders, payload: { name: "Other service" } });
      const url = `/v1/organizations/${orgId}/vehicles/${vehicleId}/plan-items`;
      const payload = { id: uuid(), name: "Oil Change", notes: "Use fleet-approved oil", catalog_key: "oil_change", interval_days: null,
        interval_distance: 5000, next_due_on: null, next_due_mileage: 33000, enabled: true };
      expect((await app.inject({ method: "POST", url, headers, payload: { ...payload, id: uuid(), name: "Hydraulic fluid", catalog_key: customCatalog.json().catalog_key } })).statusCode).toBe(201);
      expect((await app.inject({ method: "POST", url, headers, payload: { ...payload, id: uuid(), catalog_key: foreignItem.json().catalog_key } })).statusCode).toBe(422);
      expect((await app.inject({ method: "POST", url, headers, payload: { ...payload, id: uuid(), next_due_on: "2027-01-01" } })).statusCode).toBe(422);
      expect((await app.inject({ method: "POST", url, headers, payload: { ...payload, id: uuid(), interval_distance: null, next_due_on: "2027-01-01", time_count: 1, time_unit: "months" } })).statusCode).toBe(422);
      const saved = await app.inject({ method: "POST", url, headers, payload });
      expect(saved.statusCode).toBe(201);
      expect(saved.json()).toMatchObject({ next_due_mileage: 33000, interval_distance: 5000, notes: "Use fleet-approved oil" });
      expect((await app.inject({ method: "POST", url, headers, payload })).statusCode).toBe(201);
      expect((await app.inject({ method: "POST", url, headers, payload: { ...payload, id: uuid() } })).statusCode).toBe(409);
      expect((await app.inject({ method: "POST", url, headers, payload: { ...payload, id: uuid(), next_due_mileage: null } })).statusCode).toBe(422);
      expect((await app.inject({ method: "POST", url, headers, payload: { ...payload, id: uuid(), interval_distance: -1 } })).statusCode).toBe(422);
      expect((await app.inject({ method: "POST", url, headers: auth(owner.token), payload })).statusCode).toBe(403);
      const updated = await app.inject({ method: "PUT", url, headers, payload: { ...payload, next_due_mileage: 34000, notes: "Updated note" } });
      expect(updated.statusCode).toBe(200);
      expect(updated.json().next_due_mileage).toBe(34000);
      expect(updated.json().notes).toBe("Updated note");
      const baseline = await client.query<{ next_due_mileage: string }>("SELECT next_due_mileage FROM plan_schedule_baselines WHERE plan_item_id=$1", [payload.id]);
      expect(Number(baseline.rows[0].next_due_mileage)).toBe(34000);
      const custom = await app.inject({ method: "POST", url, headers, payload: { ...payload, id: uuid(), name: "Fork oil", catalog_key: null, interval_distance: null } });
      expect(custom.statusCode).toBe(201);
      const changes = await client.query("SELECT * FROM organization_changes WHERE entity_type='plan_item' AND entity_id=$1", [payload.id]);
      expect(changes.rows.length).toBeGreaterThan(0);
    } finally { await app.close(); }
  });
});

describe("Admin-driven account provisioning (no invite emails)", () => {
  it("provisions Org Admin and members with temporary passwords instead of sending emails", async () => {
    const { app } = await createTestApp();
    const platformAdmin = await adminToken(app);

    // Org creation: a temp password is required for a new admin account.
    const newAdminEmail = `provision-admin-${uuid()}@test.local`;
    const missingPassword = await app.inject({
      method: "POST", url: "/v1/admin/organizations", headers: auth(platformAdmin),
      payload: { name: "Provision Fleet", type: "taxi_fleet", admin_email: newAdminEmail },
    });
    expect(missingPassword.statusCode).toBe(400);
    expect(missingPassword.json().error.code).toBe("admin_password_required");

    const created = await app.inject({
      method: "POST", url: "/v1/admin/organizations", headers: auth(platformAdmin),
      payload: { name: "Provision Fleet", type: "taxi_fleet", admin_email: newAdminEmail, admin_password: "TempAdmin123!" },
    });
    expect(created.statusCode).toBe(201);
    expect(created.json().admin_account_created).toBe(true);
    expect(created.json().account_invitation_sent).toBe(false);
    expect(created.json().organization_invitation_sent).toBe(false);
    const org = created.json();

    // Link path: an existing account rejects a supplied password.
    const existingOwner = await signup(app, "provision-owner");
    const linkedWithPassword = await app.inject({
      method: "POST", url: "/v1/admin/organizations", headers: auth(platformAdmin),
      payload: { name: "Second Fleet", type: "taxi_fleet", admin_email: existingOwner.email, admin_password: "TempAdmin123!" },
    });
    expect(linkedWithPassword.statusCode).toBe(400);
    expect(linkedWithPassword.json().error.code).toBe("admin_password_not_allowed");

    await grantTestFleet(app, platformAdmin, org.id);
    await app.inject({
      method: "PATCH", url: `/v1/admin/organizations/${org.id}/status`, headers: auth(platformAdmin),
      payload: { status: "active" },
    });

    // The new Org Admin signs in with the temporary password.
    const adminLogin = await app.inject({
      method: "POST", url: "/v1/auth/login",
      payload: { email: newAdminEmail, password: "TempAdmin123!", surface: "fleet" },
    });
    expect(adminLogin.statusCode).toBe(200);
    expect(adminLogin.json().user.email_verified).toBe(true);
    expect(adminLogin.json().user.must_change_password).toBe(true);
    let adminTokenValue = adminLogin.json().access_token as string;

    // Fleet routes are blocked until the temporary password is changed.
    const beforeChange = await app.inject({
      method: "POST", url: `/v1/organizations/${org.id}/members`, headers: auth(adminTokenValue),
      payload: { email: `blocked-${uuid()}@test.local`, role: "org_mechanic" },
    });
    expect(beforeChange.statusCode).toBe(403);
    expect(beforeChange.json().error.code).toBe("password_change_required");

    const changePassword = await app.inject({
      method: "POST", url: "/v1/auth/change-password", headers: auth(adminTokenValue),
      payload: { current_password: "TempAdmin123!", new_password: "ChangedAdmin456!" },
    });
    expect(changePassword.statusCode).toBe(204);

    const freshAdmin = await app.inject({ method: "POST", url: "/v1/auth/login", payload: { email: newAdminEmail, password: "ChangedAdmin456!", surface: "fleet" } });
    adminTokenValue = freshAdmin.json().access_token;
    // New member without an explicit password: one is generated and returned once.
    const staffEmail = `provision-staff-${uuid()}@test.local`;
    const invite = await app.inject({
      method: "POST", url: `/v1/organizations/${org.id}/members`, headers: auth(adminTokenValue),
      payload: { email: staffEmail, role: "org_manager" },
    });
    expect(invite.statusCode).toBe(201);
    expect(invite.json().account_created).toBe(true);
    const generatedPassword = invite.json().temporary_password as string;
    expect(generatedPassword).toBeTruthy();
    const staffLogin = await app.inject({
      method: "POST", url: "/v1/auth/login",
      payload: { email: staffEmail, password: generatedPassword, surface: "fleet" },
    });
    expect(staffLogin.statusCode).toBe(200);
    expect(staffLogin.json().user.email_verified).toBe(true);
    expect(staffLogin.json().user.must_change_password).toBe(true);

    // New member with an explicit password: the supplied password is used.
    const explicitEmail = `provision-explicit-${uuid()}@test.local`;
    const explicitInvite = await app.inject({
      method: "POST", url: `/v1/organizations/${org.id}/members`, headers: auth(adminTokenValue),
      payload: { email: explicitEmail, role: "org_mechanic", temporary_password: "MemberPass123!" },
    });
    expect(explicitInvite.statusCode).toBe(201);
    expect(explicitInvite.json().account_created).toBe(true);
    expect(explicitInvite.json().temporary_password).toBe("MemberPass123!");
    const explicitLogin = await app.inject({
      method: "POST", url: "/v1/auth/login",
      payload: { email: explicitEmail, password: "MemberPass123!", surface: "fleet" },
    });
    expect(explicitLogin.statusCode).toBe(200);

    // Existing account: linked without a password...
    const existingMember = await signup(app, "provision-existing");
    const link = await app.inject({
      method: "POST", url: `/v1/organizations/${org.id}/members`, headers: auth(adminTokenValue),
      payload: { email: existingMember.email, role: "org_mechanic" },
    });
    expect(link.statusCode).toBe(409);
    expect(link.json().error.code).toBe("personal_account_exists");

    // ...but a supplied password for an existing account is rejected.
    const secondExisting = await signup(app, "provision-existing-2");
    const rejected = await app.inject({
      method: "POST", url: `/v1/organizations/${org.id}/members`, headers: auth(adminTokenValue),
      payload: { email: secondExisting.email, role: "org_mechanic", temporary_password: "MemberPass123!" },
    });
    expect(rejected.statusCode).toBe(409);
    expect(rejected.json().error.code).toBe("personal_account_exists");

    await app.close();
  });
});
