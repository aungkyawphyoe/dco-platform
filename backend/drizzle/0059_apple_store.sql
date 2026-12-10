ALTER TABLE users ADD COLUMN IF NOT EXISTS apple_checkout_pending_until timestamptz;
ALTER TABLE auth_identities ADD COLUMN IF NOT EXISTS apple_credential text;
ALTER TABLE auth_flows ADD COLUMN IF NOT EXISTS apple_credential text;

CREATE TABLE IF NOT EXISTS apple_subscriptions (
  environment text NOT NULL CHECK (environment IN ('Production', 'Sandbox')),
  original_transaction_id text NOT NULL,
  user_id uuid NOT NULL REFERENCES users(id),
  product_id text NOT NULL,
  plan user_plan NOT NULL,
  state text NOT NULL,
  expires_at timestamptz NOT NULL,
  auto_renewing boolean NOT NULL DEFAULT false,
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (environment, original_transaction_id)
);
CREATE INDEX IF NOT EXISTS apple_subscriptions_user_idx ON apple_subscriptions (user_id);
