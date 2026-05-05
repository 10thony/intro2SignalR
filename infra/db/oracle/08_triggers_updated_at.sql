-- PostgreSQL plpgsql trigger -> Oracle PL/SQL BEFORE UPDATE (no RETURN NEW; assign :NEW).
SET DEFINE OFF

CREATE OR REPLACE PACKAGE inv_audit_pkg AS
  FUNCTION current_ts RETURN TIMESTAMP WITH TIME ZONE;
END inv_audit_pkg;
/

CREATE OR REPLACE PACKAGE BODY inv_audit_pkg AS
  FUNCTION current_ts RETURN TIMESTAMP WITH TIME ZONE IS
  BEGIN
    RETURN SYSTIMESTAMP;
  END;
END inv_audit_pkg;
/

CREATE OR REPLACE TRIGGER trg_inv_user_updated
  BEFORE UPDATE ON inv_user
  FOR EACH ROW
BEGIN
  :NEW.updated_at := inv_audit_pkg.current_ts;
END;
/

CREATE OR REPLACE TRIGGER trg_item_updated
  BEFORE UPDATE ON item
  FOR EACH ROW
BEGIN
  :NEW.updated_at := inv_audit_pkg.current_ts;
END;
/
