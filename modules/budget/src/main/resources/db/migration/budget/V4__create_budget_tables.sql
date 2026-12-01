CREATE SCHEMA IF NOT EXISTS budget;

-- Main budget container
CREATE TABLE budget.budgets (
                                id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                                user_id         UUID NOT NULL,

                                name            VARCHAR(150) NOT NULL,
                                description     TEXT,

                                period_type     VARCHAR(20) NOT NULL,
                                start_date      DATE NOT NULL,
                                end_date        DATE,

                                currency        VARCHAR(3) NOT NULL DEFAULT 'UGX',
                                status          VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',

                                created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                                updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),

                                CONSTRAINT chk_budget_period_type
                                    CHECK (period_type IN ('WEEKLY', 'MONTHLY', 'YEARLY', 'CUSTOM')),

                                CONSTRAINT chk_budget_dates
                                    CHECK (end_date IS NULL OR end_date >= start_date),

                                CONSTRAINT chk_budget_status
                                    CHECK (status IN ('ACTIVE', 'COMPLETED', 'ARCHIVED'))
);

CREATE INDEX idx_budgets_user_id
    ON budget.budgets(user_id);

CREATE INDEX idx_budgets_user_status
    ON budget.budgets(user_id, status);


-- Planned budget items
CREATE TABLE budget.budget_items (
                                     id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                                     budget_id            UUID NOT NULL,

                                     name                  VARCHAR(150) NOT NULL,
                                     description           TEXT,

                                     item_type             VARCHAR(20) NOT NULL,
                                     recurrence_type       VARCHAR(20),

                                     category_id           UUID,

                                     estimated_quantity     NUMERIC(12, 3) NOT NULL DEFAULT 1,
                                     estimated_unit_price   NUMERIC(19, 4) NOT NULL,
                                     currency              VARCHAR(3) NOT NULL DEFAULT 'UGX',

                                     start_date            DATE NOT NULL,
                                     end_date              DATE,

                                     status                VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',

                                     created_at            TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                                     updated_at            TIMESTAMPTZ NOT NULL DEFAULT NOW(),

                                     CONSTRAINT fk_budget_items_budget
                                         FOREIGN KEY (budget_id)
                                             REFERENCES budget.budgets(id)
                                             ON DELETE CASCADE,

                                     CONSTRAINT chk_budget_item_type
                                         CHECK (item_type IN ('ONE_TIME', 'RECURRING')),

                                     CONSTRAINT chk_budget_recurrence
                                         CHECK (
                                             (item_type = 'ONE_TIME' AND recurrence_type IS NULL)
                                                 OR
                                             (item_type = 'RECURRING'
                                                 AND recurrence_type IN ('DAILY', 'WEEKLY', 'MONTHLY', 'YEARLY'))
                                             ),

                                     CONSTRAINT chk_budget_quantity
                                         CHECK (estimated_quantity > 0),

                                     CONSTRAINT chk_budget_unit_price
                                         CHECK (estimated_unit_price >= 0),

                                     CONSTRAINT chk_budget_item_dates
                                         CHECK (end_date IS NULL OR end_date >= start_date),

                                     CONSTRAINT chk_budget_item_status
                                         CHECK (status IN ('ACTIVE', 'COMPLETED', 'ARCHIVED'))
);

CREATE INDEX idx_budget_items_budget_id
    ON budget.budget_items(budget_id);

CREATE INDEX idx_budget_items_status
    ON budget.budget_items(budget_id, status);


-- Actual planned purchase instances
CREATE TABLE budget.budget_occurrences (
                                           id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                                           budget_item_id       UUID NOT NULL,

                                           planned_date         DATE NOT NULL,

                                           planned_quantity     NUMERIC(12, 3) NOT NULL DEFAULT 1,
                                           planned_unit_price   NUMERIC(19, 4) NOT NULL,

                                           status               VARCHAR(20) NOT NULL DEFAULT 'PENDING',

                                           notes                TEXT,

                                           created_at           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                                           updated_at           TIMESTAMPTZ NOT NULL DEFAULT NOW(),

                                           CONSTRAINT fk_budget_occurrences_item
                                               FOREIGN KEY (budget_item_id)
                                                   REFERENCES budget.budget_items(id)
                                                   ON DELETE CASCADE,

                                           CONSTRAINT chk_occurrence_quantity
                                               CHECK (planned_quantity > 0),

                                           CONSTRAINT chk_occurrence_price
                                               CHECK (planned_unit_price >= 0),

                                           CONSTRAINT chk_occurrence_status
                                               CHECK (
                                                   status IN ('PENDING', 'PURCHASED', 'SKIPPED', 'CANCELLED')
                                                   )
);

CREATE INDEX idx_budget_occurrences_item
    ON budget.budget_occurrences(budget_item_id);

CREATE INDEX idx_budget_occurrences_date
    ON budget.budget_occurrences(planned_date);

CREATE INDEX idx_budget_occurrences_status_date
    ON budget.budget_occurrences(status, planned_date);