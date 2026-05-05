-- Base inventory item (no PostgreSQL inheritance; equipment extends via FK in 04_equipment.sql).
SET DEFINE OFF

CREATE TABLE item (
  item_id     RAW(16) DEFAULT SYS_GUID() NOT NULL,
  sku         VARCHAR2(255) NOT NULL,
  name        VARCHAR2(4000) NOT NULL,
  description VARCHAR2(4000),
  category_id NUMBER REFERENCES category (category_id),
  unit_id     NUMBER REFERENCES unit (unit_id),
  reorder_qty NUMBER(38,0),
  created_at  TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
  updated_at  TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
  CONSTRAINT item_pk PRIMARY KEY (item_id),
  CONSTRAINT item_sku_uk UNIQUE (sku),
  CONSTRAINT item_reorder_qty_ck CHECK (reorder_qty IS NULL OR reorder_qty >= 0)
);
