CREATE SCHEMA IF NOT EXISTS accounts;


-- Financial accounts owned by users
CREATE TABLE accounts.accounts (
                                   id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                                   user_id         UUID NOT NULL,

                                   name            VARCHAR(150) NOT NULL,
                                   account_type    VARCHAR(30) NOT NULL,

                                   currency        VARCHAR(3) NOT NULL DEFAULT 'UGX',

                                   is_default      BOOLEAN NOT NULL DEFAULT FALSE,
                                   is_active       BOOLEAN NOT NULL DEFAULT TRUE,

                                   description     TEXT,

                                   created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                                   updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),

                                   CONSTRAINT chk_account_type
                                       CHECK (
                                           account_type IN (
                                                            'CASH',
                                                            'BANK',
                                                            'MOBILE_MONEY',
                                                            'SAVINGS',
                                                            'OTHER'
                                               )
                                           )
);


-- Each user should only have one default account
CREATE UNIQUE INDEX uk_accounts_one_default_per_user
    ON accounts.accounts(user_id)
    WHERE is_default = TRUE;


-- Account name unique per user
CREATE UNIQUE INDEX uk_accounts_user_name
    ON accounts.accounts(user_id, name);


CREATE INDEX idx_accounts_user_id
    ON accounts.accounts(user_id);

CREATE INDEX idx_accounts_user_active
    ON accounts.accounts(user_id, is_active);


-- Account transaction/activity ledger
CREATE TABLE accounts.account_transactions (
   id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
   account_id           UUID NOT NULL,

   user_id              UUID NOT NULL,

   transaction_type      VARCHAR(30) NOT NULL,

   amount                NUMERIC(19, 4) NOT NULL,
   currency              VARCHAR(3) NOT NULL DEFAULT 'UGX',

   description            TEXT,

-- Identifies the module that originated this transaction
   origin_module          VARCHAR(30),

-- ID of the original income/expense record, if applicable
   origin_record_id       UUID,

   transaction_date       TIMESTAMPTZ NOT NULL,

   created_at             TIMESTAMPTZ NOT NULL DEFAULT NOW(),

   CONSTRAINT fk_account_transactions_account
       FOREIGN KEY (account_id)
           REFERENCES accounts.accounts(id)
           ON DELETE RESTRICT,

   CONSTRAINT chk_account_transaction_type
       CHECK (
           transaction_type IN (
                                'OPENING_BALANCE',
                                'INCOME',
                                'EXPENSE',
                                'TRANSFER_IN',
                                'TRANSFER_OUT',
                                'ADJUSTMENT'
               )
           ),

   CONSTRAINT chk_account_transaction_amount
       CHECK (amount <> 0),

   CONSTRAINT chk_account_transaction_origin_module
       CHECK (
           origin_module IS NULL
               OR origin_module IN ('INCOME', 'EXPENSE', 'ACCOUNTS')
           )
);


-- Prevent duplicate account postings from the same source record.
-- Allows null origin IDs for manual transactions.
CREATE UNIQUE INDEX uk_account_transactions_origin
    ON accounts.account_transactions(origin_module, origin_record_id)
    WHERE origin_record_id IS NOT NULL;


CREATE INDEX idx_account_transactions_account_date
    ON accounts.account_transactions(account_id, transaction_date);

CREATE INDEX idx_account_transactions_user_date
    ON accounts.account_transactions(user_id, transaction_date);

CREATE INDEX idx_account_transactions_origin_record
    ON accounts.account_transactions(origin_record_id);