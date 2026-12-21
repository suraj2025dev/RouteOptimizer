-- Milestone 3: driver-to-driver stop transfer. A transfer is a one-time code holding a copy of the stops.
CREATE TABLE transfers (
    id                 uuid PRIMARY KEY,
    code               text NOT NULL UNIQUE,
    from_user_id       uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    stop_ids           uuid[] NOT NULL,
    payload            jsonb NOT NULL,
    note               text NOT NULL DEFAULT '',
    created_at         timestamptz NOT NULL,
    expires_at         timestamptz NOT NULL,
    accepted_by        uuid REFERENCES users(id) ON DELETE SET NULL,
    accepted_at        timestamptz,
    accepted_route_id  uuid
);
CREATE INDEX transfers_from_ix ON transfers (from_user_id, created_at);
