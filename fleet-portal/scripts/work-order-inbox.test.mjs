import assert from "node:assert/strict";
import test from "node:test";
import { inboxFilters, inboxHref, inboxQuery } from "../src/lib/work-order-inbox.ts";

const id = "4b276a8b-d6dc-4c47-8854-b9c475170f28";

test("opening and closing an incident preserves history state and page", () => {
  const list = new URLSearchParams("view=history&page=3&q=rear+door&vehicle=van");
  const address = inboxHref(list, { incident: id });
  const detail = new URL(address, "https://fleet.example").searchParams;
  const filters = inboxFilters(detail, "");
  assert.equal(filters.incidentId, id);
  assert.equal(inboxQuery(filters), "view=history&page=3&vehicle_id=van&q=rear+door");
  assert.equal(inboxHref(detail, { incident: null }), "/work-orders?" + list);
  assert.equal(inboxHref(list, { view: "all" }), "/work-orders?q=rear+door&vehicle=van");
});

test("legacy order anchors request the repair directly, even outside the current page", () => {
  const list = new URLSearchParams("view=incidents&vehicle=van&page=5&q=rear+door");
  assert.equal(inboxQuery(inboxFilters(list, "#order-" + id)),
    "view=repairs&page=1&vehicle_id=van&order_id=" + id);
  assert.equal(inboxFilters(list, "#order-unknown").orderId, null);
  assert.equal(inboxHref(list, { q: "" }), "/work-orders?view=incidents&vehicle=van");
});
