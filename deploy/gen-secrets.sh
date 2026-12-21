#!/bin/sh
# Creates the database password and the token-signing key (once), and .env from the example.
set -eu
cd "$(dirname "$0")"
mkdir -p secrets && chmod 700 secrets
[ -f secrets/db_password ] || (openssl rand -base64 32 | tr -d '\n' > secrets/db_password)
[ -f secrets/jwt_key.pem ] || openssl ecparam -name prime256v1 -genkey -noout -out secrets/jwt_key.pem
chmod 644 secrets/db_password secrets/jwt_key.pem   # readable by the containers' non-root users
[ -f secrets/play_service_account.json ] || : > secrets/play_service_account.json   # replace with the Play service-account key
chmod 644 secrets/play_service_account.json
[ -f .env ] || cp .env.example .env
echo "Secrets ready. Now edit deploy/.env (API_DOMAIN and SMTP), then: docker compose up -d --build"
