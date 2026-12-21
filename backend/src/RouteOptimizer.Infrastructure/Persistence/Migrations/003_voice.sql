-- Milestone 2: dictated addresses. Audio files live on disk (Voice:StoragePath); this table holds their metadata.
CREATE TABLE voice_clips (
    id                  uuid PRIMARY KEY,
    user_id             uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    version             bigint NOT NULL,
    deleted             boolean NOT NULL DEFAULT false,
    created_at          timestamptz NOT NULL,
    updated_at          timestamptz NOT NULL,
    route_id            uuid NOT NULL REFERENCES routes(id) ON DELETE CASCADE,
    duration_ms         integer NOT NULL DEFAULT 0,
    status              text NOT NULL DEFAULT 'pending',
    transcript          text NOT NULL DEFAULT '',
    stops_created       boolean NOT NULL DEFAULT false,
    audio_path          text,
    audio_content_type  text
);
CREATE INDEX voice_clips_sync_ix ON voice_clips (user_id, version);
CREATE INDEX voice_clips_route_ix ON voice_clips (route_id);

ALTER TABLE stops ADD COLUMN voice_clip_id uuid;
