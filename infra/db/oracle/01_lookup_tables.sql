-- Lookup tables (replaces PostgreSQL serial with Oracle 21c IDENTITY).
SET DEFINE OFF

CREATE TABLE unit (
  unit_id     NUMBER GENERATED ALWAYS AS IDENTITY NOT NULL,
  name        VARCHAR2(255) NOT NULL,
  CONSTRAINT unit_pk PRIMARY KEY (unit_id),
  CONSTRAINT unit_name_uk UNIQUE (name)
);

CREATE TABLE category (
  category_id NUMBER GENERATED ALWAYS AS IDENTITY NOT NULL,
  name        VARCHAR2(255) NOT NULL,
  CONSTRAINT category_pk PRIMARY KEY (category_id),
  CONSTRAINT category_name_uk UNIQUE (name)
);

CREATE TABLE role (
  role_id NUMBER GENERATED ALWAYS AS IDENTITY NOT NULL,
  name    VARCHAR2(255) NOT NULL,
  CONSTRAINT role_pk PRIMARY KEY (role_id),
  CONSTRAINT role_name_uk UNIQUE (name)
);

CREATE TABLE equipment_status (
  status_id NUMBER GENERATED ALWAYS AS IDENTITY NOT NULL,
  name      VARCHAR2(255) NOT NULL,
  CONSTRAINT equipment_status_pk PRIMARY KEY (status_id),
  CONSTRAINT equipment_status_name_uk UNIQUE (name)
);

CREATE TABLE equipment_log_type (
  log_type_id NUMBER GENERATED ALWAYS AS IDENTITY NOT NULL,
  name        VARCHAR2(255) NOT NULL,
  CONSTRAINT equipment_log_type_pk PRIMARY KEY (log_type_id),
  CONSTRAINT equipment_log_type_name_uk UNIQUE (name)
);
