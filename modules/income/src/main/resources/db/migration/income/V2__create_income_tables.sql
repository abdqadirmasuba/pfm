CREATE SCHEMA IF NOT EXISTS income;


-- Income categories
CREATE TABLE income.income_categories (
                                          id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                                          user_id         UUID NOT NULL,

                                          name            VARCHAR(100) NOT NULL,
                                          description     TEXT,

                                          is_active       BOOLEAN NOT NULL DEFAULT TRUE,

                                          created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                                          updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),

                                          CONSTRAINT uk_income_category_user_name
                                              UNIQUE (user_id, name)
);


-- Sources of income
CREATE TABLE income.income_sources (
                                       id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                                       user_id         UUID NOT NULL,

                                       name            VARCHAR(150) NOT NULL,
                                       description     TEXT,

                                       source_type     VARCHAR(30) NOT NULL,
                                       is_active       BOOLEAN NOT NULL DEFAULT TRUE,

                                       created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                                       updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),

                                       CONSTRAINT chk_income_source_type
                                           CHECK (
                                               source_type IN (
                                                               'EMPLOYMENT',
                                                               'BUSINESS',
                                                               'FREELANCE',
                                                               'INVESTMENT',
                                                               'GIFT',
                                                               'OTHER'
                                                   )
                                               )
);


-- Actual income records
CREATE TABLE income.income_records (
                                       id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),

                                       user_id         UUID NOT NULL,

                                       source_id       UUID,
                                       category_id     UUID NOT NULL,

    -- Account receiving this income
                                       account_id      UUID NOT NULL,

                                       amount          NUMERIC(19, 4) NOT NULL,
                                       currency        VARCHAR(3) NOT NULL DEFAULT 'UGX',

                                       received_at     TIMESTAMPTZ NOT NULL,
                                       description     TEXT,

                                       status          VARCHAR(20) NOT NULL DEFAULT 'RECEIVED',

                                       created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                                       updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),

                                       CONSTRAINT fk_income_record_source
                                           FOREIGN KEY (source_id)
                                               REFERENCES income.income_sources(id)
                                               ON DELETE SET NULL,

                                       CONSTRAINT fk_income_record_category
                                           FOREIGN KEY (category_id)
                                               REFERENCES income.income_categories(id)
                                               ON DELETE RESTRICT,

                                       CONSTRAINT chk_income_amount
                                           CHECK (amount > 0),

                                       CONSTRAINT chk_income_status
                                           CHECK (status IN ('RECEIVED', 'VOIDED'))
);


-- Indexes
CREATE INDEX idx_income_sources_user
    ON income.income_sources(user_id);

CREATE INDEX idx_income_records_user
    ON income.income_records(user_id);

CREATE INDEX idx_income_records_user_received_at
    ON income.income_records(user_id, received_at);

CREATE INDEX idx_income_records_category
    ON income.income_records(category_id);

CREATE INDEX idx_income_records_source
    ON income.income_records(source_id);

CREATE INDEX idx_income_records_account
    ON income.income_records(account_id);

CREATE INDEX idx_income_records_user_account_date
    ON income.income_records(user_id, account_id, received_at);