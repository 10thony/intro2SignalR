-- Application user account (PostgreSQL citext + gen_random_uuid() mapped for Oracle 21c).
-- Table name inv_user avoids Oracle reserved word USER.
SET DEFINE OFF

CREATE TABLE inv_user (
  user_id       RAW(16) DEFAULT SYS_GUID() NOT NULL,
  username      VARCHAR2(255) NOT NULL,
  email         VARCHAR2(4000) NOT NULL,
  full_name     VARCHAR2(4000),
  role_id       NUMBER REFERENCES role (role_id),
  password_hash VARCHAR2(4000) NOT NULL,
  is_active     NUMBER(1) DEFAULT 1 NOT NULL,
  created_at    TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
  updated_at    TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
  CONSTRAINT inv_user_pk PRIMARY KEY (user_id),
  CONSTRAINT inv_user_active_ck CHECK (is_active IN (0, 1))
);

-- Case-insensitive uniqueness (PostgreSQL citext UNIQUE equivalent).
CREATE UNIQUE INDEX idx_inv_user_username_upper ON inv_user (UPPER(username));
CREATE UNIQUE INDEX idx_inv_user_email_upper ON inv_user (UPPER(email));
