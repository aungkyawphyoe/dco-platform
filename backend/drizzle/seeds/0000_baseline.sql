INSERT INTO plans (id, name, vehicle_limit, sharing_limit, storage_bytes, ai_tier, price_monthly_mmk, price_annual_mmk, stripe_price_id, local_gateway_plan_id, price_monthly_usd, price_annual_usd, price_version) VALUES
  ('free', 'Free', 1, 1, 52428800, 'base', 0, 0, NULL, NULL, 0.00, 0.00, 1),
  ('lite', 'Lite', 3, 3, 157286400, 'higher', 3000, 30000, NULL, NULL, 1.00, 10.00, 1),
  ('standard', 'Standard', 10, NULL, 524288000, 'highest', 9000, 90000, NULL, NULL, 2.99, 29.99, 1),
  ('fleet', 'Fleet/Pro', NULL, NULL, 5368709120, 'unlimited', 70000, 700000, NULL, NULL, 14.99, 149.99, 1);

INSERT INTO maintenance_catalog (id, catalog_key, name, interval_days, interval_distance, fuel_types, sort_order, enabled, vehicle_class, lifecycle_template, org_id) VALUES
  ('e1000000-0000-0000-0000-000000000001', 'air_conditioning', 'Air Conditioning', NULL, NULL, '{petrol,electric,hybrid_plugin}', 1, true, 'car', NULL, NULL),
  ('e1000000-0000-0000-0000-000000000002', 'air_filter', 'Air Filter', NULL, NULL, '{petrol,electric,hybrid_plugin}', 2, true, 'car', NULL, NULL),
  ('e1000000-0000-0000-0000-000000000003', 'battery', 'Battery', NULL, NULL, '{petrol,electric,hybrid_plugin}', 3, true, 'car', NULL, NULL),
  ('e1000000-0000-0000-0000-000000000004', 'belts', 'Belts', NULL, NULL, '{petrol,electric,hybrid_plugin}', 4, true, 'car', NULL, NULL),
  ('e1000000-0000-0000-0000-000000000005', 'brake_fluid', 'Brake Fluid', NULL, NULL, '{petrol,electric,hybrid_plugin}', 5, true, 'car', NULL, NULL),
  ('e1000000-0000-0000-0000-000000000006', 'brake_pads', 'Brake Pads', NULL, NULL, '{petrol,electric,hybrid_plugin}', 6, true, 'car', NULL, NULL),
  ('e1000000-0000-0000-0000-000000000007', 'car_wash', 'Car Wash', NULL, NULL, '{petrol,electric,hybrid_plugin}', 7, true, 'car', NULL, NULL),
  ('e1000000-0000-0000-0000-000000000008', 'fuel_filter', 'Fuel Filter', NULL, NULL, '{petrol,electric,hybrid_plugin}', 8, true, 'car', NULL, NULL),
  ('e1000000-0000-0000-0000-000000000009', 'lights', 'Lights', NULL, NULL, '{petrol,electric,hybrid_plugin}', 9, true, 'car', NULL, NULL),
  ('e1000000-0000-0000-0000-000000000011', 'new_tires', 'New Tires', NULL, NULL, '{petrol,electric,hybrid_plugin}', 11, true, 'car', NULL, NULL),
  ('e1000000-0000-0000-0000-000000000012', 'oil_change', 'Oil Change', NULL, NULL, '{petrol,electric,hybrid_plugin}', 12, true, 'car', NULL, NULL),
  ('e1000000-0000-0000-0000-000000000013', 'oil_filter', 'Oil Filter', NULL, NULL, '{petrol,electric,hybrid_plugin}', 13, true, 'car', NULL, NULL),
  ('e1000000-0000-0000-0000-000000000014', 'schedule_maintenance', 'Schedule Maintenance', NULL, NULL, '{petrol,electric,hybrid_plugin}', 14, true, 'car', NULL, NULL),
  ('e1000000-0000-0000-0000-000000000015', 'suspension_shock_absorbers', 'Suspension/Shock Absorbers', NULL, NULL, '{petrol,electric,hybrid_plugin}', 15, true, 'car', NULL, NULL),
  ('e1000000-0000-0000-0000-000000000016', 'tires_alignment_balancing', 'Tires - Alignment/Balancing', NULL, NULL, '{petrol,electric,hybrid_plugin}', 16, true, 'car', NULL, NULL),
  ('e1000000-0000-0000-0000-000000000017', 'tires_pressure', 'Tires - Pressure', NULL, NULL, '{petrol,electric,hybrid_plugin}', 17, true, 'car', NULL, NULL),
  ('e1000000-0000-0000-0000-000000000018', 'tire_rotation', 'Tire - Rotation', NULL, NULL, '{petrol,electric,hybrid_plugin}', 18, true, 'car', NULL, NULL);

INSERT INTO operational_currency_control (singleton, enabled) VALUES
  (true, false);
