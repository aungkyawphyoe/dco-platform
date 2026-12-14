import { PGlite } from "@electric-sql/pglite";
import { expect, it } from "vitest";
import { applyInitSql } from "../src/db/migrate.js";

const names = [
  "Air Conditioning", "Air Filter", "Battery", "Belts", "Brake Fluid", "Brake Pads",
  "Car Wash", "Fuel Filter", "Lights", "New Tires", "Oil Change",
  "Oil Filter", "Schedule Maintenance", "Suspension/Shock Absorbers",
  "Tires - Alignment/Balancing", "Tires - Pressure", "Tire - Rotation",
];

it("seeds maintenance once and preserves edits and reminders on restart", async () => {
  const client = new PGlite();
  try {
    await applyInitSql(client);
    await client.exec(`
      INSERT INTO users(id,email,password_hash,username) VALUES ('10000000-0000-0000-0000-000000000001','reset@test.local','test','reset_test');
      INSERT INTO vehicles(id,user_id,name,make,model,year,license_plate,fuel_type,mileage)
        VALUES ('20000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000001','Daily','Honda','Fit',2020,'RESET','petrol',10000);
    `);
    const catalog = await client.query<{ name: string; interval_days: number | null; interval_distance: string | null }>(
      "SELECT name, interval_days, interval_distance FROM maintenance_catalog ORDER BY sort_order",
    );
    expect(catalog.rows.map((row) => row.name)).toEqual(names);
    expect(catalog.rows.every((row) => row.interval_days === null && row.interval_distance === null)).toBe(true);
    await client.exec(`
      INSERT INTO plan_items(id,vehicle_id,name,next_due_mileage) VALUES ('30000000-0000-0000-0000-000000000002','20000000-0000-0000-0000-000000000001','New reminder',15000);
      UPDATE maintenance_catalog SET name='Custom oil label' WHERE catalog_key='oil_change';
      DELETE FROM maintenance_catalog WHERE catalog_key='battery';
    `);
    await applyInitSql(client);
    expect((await client.query("SELECT * FROM plan_items")).rows).toHaveLength(1);
    expect((await client.query<{ name: string }>("SELECT name FROM maintenance_catalog ORDER BY sort_order")).rows)
      .toEqual(names.filter((name) => name !== "Battery")
        .map((name) => ({ name: name === "Oil Change" ? "Custom oil label" : name })));
    expect((await client.query("SELECT name FROM maintenance_catalog WHERE catalog_key='oil_change'")).rows)
      .toEqual([{ name: "Custom oil label" }]);
  } finally {
    await client.close();
  }
});
