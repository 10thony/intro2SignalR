SET DEFINE OFF

CREATE TABLE equipment_log (
  log_id       NUMBER GENERATED ALWAYS AS IDENTITY NOT NULL,
  equipment_id RAW(16) NOT NULL,
  log_type_id  NUMBER REFERENCES equipment_log_type (log_type_id),
  log_note     VARCHAR2(4000),
  logged_by    RAW(16) REFERENCES inv_user (user_id),
  logged_at    TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
  CONSTRAINT equipment_log_pk PRIMARY KEY (log_id),
  CONSTRAINT equipment_log_equipment_fk FOREIGN KEY (equipment_id) REFERENCES equipment (item_id)
);
