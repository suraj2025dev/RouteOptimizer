#!/bin/sh
# Builds a one-country address search index for a Photon service, for countries with no ready-made index.
# It streams the continent's OpenStreetMap dump and keeps only the one country, so nothing large is stored.
#   ./import-photon-country.sh photon-np np asia      (Nepal: about 30-60 minutes, a few hundred MB on disk)
# Run it from this folder, with the same compose files you start the stack with, e.g.
#   COMPOSE_FILE=docker-compose.yml:docker-compose.shared.yml ./import-photon-country.sh photon-np np asia
# Australia (22 minutes and 1.7 GB of disk when measured) needs 2 GB of memory while importing:
#   PHOTON_AU_MEMORY=2g JAVA_PARAMS=-Xmx1g ./import-photon-country.sh photon-au au australia-oceania
# Re-run it to refresh the addresses; the service is stopped while it runs.
set -eu
SERVICE=${1:?service, e.g. photon-np}
CC=${2:?country code, e.g. np}
CONTINENT=${3:?continent dump, e.g. asia}
BASE_URL=${PHOTON_BASE_URL:-https://r2.koalasec.org/public}
URL="$BASE_URL/$CONTINENT/photon-dump-$CONTINENT-master-latest.jsonl.zst"

docker compose stop "$SERVICE" || true
docker compose run --rm --no-deps --user root -e JAVA_PARAMS="${JAVA_PARAMS:-}" --entrypoint sh "$SERVICE" -c "
  set -eu
  rm -rf /photon/data/photon_data /photon/data/.photon-*
  curl -fsSL '$URL' \
    | /photon/.venv/bin/python -c 'import sys, zstandard; zstandard.ZstdDecompressor().copy_stream(sys.stdin.buffer, sys.stdout.buffer)' \
    | java \${JAVA_PARAMS:-} -jar /photon/photon.jar import -import-file - -data-dir /photon/data -country-codes '$CC'
  touch /photon/data/.photon-index-updated
  chown -R 9011:9011 /photon/data
"
docker compose up -d "$SERVICE"
echo "Done. $SERVICE now serves $CC addresses."
