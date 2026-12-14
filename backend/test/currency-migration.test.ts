import { PGlite } from '@electric-sql/pglite';
import { describe, expect, it } from 'vitest';
import { applyInitSql } from '../src/db/migrate.js';

const ids = Array.from({ length: 10 }, () => crypto.randomUUID());
const [owner, buyer, vehicle, org, service, link, nextOrg, expense] = ids;

async function fixture() {
  const db = new PGlite();
  await applyInitSql(db);
  await db.exec(`
    INSERT INTO users(id,username,email) VALUES ('${owner}','owner','owner@example.test'), ('${buyer}','buyer','buyer@example.test');
    INSERT INTO vehicles(id,user_id,name,make,model,year,license_plate,fuel_type,mileage,purchase_price)
      VALUES ('${vehicle}','${owner}','Car','Toyota','Vios',2020,'ABC','petrol',0,123456.75);
    INSERT INTO organizations(id,name,type,admin_user_id,created_by)
      VALUES ('${org}','Fleet','taxi_fleet','${owner}','${owner}');
    INSERT INTO organization_vehicles(id,org_id,vehicle_id,lifecycle_template,status,added_by)
      VALUES ('${link}','${org}','${vehicle}','commercial','active','${owner}');
    INSERT INTO service_records(id,vehicle_id,serviced_on,odometer,total_cost,created_by)
      VALUES ('${service}','${vehicle}','2026-10-01',100,50000.25,'${owner}');
  `);
  return db;
}

describe('operational currency migration', () => {
  it('does not reset choices or select currency for a newly provisioned fleet on reboot', async () => {
    const db = await fixture();
    try {
      await db.exec(`UPDATE organizations SET currency='THB' WHERE id='${org}';
        UPDATE users SET currency='CNY' WHERE id='${owner}';
        INSERT INTO organizations(id,name,type,admin_user_id,created_by)
        VALUES ('${nextOrg}','New Fleet','taxi_fleet','${buyer}','${owner}');`);
      await applyInitSql(db);
      expect((await db.query(`SELECT currency FROM organizations WHERE id='${org}'`)).rows).toEqual([{ currency: 'THB' }]);
      expect((await db.query(`SELECT currency FROM organizations WHERE id='${nextOrg}'`)).rows).toEqual([{ currency: null }]);
      expect((await db.query(`SELECT currency FROM users WHERE id='${owner}'`)).rows).toEqual([{ currency: 'CNY' }]);
    } finally { await db.close(); }
  });

  it('blocks currency activation while a review is unresolved', async () => {
    const db = await fixture();
    try {
      await db.exec(`INSERT INTO currency_migration_reviews(scope_type,scope_id,reason)
        VALUES ('personal','${owner}','unresolved')`);
      await expect(db.exec('UPDATE operational_currency_control SET enabled=true')).rejects.toThrow('currency_migration_review_required');
      await db.exec('UPDATE currency_migration_reviews SET resolved_at=now(); UPDATE operational_currency_control SET enabled=true');
    } finally { await db.close(); }
  });

  it('derived accounting inherits source currency through create and historical corrections', async () => {
    const db = await fixture();
    try {
      await db.exec(`INSERT INTO service_records(id,vehicle_id,serviced_on,odometer,total_cost,created_by,currency)
        VALUES ('${expense}','${vehicle}','2026-10-02',100,12.50,'${owner}','USD');`);
      expect((await db.query(`SELECT currency,amount::text FROM expenses WHERE source_id='${expense}'`)).rows).toEqual([{ currency: 'USD', amount: '12.50' }]);
      await expect(db.exec(`UPDATE expenses SET source_id='${expense}' WHERE id='${service}'`)).rejects.toThrow('expenses_source_unique');
      await db.exec(`UPDATE service_records SET currency='CNY' WHERE id='${expense}'`);
      expect((await db.query(`SELECT currency FROM expenses WHERE source_id='${expense}'`)).rows).toEqual([{currency:'CNY'}]);
      await db.exec(`UPDATE organizations SET currency='THB' WHERE id='${org}';
        UPDATE service_records SET total_cost=11.25 WHERE id='${expense}';`);
      expect((await db.query(`SELECT currency,amount::text FROM expenses WHERE source_id='${expense}'`)).rows).toEqual([{ currency: 'CNY', amount: '11.25' }]);
      await applyInitSql(db);
      await db.exec(`UPDATE service_records SET total_cost=10.25 WHERE id='${expense}';`);
      expect((await db.query(`SELECT currency,amount::text FROM expenses WHERE source_id='${expense}'`)).rows).toEqual([{ currency: 'CNY', amount: '10.25' }]);
    } finally { await db.close(); }
  });
});
