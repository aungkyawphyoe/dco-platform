ALTER TABLE document_links
  ADD COLUMN expense_id uuid REFERENCES expenses(id) ON DELETE CASCADE,
  DROP CONSTRAINT document_links_check,
  ADD CONSTRAINT document_links_check
    CHECK (num_nonnulls(service_record_id, fuel_log_id, expense_id) = 1);

CREATE UNIQUE INDEX document_links_expense_unique ON document_links(expense_id)
  WHERE expense_id IS NOT NULL;

DROP TRIGGER capture_audit ON document_links;
CREATE TRIGGER capture_audit AFTER INSERT OR UPDATE OR DELETE ON document_links
  FOR EACH ROW EXECUTE FUNCTION capture_audit_event(
    'Document link', 'document_id service_record_id fuel_log_id expense_id'
  );
