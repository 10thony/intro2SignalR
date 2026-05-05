-- Minimal DML + assertions after schema install (run as INV).
SET DEFINE OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

INSERT INTO role (name) VALUES ('admin');
INSERT INTO unit (name) VALUES ('ea');
INSERT INTO category (name) VALUES ('misc');
INSERT INTO equipment_status (name) VALUES ('ok');
INSERT INTO equipment_log_type (name) VALUES ('note');

INSERT INTO inv_user (username, email, password_hash, role_id)
VALUES ('alice', 'alice@example.com', 'hash', 1);

DECLARE
  v_item_id      RAW(16);
  v_user_before  TIMESTAMP WITH TIME ZONE;
  v_user_after   TIMESTAMP WITH TIME ZONE;
  v_item_before  TIMESTAMP WITH TIME ZONE;
  v_item_after   TIMESTAMP WITH TIME ZONE;
BEGIN
  INSERT INTO item (sku, name, category_id, unit_id, reorder_qty)
  VALUES ('SKU-SMOKE', 'Smoke item', 1, 1, 0)
  RETURNING item_id INTO v_item_id;

  INSERT INTO equipment (item_id, serial_no, model, status_id)
  VALUES (v_item_id, 'SN-SMOKE-1', 'M1', 1);

  INSERT INTO equipment_log (equipment_id, log_type_id, log_note, logged_by)
  VALUES (v_item_id, 1, 'boot check', (SELECT user_id FROM inv_user WHERE UPPER(username) = 'ALICE'));

  INSERT INTO activity_log (user_id, entity_type, entity_id, action, payload, ip_address)
  VALUES (
    (SELECT user_id FROM inv_user WHERE UPPER(username) = 'ALICE'),
    'equipment',
    v_item_id,
    'smoke_test',
    JSON_OBJECT('source' VALUE 'infra/db/oracle/09_smoke_verify.sql'),
    '203.0.113.10'
  );

  SELECT updated_at INTO v_user_before FROM inv_user WHERE UPPER(username) = 'ALICE';
  UPDATE inv_user SET full_name = 'Alice Updated' WHERE UPPER(username) = 'ALICE';
  SELECT updated_at INTO v_user_after FROM inv_user WHERE UPPER(username) = 'ALICE';

  IF v_user_after < v_user_before THEN
    RAISE_APPLICATION_ERROR(-20001, 'expected inv_user.updated_at not to move backwards after UPDATE');
  END IF;

  SELECT updated_at INTO v_item_before FROM item WHERE item_id = v_item_id;
  UPDATE item SET description = 'updated' WHERE item_id = v_item_id;
  SELECT updated_at INTO v_item_after FROM item WHERE item_id = v_item_id;

  IF v_item_after < v_item_before THEN
    RAISE_APPLICATION_ERROR(-20002, 'expected item.updated_at not to move backwards after UPDATE');
  END IF;
END;
/

ROLLBACK;
