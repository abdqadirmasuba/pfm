CREATE SCHEMA IF NOT EXISTS identity;

CREATE TABLE identity.users (
                                id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                                email           VARCHAR(255) NOT NULL,
                                password_hash    VARCHAR(255) NOT NULL,
                                first_name      VARCHAR(100) NOT NULL,
                                last_name       VARCHAR(100) NOT NULL,

                                status          VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
                                created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                                updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),

                                CONSTRAINT uk_users_email UNIQUE (email),
                                CONSTRAINT chk_users_status
                                    CHECK (status IN ('ACTIVE', 'DISABLED', 'LOCKED'))
);

CREATE INDEX idx_users_status
    ON identity.users(status);