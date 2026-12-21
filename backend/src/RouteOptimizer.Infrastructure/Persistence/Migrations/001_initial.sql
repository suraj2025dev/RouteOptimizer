-- Accounts, sign-in and the synced planning data (stop types, routes, stops).
CREATE SEQUENCE sync_version AS bigint;

CREATE TABLE users (
    id                  uuid PRIMARY KEY,
    email               text NOT NULL,
    password_hash       text NOT NULL,
    display_name        text NOT NULL DEFAULT '',
    country_code        char(2) NOT NULL DEFAULT 'NP',
    theme_mode          text NOT NULL DEFAULT 'auto' CHECK (theme_mode IN ('auto','light','dark')),
    email_confirmed_at  timestamptz,
    created_at          timestamptz NOT NULL,
    updated_at          timestamptz NOT NULL
);
CREATE UNIQUE INDEX users_email_uq ON users (email);

CREATE TABLE refresh_tokens (
    id              uuid PRIMARY KEY,
    user_id         uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    token_hash      text NOT NULL,
    family_id       uuid NOT NULL,
    device_name     text NOT NULL DEFAULT '',
    created_at      timestamptz NOT NULL,
    expires_at      timestamptz NOT NULL,
    revoked_at      timestamptz,
    replaced_by_id  uuid
);
CREATE UNIQUE INDEX refresh_tokens_hash_uq ON refresh_tokens (token_hash);
CREATE INDEX refresh_tokens_family_ix ON refresh_tokens (family_id);
CREATE INDEX refresh_tokens_user_ix ON refresh_tokens (user_id);

CREATE TABLE email_tokens (
    id          uuid PRIMARY KEY,
    user_id     uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    purpose     text NOT NULL,
    token_hash  text NOT NULL,
    created_at  timestamptz NOT NULL,
    expires_at  timestamptz NOT NULL,
    used_at     timestamptz
);
CREATE INDEX email_tokens_user_ix ON email_tokens (user_id, purpose);

CREATE TABLE stop_types (
    id                      uuid PRIMARY KEY,
    user_id                 uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    version                 bigint NOT NULL,
    deleted                 boolean NOT NULL DEFAULT false,
    created_at              timestamptz NOT NULL,
    updated_at              timestamptz NOT NULL,
    name                    text NOT NULL,
    kind                    text NOT NULL CHECK (kind IN ('delivery','pickup','custom')),
    built_in                boolean NOT NULL DEFAULT false,
    color                   text NOT NULL,
    default_order_pin       text NOT NULL DEFAULT 'none',
    default_dwell_seconds   integer,
    default_window_start    text,
    default_window_end      text,
    sort_order              integer NOT NULL DEFAULT 0
);
CREATE INDEX stop_types_sync_ix ON stop_types (user_id, version);

CREATE TABLE routes (
    id              uuid PRIMARY KEY,
    user_id         uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    version         bigint NOT NULL,
    deleted         boolean NOT NULL DEFAULT false,
    created_at      timestamptz NOT NULL,
    updated_at      timestamptz NOT NULL,
    name            text NOT NULL,
    route_date      date NOT NULL,
    status          text NOT NULL DEFAULT 'planning' CHECK (status IN ('planning','active','done')),
    notes           text NOT NULL DEFAULT '',
    start_mode      text NOT NULL DEFAULT 'gps',
    start_lat       double precision,
    start_lng       double precision,
    start_address   text,
    end_mode        text NOT NULL DEFAULT 'open',
    end_lat         double precision,
    end_lng         double precision,
    end_address     text,
    start_time      text
);
CREATE INDEX routes_sync_ix ON routes (user_id, version);

CREATE TABLE stops (
    id                      uuid PRIMARY KEY,
    user_id                 uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    version                 bigint NOT NULL,
    deleted                 boolean NOT NULL DEFAULT false,
    created_at              timestamptz NOT NULL,
    updated_at              timestamptz NOT NULL,
    route_id                uuid NOT NULL REFERENCES routes(id) ON DELETE CASCADE,
    stop_type_id            uuid REFERENCES stop_types(id) ON DELETE SET NULL,
    sequence                integer NOT NULL DEFAULT 0,
    address                 jsonb NOT NULL,
    lat                     double precision,
    lng                     double precision,
    location_status         text NOT NULL DEFAULT 'missing' CHECK (location_status IN ('exact','approximate','missing')),
    recipient_name          text NOT NULL DEFAULT '',
    phone                   text NOT NULL DEFAULT '',
    notes                   text NOT NULL DEFAULT '',
    access_code             text NOT NULL DEFAULT '',
    reference_number        text NOT NULL DEFAULT '',
    order_pin               text NOT NULL DEFAULT 'none',
    dwell_seconds           integer,
    time_windows            text[] NOT NULL DEFAULT '{}',
    package_longitudinal    text NOT NULL DEFAULT '',
    package_side            text NOT NULL DEFAULT '',
    package_level           text NOT NULL DEFAULT '',
    package_size            text NOT NULL DEFAULT '',
    package_count           integer NOT NULL DEFAULT 1,
    status                  text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','delivered','failed'))
);
CREATE INDEX stops_sync_ix ON stops (user_id, version);
CREATE INDEX stops_route_ix ON stops (route_id) WHERE NOT deleted;
CREATE INDEX stops_reference_ix ON stops (user_id, reference_number) WHERE reference_number <> '' AND NOT deleted;

CREATE TABLE applied_mutations (
    id          uuid PRIMARY KEY,
    user_id     uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    status      text NOT NULL,
    error       text,
    version     bigint,
    applied_at  timestamptz NOT NULL
);
CREATE INDEX applied_mutations_age_ix ON applied_mutations (applied_at);
