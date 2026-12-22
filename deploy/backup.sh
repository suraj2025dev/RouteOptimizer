#!/bin/bash
# Nightly backup of Route Optimizer: the database (compressed dump) plus delivery photos and voice recordings.
# Cron runs it at 3:00 AM Nepal time (21:15 UTC), after the CloudERP backup. Keeps 14 daily copies in /opt/apps/route-backups/daily.
set -euo pipefail; umask 077; cd /opt/apps/route/deploy
B=/opt/apps/route-backups/daily; mkdir -p "$B"
exec 9>"$B/.lock"; flock -n 9 || { echo "another backup is running"; exit 1; }
stamp=$(date -u +%Y%m%dT%H%M%SZ); w="$B/.partial-$stamp"; mkdir "$w"
trap 'rc=$?; [ $rc -eq 0 ] || echo "$(date -u +%FT%TZ) BACKUP FAILED (code $rc)"; rm -rf "$w"' EXIT
db=$(docker compose ps -q db); api=$(docker compose ps -q api)
docker exec "$db" sh -c 'pg_dump -U "$POSTGRES_USER" -Fp "$POSTGRES_DB"' </dev/null | gzip -6 >"$w/database.sql.gz"
docker exec "$api" tar -cz -C /data pod voice </dev/null >"$w/files.tar.gz"
# A copy only counts when it reads back and holds the users table.
gunzip -t "$w/database.sql.gz"; tar -tzf "$w/files.tar.gz" >/dev/null
n=$(gunzip -c "$w/database.sql.gz" | grep -c '^COPY public\.'); [ "$n" -ge 10 ]
gunzip -c "$w/database.sql.gz" | grep -c '^COPY public\.users ' >/dev/null
mv "$w" "$B/$stamp"
# Names are dates, so the newest sort last. Only folders named like a backup are ever removed.
ls "$B" | grep -E '^[0-9]{8}T[0-9]{6}Z$' | sort -r | tail -n +15 | while read -r old; do rm -rf "${B:?}/$old"; done
echo "$(date -u +%FT%TZ) backup ok: $B/$stamp ($n tables, $(du -sh "$B/$stamp" | cut -f1))"
# Off-site: copy to Google Drive, encrypted by rclone crypt (remote gcrypt, see ~/.config/rclone). Keep 30 days there.
# The crypt passwords are also kept on the Mac in ~/Documents/RouteOptimizer-keys/offsite-backup-passwords.txt.
RC=/home/deploy/bin/rclone; D=gcrypt:RouteOptimizer
"$RC" copy "$B" "$D" --exclude ".lock" --exclude ".partial-*/**" --log-level ERROR
"$RC" delete "$D" --min-age 30d --log-level ERROR; "$RC" rmdirs "$D" --leave-root --log-level ERROR
echo "$(date -u +%FT%TZ) off-site copy ok: $("$RC" lsd "$D" | wc -l) backups on Google Drive"
