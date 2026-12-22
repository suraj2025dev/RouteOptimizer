-- Milestone 5: crash reports from the app, kept on our own server for 90 days.
CREATE TABLE crash_reports (
    id           uuid PRIMARY KEY,
    user_id      uuid REFERENCES users(id) ON DELETE SET NULL,
    fingerprint  text NOT NULL,
    app_version  text NOT NULL,
    platform     text NOT NULL,
    message      text NOT NULL,
    stack        text NOT NULL,
    fatal        boolean NOT NULL,
    occurred_at  timestamptz NOT NULL,
    received_at  timestamptz NOT NULL
);
CREATE INDEX crash_reports_fp_ix ON crash_reports (fingerprint, received_at);
CREATE INDEX crash_reports_received_ix ON crash_reports (received_at);
