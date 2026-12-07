CREATE INDEX IF NOT EXISTS change_log_plan_item_delete_idx
  ON change_log (user_id, entity_id)
  WHERE entity_type = 'plan_item' AND op = 'delete';
