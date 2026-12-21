-- Milestone 3: subscriptions bought through Google Play. One row per purchase token.
CREATE TABLE subscriptions (
    id              uuid PRIMARY KEY,
    user_id         uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    store           text NOT NULL,
    product_id      text NOT NULL,
    plan            text NOT NULL,
    purchase_token  text NOT NULL UNIQUE,
    state           text NOT NULL,
    expires_at      timestamptz NOT NULL,
    in_trial        boolean NOT NULL DEFAULT false,
    auto_renewing   boolean NOT NULL DEFAULT false,
    created_at      timestamptz NOT NULL,
    updated_at      timestamptz NOT NULL
);
CREATE INDEX subscriptions_user_ix ON subscriptions (user_id, expires_at);
