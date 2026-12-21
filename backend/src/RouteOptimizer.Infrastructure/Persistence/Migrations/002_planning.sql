-- Milestone 2: optimiser results, breaks, lasso zones, import templates.
ALTER TABLE routes
    ADD COLUMN breaks                jsonb NOT NULL DEFAULT '[]',
    ADD COLUMN zones                 jsonb NOT NULL DEFAULT '[]',
    ADD COLUMN order_mode            text NOT NULL DEFAULT 'manual' CHECK (order_mode IN ('manual','optimized')),
    ADD COLUMN optimized_at          timestamptz,
    ADD COLUMN default_dwell_seconds integer NOT NULL DEFAULT 120,
    ADD COLUMN plan_meters           integer,
    ADD COLUMN plan_drive_seconds    integer,
    ADD COLUMN plan_estimated        boolean NOT NULL DEFAULT false,
    ADD COLUMN source_route_id       uuid;

ALTER TABLE stops
    ADD COLUMN leg_seconds  integer,
    ADD COLUMN leg_meters   integer,
    ADD COLUMN leg_from     text,
    ADD COLUMN zone_id      uuid;

CREATE TABLE import_templates (
    id          uuid PRIMARY KEY,
    user_id     uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    version     bigint NOT NULL,
    deleted     boolean NOT NULL DEFAULT false,
    created_at  timestamptz NOT NULL,
    updated_at  timestamptz NOT NULL,
    name        text NOT NULL,
    signature   text NOT NULL,
    mapping     jsonb NOT NULL DEFAULT '{}',
    header_row  integer NOT NULL DEFAULT 0
);
CREATE INDEX import_templates_sync_ix ON import_templates (user_id, version);
