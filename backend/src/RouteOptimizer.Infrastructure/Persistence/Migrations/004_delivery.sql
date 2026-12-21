-- Milestone 3: proof of delivery. Photo and signature files live on disk (Pod:StoragePath); pod_files records them.
ALTER TABLE stops
    ADD COLUMN completed_at   timestamptz,
    ADD COLUMN completed_lat  double precision,
    ADD COLUMN completed_lng  double precision,
    ADD COLUMN failure_reason text NOT NULL DEFAULT '',
    ADD COLUMN pod_notes      text NOT NULL DEFAULT '',
    ADD COLUMN pod_signed_by  text NOT NULL DEFAULT '',
    ADD COLUMN pod_photos     uuid[] NOT NULL DEFAULT '{}',
    ADD COLUMN pod_signature  uuid;

CREATE TABLE pod_files (
    id            uuid PRIMARY KEY,
    user_id       uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    stop_id       uuid NOT NULL REFERENCES stops(id) ON DELETE CASCADE,
    kind          text NOT NULL,
    path          text NOT NULL,
    content_type  text NOT NULL,
    bytes         integer NOT NULL,
    created_at    timestamptz NOT NULL
);
CREATE INDEX pod_files_stop_ix ON pod_files (stop_id);
