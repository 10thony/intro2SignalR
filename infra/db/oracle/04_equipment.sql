-- Equipment is a specialization of item: one row per equipment item, PK/FK = item_id (replaces INHERITS (inv.item)).
SET DEFINE OFF

CREATE TABLE equipment (
  item_id       RAW(16) NOT NULL,
  serial_no     VARCHAR2(255) NOT NULL,
  model         VARCHAR2(4000),
  manufacturer  VARCHAR2(4000),
  purchase_date DATE,
  warranty_exp  DATE,
  location      VARCHAR2(4000),
  status_id     NUMBER REFERENCES equipment_status (status_id),
  assigned_to   RAW(16) REFERENCES inv_user (user_id),
  CONSTRAINT equipment_pk PRIMARY KEY (item_id),
  CONSTRAINT equipment_item_fk FOREIGN KEY (item_id) REFERENCES item (item_id) ON DELETE CASCADE,
  CONSTRAINT equipment_serial_no_uk UNIQUE (serial_no)
);
