-- jsonb -> native JSON type (Oracle Database 21c). inet -> VARCHAR2 for IP text.
SET DEFINE OFF

CREATE TABLE activity_log (
  activity_id NUMBER GENERATED ALWAYS AS IDENTITY NOT NULL,
  user_id     RAW(16) REFERENCES inv_user (user_id),
  entity_type VARCHAR2(128),
  entity_id   RAW(16),
  action      VARCHAR2(128),
  payload     JSON,
  ip_address  VARCHAR2(45),
  user_agent  VARCHAR2(4000),
  created_at  TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
  CONSTRAINT activity_log_pk PRIMARY KEY (activity_id)
);
