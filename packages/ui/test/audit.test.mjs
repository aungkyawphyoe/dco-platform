import assert from "node:assert/strict";
import test from "node:test";
import { accessLost, actionName, auditCopy, auditQuery, blankFilters, changeValue, itemName, missingVehicle, roleName, sourceName } from "../lib/audit.ts";

test("UTC dates include the full last day even on a leap day", () => {
  const query = new URLSearchParams(auditQuery({ ...blankFilters, from: "2024-02-01", to: "2024-02-29" }));
  assert.equal(query.get("from"), "2024-02-01T00:00:00.000Z");
  assert.equal(query.get("to"), "2024-03-01T00:00:00.000Z");
});

test("paging preserves plate, action and user filters and refresh drops the cursor", () => {
  const filters = { ...blankFilters, search: "  7A-1234  ", username: "a+b", action: "Assigned", source: "Fleet Portal" };
  const cursor = "2026-12-30T09:40:01.000003Z|9007199254740993";
  const query = new URLSearchParams(auditQuery(filters, cursor));
  assert.equal(query.get("cursor"), cursor);
  assert.equal(query.get("username"), "a+b");
  assert.equal(query.get("search"), "7A-1234");
  assert.equal(query.get("source"), "Fleet Portal");
  assert.equal(query.get("action"), "Assigned");
  query.delete("cursor");
  assert.equal(auditQuery(filters), query.toString());
  assert.equal(auditQuery(blankFilters), "");
});

test("authorization failures clear the view but a network error allows a retry", () => {
  for (const status of [401, 403]) {
    assert.equal(accessLost(Object.assign(new Error(), { status })), true);
  }
  assert.equal(accessLost(Object.assign(new Error(), { status: 404 })), false);
  assert.equal(accessLost(new TypeError("Network error")), false);
  assert.equal(accessLost(Object.assign(new Error(), { status: 503 })), false);
});

test("missing historical metadata stays distinct from removed and hidden values", () => {
  assert.equal(sourceName("Unknown", auditCopy), "Not recorded");
  assert.equal(roleName(null, auditCopy), "Not recorded");
  assert.equal(roleName("org_driver", auditCopy), "Driver");
  assert.equal(changeValue(null, "Updated", "after", auditCopy), "Cleared");
  assert.equal(changeValue(null, "Deleted", "after", auditCopy), "N/A");
  assert.equal(changeValue("Hidden", "Updated", "before", auditCopy), "Hidden");
  assert.equal(changeValue("0", "Updated", "after", auditCopy), "0");
});

test("distinguishes a missing historical vehicle from an unrelated item", () => {
  assert.equal(missingVehicle({ source: "Unknown", itemType: "Work order" }, auditCopy), auditCopy.missing);
  assert.equal(missingVehicle({ source: "Admin", itemType: "Organization" }, auditCopy), auditCopy.na);
  assert.equal(itemName({ itemType: "Work order", itemLabel: "Work order 79" }), "Work order 79");
  assert.equal(itemName({ itemType: "Vehicle", itemLabel: "Van 07" }), "Vehicle · Van 07");
  assert.equal(changeValue(null, "Removed", "after", auditCopy), auditCopy.na);
});

test("renders the authenticated workshop source and previously untranslated verbs", () => {
  const copy = { ...auditCopy, workshop: "အလုပ်ရုံ", reopened: "ပြန်ဖွင့်ထားသည်" };
  assert.equal(sourceName("Workshop", copy), copy.workshop);
  assert.equal(roleName("workshop", copy), copy.workshop);
  assert.equal(actionName("Reopened", copy), copy.reopened);
  assert.equal(actionName("Custom action", copy), "Custom action");
});
