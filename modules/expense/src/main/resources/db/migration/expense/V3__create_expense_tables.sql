CREATE SCHEMA IF NOT EXISTS expense;


-- Expense categories
CREATE TABLE expense.expense_categories (
                                            id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                                            user_id         UUID NOT NULL,

                                            name            VARCHAR(100) NOT NULL,
                                            description     TEXT,

                                            is_active       BOOLEAN NOT NULL DEFAULT TRUE,

                                            created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                                            updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),

                                            CONSTRAINT uk_expense_category_user_name
                                                UNIQUE (user_id, name)
);


-- Actual expense records
CREATE TABLE expense.expenses (
                                  id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),

                                  user_id             UUID NOT NULL,
                                  category_id         UUID NOT NULL,

    -- Account from which this expense was paid
                                  account_id          UUID NOT NULL,

    -- Optional link to a planned budget purchase
                                  budget_occurrence_id UUID,

                                  name                VARCHAR(150) NOT NULL,
                                  description         TEXT,

                                  quantity            NUMERIC(12, 3) NOT NULL DEFAULT 1,
                                  unit_price          NUMERIC(19, 4) NOT NULL,
                                  amount              NUMERIC(19, 4) NOT NULL,

                                  currency            VARCHAR(3) NOT NULL DEFAULT 'UGX',

                                  merchant            VARCHAR(150),
                                  payment_method      VARCHAR(30),

                                  spent_at            TIMESTAMPTZ NOT NULL,

                                  status              VARCHAR(20) NOT NULL DEFAULT 'COMPLETED',

                                  created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                                  updated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),

                                  CONSTRAINT fk_expenses_category
                                      FOREIGN KEY (category_id)
                                          REFERENCES expense.expense_categories(id)
                                          ON DELETE RESTRICT,

                                  CONSTRAINT chk_expense_quantity
                                      CHECK (quantity > 0),

                                  CONSTRAINT chk_expense_unit_price
                                      CHECK (unit_price >= 0),

                                  CONSTRAINT chk_expense_amount
                                      CHECK (amount > 0),

                                  CONSTRAINT chk_expense_payment_method
                                      CHECK (
                                          payment_method IS NULL
                                              OR payment_method IN (
                                                                    'CASH',
                                                                    'MOBILE_MONEY',
                                                                    'BANK',
                                                                    'CARD',
                                                                    'OTHER'
                                              )
                                          ),

                                  CONSTRAINT chk_expense_status
                                      CHECK (status IN ('COMPLETED', 'VOIDED'))
);


-- Indexes
CREATE INDEX idx_expense_user
    ON expense.expenses(user_id);

CREATE INDEX idx_expense_user_date
    ON expense.expenses(user_id, spent_at);

CREATE INDEX idx_expense_category
    ON expense.expenses(category_id);

CREATE INDEX idx_expense_account
    ON expense.expenses(account_id);

CREATE INDEX idx_expense_budget_occurrence
    ON expense.expenses(budget_occurrence_id);

CREATE INDEX idx_expense_user_account_date
    ON expense.expenses(user_id, account_id, spent_at);

CREATE INDEX idx_expense_user_status_date
    ON expense.expenses(user_id, status, spent_at);