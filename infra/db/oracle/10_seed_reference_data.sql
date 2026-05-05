-- Idempotent reference + sample data for local development (run as INV).
SET DEFINE OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

-- Roles
INSERT INTO role (name) SELECT 'admin' FROM dual WHERE NOT EXISTS (SELECT 1 FROM role WHERE UPPER(name) = 'ADMIN');
INSERT INTO role (name) SELECT 'viewer' FROM dual WHERE NOT EXISTS (SELECT 1 FROM role WHERE UPPER(name) = 'VIEWER');
INSERT INTO role (name) SELECT 'operator' FROM dual WHERE NOT EXISTS (SELECT 1 FROM role WHERE UPPER(name) = 'OPERATOR');

-- Units
INSERT INTO unit (name) SELECT 'Each' FROM dual WHERE NOT EXISTS (SELECT 1 FROM unit WHERE UPPER(name) = 'EACH');
INSERT INTO unit (name) SELECT 'Box' FROM dual WHERE NOT EXISTS (SELECT 1 FROM unit WHERE UPPER(name) = 'BOX');
INSERT INTO unit (name) SELECT 'Pallet' FROM dual WHERE NOT EXISTS (SELECT 1 FROM unit WHERE UPPER(name) = 'PALLET');

-- Categories
INSERT INTO category (name) SELECT 'General' FROM dual WHERE NOT EXISTS (SELECT 1 FROM category WHERE UPPER(name) = 'GENERAL');
INSERT INTO category (name) SELECT 'IT Hardware' FROM dual WHERE NOT EXISTS (SELECT 1 FROM category WHERE UPPER(name) = 'IT HARDWARE');
INSERT INTO category (name) SELECT 'Consumables' FROM dual WHERE NOT EXISTS (SELECT 1 FROM category WHERE UPPER(name) = 'CONSUMABLES');

-- Equipment status
INSERT INTO equipment_status (name) SELECT 'In stock' FROM dual WHERE NOT EXISTS (SELECT 1 FROM equipment_status WHERE UPPER(name) = 'IN STOCK');
INSERT INTO equipment_status (name) SELECT 'In repair' FROM dual WHERE NOT EXISTS (SELECT 1 FROM equipment_status WHERE UPPER(name) = 'IN REPAIR');
INSERT INTO equipment_status (name) SELECT 'Retired' FROM dual WHERE NOT EXISTS (SELECT 1 FROM equipment_status WHERE UPPER(name) = 'RETIRED');

-- Equipment log types
INSERT INTO equipment_log_type (name) SELECT 'Inspection' FROM dual WHERE NOT EXISTS (SELECT 1 FROM equipment_log_type WHERE UPPER(name) = 'INSPECTION');
INSERT INTO equipment_log_type (name) SELECT 'Repair' FROM dual WHERE NOT EXISTS (SELECT 1 FROM equipment_log_type WHERE UPPER(name) = 'REPAIR');
INSERT INTO equipment_log_type (name) SELECT 'Transfer' FROM dual WHERE NOT EXISTS (SELECT 1 FROM equipment_log_type WHERE UPPER(name) = 'TRANSFER');
INSERT INTO equipment_log_type (name) SELECT 'Note' FROM dual WHERE NOT EXISTS (SELECT 1 FROM equipment_log_type WHERE UPPER(name) = 'NOTE');

-- Demo application user (placeholder password hash — replace in real apps)
INSERT INTO inv_user (username, email, password_hash, role_id, full_name)
SELECT
  'demo',
  'demo@localhost',
  'seed-not-a-real-password-hash',
  (SELECT role_id FROM role WHERE UPPER(name) = 'ADMIN' FETCH FIRST 1 ROW ONLY),
  'Demo user'
FROM dual
WHERE NOT EXISTS (SELECT 1 FROM inv_user WHERE UPPER(username) = 'DEMO');

-- One sample item + equipment row (skipped if SKU already present)
DECLARE
  v_item_id RAW(16);
  v_cnt     NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_cnt FROM item WHERE sku = 'SEED-DEMO-001';
  IF v_cnt = 0 THEN
    INSERT INTO item (sku, name, description, category_id, unit_id, reorder_qty)
    VALUES (
      'SEED-DEMO-001',
      'Demo widget',
      'Seed data for local development',
      (SELECT category_id FROM category WHERE UPPER(name) = 'GENERAL' FETCH FIRST 1 ROW ONLY),
      (SELECT unit_id FROM unit WHERE UPPER(name) = 'EACH' FETCH FIRST 1 ROW ONLY),
      5
    )
    RETURNING item_id INTO v_item_id;

    INSERT INTO equipment (item_id, serial_no, model, manufacturer, status_id)
    VALUES (
      v_item_id,
      'SEED-SN-DEMO-001',
      'DW-100',
      'Acme',
      (SELECT status_id FROM equipment_status WHERE UPPER(name) = 'IN STOCK' FETCH FIRST 1 ROW ONLY)
    );

    INSERT INTO equipment_log (equipment_id, log_type_id, log_note, logged_by)
    VALUES (
      v_item_id,
      (SELECT log_type_id FROM equipment_log_type WHERE UPPER(name) = 'NOTE' FETCH FIRST 1 ROW ONLY),
      'Initial seed entry',
      (SELECT user_id FROM inv_user WHERE UPPER(username) = 'DEMO' FETCH FIRST 1 ROW ONLY)
    );

    INSERT INTO activity_log (user_id, entity_type, entity_id, action, payload, ip_address)
    VALUES (
      (SELECT user_id FROM inv_user WHERE UPPER(username) = 'DEMO' FETCH FIRST 1 ROW ONLY),
      'equipment',
      v_item_id,
      'seed',
      JSON_OBJECT('source' VALUE '10_seed_reference_data.sql'),
      '127.0.0.1'
    );
  END IF;
END;
/

COMMIT;
