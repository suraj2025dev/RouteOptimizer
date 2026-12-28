# Route Optimizer

Offline-first multi-stop delivery route planner for **Android** (Flutter), with its own server (.NET 10 API + PostgreSQL).
Built in four milestones from `spoke_route_planner_ai_agent_skills.md`. Countries: **Nepal** and **Australia**.

| Milestone | Scope | Status |
|---|---|---|
| 1 Foundation | Sign-in, offline sync, automatic light/dark theme, routes, stops, Delivery and Pickup stops, Package Finder, address search, map pin drop | done |
| 2 Planning | Voice, camera and file import, route optimiser, time windows, breaks, lasso zones | done |
| 3 On the road | Navigation and hand-off to Google Maps/Waze, delivered/failed with proof, driver-to-driver transfer, 10-stop free plan and Google Play subscriptions | done |
| 4 Release | Emulator tests, signed release bundle, Google Play checklist | done in code; Play Console steps are yours |
| 5 Launch readiness | E-mail codes, crash reports, uptime alerts, off-site encrypted backups | done |

## Why these map services (cost)

Google Maps bills per map load, address search and route, so cost grows with every driver and stop. Instead:

| Need | Service | Cost |
|---|---|---|
| Map tiles (whole world) | [OpenFreeMap](https://openfreemap.org) (`liberty` and `dark` styles) | free, no key, no limit |
| Address search, Nepal + Australia | Photon (OpenStreetMap), self-hosted, one container per country | only your server |
| Road travel times for the optimiser | Valhalla, self-hosted, Nepal + Australia | only your server |
| Route optimiser | Google OR-Tools, inside the API | free (open source) |
| Reading labels and printed lists | Google ML Kit text recognition, on the phone, works offline | free |
| Voice-to-text | Whisper (Speaches, `faster-whisper-small`), self-hosted, CPU | only your server |
| Turn-by-turn directions | the same Valhalla, spoken on the phone (Android text-to-speech) | only your server |

The style URLs come from the server (`/v1/map/config`, setting `Map__LightStyleUrl` / `Map__DarkStyleUrl`), so you can switch tile provider without an app update.
A VPS with **8 GB RAM and 60 GB disk** fits Photon and Valhalla for both countries.

## Layout

```
backend/     ASP.NET Core 10: Domain / Application / Infrastructure / Api / Tests. SQL migrations in Infrastructure/Persistence/Migrations
mobile/      Flutter app (Android): lib/{core,data,sync,features,widgets}, tests in test/
contracts/   address-format-vectors.json: address formatting cases the server tests and the app tests must both pass
deploy/      Dockerfile, docker-compose.yml (API, PostgreSQL, Caddy HTTPS, Photon NP + AU), secrets script, smoke_test.py
```

## Run the server locally

Needs the .NET 10 SDK and PostgreSQL 16 or newer.

```bash
createuser -s ro; createdb -O ro ro      # or any database; set ConnectionStrings__Db
ASPNETCORE_ENVIRONMENT=Development ASPNETCORE_URLS=http://localhost:5080 dotnet run --project backend/src/RouteOptimizer.Api
python3 deploy/smoke_test.py             # 71 end-to-end checks (BASE_URL=... for another server)
dotnet test backend/RouteOptimizer.slnx  # unit tests
ROUTEOPT_TEST_PG='Host=localhost;Database=ro_test;Username=ro;Password=ro' dotnet test backend/RouteOptimizer.slnx   # + database concurrency test (THROW-AWAY database)
```

In Development, e-mails (confirmation and reset codes) are printed to the log instead of sent, and a throw-away token key is used.
Address search needs Photon. For Australia: `docker run -p 2323:2322 -e REGION=australia-oceania rtuszik/photon-docker`. Nepal has no ready-made index, so in Docker Compose build it with `deploy/import-photon-country.sh photon-np np asia`.
Road times need Valhalla on ports 8002 (NP) and 8003 (AU); without it the optimiser uses straight-line estimates and marks times with "~".
Voice-to-text needs `Voice__Transcription__Endpoint` (e.g. `http://localhost:8000` for Speaches); without it recordings are kept for playback and the driver types the addresses.

## Run the app

Needs Flutter 3.50 and the Android SDK.

```bash
cd mobile
flutter pub get
dart run build_runner build                       # generates the local database code
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5080      # emulator talking to the API on your computer
flutter test                                      # unit tests
API_BASE_URL=http://localhost:5080 flutter test   # + two-phone offline sync tests against a running API
```

## Deploy to your VPS

1. A Linux VPS with Docker, a DNS record `api.yourdomain` pointing at it, ports 80 and 443 open.
2. `cd deploy && ./gen-secrets.sh`, then edit `deploy/.env` (API_DOMAIN and SMTP).
3. `docker compose up -d --build`, then build Nepal's address search once with `./import-photon-country.sh photon-np np asia`.
   The first start downloads Australia's address data and builds the road graphs (Australia takes about an hour).
   Then download the voice model once: `docker compose exec whisper curl -X POST localhost:8000/v1/models/Systran/faster-whisper-small`.
4. `BASE_URL=https://api.yourdomain python3 smoke_test.py`
5. Build the app with `--dart-define=API_BASE_URL=https://api.yourdomain`.

**On a VPS that already runs nginx and other sites** (how the live server at `/opt/apps/route` is set up): skip Caddy and run Nepal only.

```
cd /opt/apps/route/deploy && ./gen-secrets.sh        # then edit .env; Smtp__Disabled=true until you have an e-mail provider
export COMPOSE_FILE=docker-compose.yml:docker-compose.shared.yml COMPOSE_PROJECT_NAME=routeoptimizer
docker compose up -d --build db api valhalla-np photon-np
./import-photon-country.sh photon-np np asia
```

The API then listens on 127.0.0.1:8085 only. Add `nginx-routeoptimizer.conf` as an nginx site (the first line says how) and run certbot for HTTPS.
Australia and voice are off; add `--profile voice` for voice, and see below for Australia.

### Turn on Australia (shared VPS)

The app and the API already handle both countries (each driver picks one at sign-up or in Settings); this adds Australia's data.
Measured in December 2026:

| Service | First start | Running (memory limit) | Disk |
|---|---|---|---|
| Address search (`photon-au`) | downloads a ready-made index (1.9 GB) | 0.5-0.7 GB (1 GB) | 2.5 GB, 5 GB while downloading |
| Roads (`valhalla-au`): directions and drive times | builds for about 10 minutes on 4 cores, 3 GB of memory | up to 1.3 GB (1.5 GB) | 3.7 GB, 7 GB while building |

**Address search only.** In `.env` set `COMPOSE_PROFILES=australia-search` and `AU_PHOTON_URL=http://photon-au:2322`, then with
`COMPOSE_FILE` and `COMPOSE_PROJECT_NAME` exported as above:

```
docker compose up -d photon-au      # wait until: docker compose ps shows it healthy
docker compose up -d api
```

Without the road service, Australian drive times are straight-line estimates and navigation hands off to Google Maps or Waze.

**Roads too.** Check `free -h` first: it needs 3 GB free to build, on top of the address search. Set `COMPOSE_PROFILES=australia` and
`AU_VALHALLA_URL=http://valhalla-au:8002` in `.env`, then:

```
VALHALLA_AU_MEMORY=3g docker compose up -d valhalla-au   # wait for "Finished tarring" in: docker compose logs -f valhalla-au
docker compose up -d valhalla-au                         # back to its 1.5 GB limit
docker compose up -d api
```

To turn Australia off, empty the two URLs, run `docker compose up -d api` and stop the services. If the server is too small, run them on a
second server on a private network (they have no password, so never open their ports to the internet) and point the URLs at it.
To refresh the addresses: `docker compose rm -sf photon-au`, delete its volume, and start it again.

**Australian address search** reads unit addresses ("1/54 Hill St", "Unit 1, 54 Hill St"), lists the typed street before suburbs
of the same name, and keeps the typed number when OpenStreetMap knows only the street (marked **Confirm location**).

## How offline sync works

Every change on the phone is written to its local database at once and queued. The sync engine uploads the queue, then
downloads every row changed after its cursor (one server-wide version number orders all changes). Changes are field patches,
so two phones editing different fields of a stop both win; for the same field the later upload wins; a delete always wins.
A download never undoes an edit that is still queued. Refused changes are listed (banner) with Retry and Discard.
If the server ends a sign-in, queued changes stay on the phone and upload when the same driver signs in again; a different
driver signing in clears them.
Sync runs on every change (after 2 s), every minute, on app start and resume, and when the network returns; the phone beeps
and vibrates when the connection drops or comes back.

## Milestone 2: planning

- **Optimise** (route screen): best order from the start (GPS or a fixed depot) to an open end, back to start, or a chosen address. Respects arrival windows (several per stop), First / ASAP / Last pins, breaks (length and a time range), dwell time per stop, and lasso **zones** done in order. Late stops are flagged; each stop shows its ETA. Up to 500 stops.
- The optimiser sets the order of the stops; there is no ordering by hand. New stops wait at the end, marked **Not optimised**, until the next Optimise.
- **Duplicate a route** and **carry over** unfinished stops to another day (route ⋮ menu).
- **Zones**: draw around stops on the map with a finger (lasso), name and order them.
- **Import**: CSV (read on the phone), Excel and PDF tables (read by the server, nothing kept), or a photo of a printed list. Columns are guessed from the header, can be changed, and the matching is remembered for files with the same columns.
- **Main screen**: the app opens on the map of the current route (the one opened last, or today's), with the stops as a list in a sheet over it. Drag the sheet down for the map, up for the whole list. The **side menu** (top left) has the other routes, New route, Receive stops and Settings. With no route yet, adding the first stop starts today's.
- **Add stops**: **Scan label** opens a live camera that reads the address, name, phone and tracking number on the phone and searches the address; tap the match and the camera is ready for the next parcel. **Type address** does the same from the keyboard. Each stop is added as a **Delivery**; switch it to **Pickup** right after adding it, or later in the stop itself.
- **Dictate**: one recording for many addresses, with "next" between them. Recorded offline too; sent for text when there is signal. The driver checks the list before the stops are added. Recordings stay on the route and play back on any of the driver's phones.

## Milestone 3: on the road

- **Drive** (navigation icon on a route): progress bar (done of total, km left, finish time), the next stop with **Navigate**, **Delivered**, **Failed** and Call, then the rest. **Re-plan the rest from here** re-optimises the remaining stops from the phone's position.
- **Navigation**: in the app (route line, next turn, spoken directions, re-routing after leaving the line, arrival) or hand-off to **Google Maps**, **Waze** or **HERE WeGo** (choose in Drive settings). **Battery saver** takes fewer GPS fixes and dims the screen between turns. If directions are unavailable (no signal or no Valhalla) the hand-off buttons stay.
- **Proof of delivery**: Delivered with up to 5 photos, a finger signature and "signed by"; Failed with a reason (not home, wrong address, business closed, refused, no access, damaged, other). Time and GPS position are saved. Photos are kept on the phone and uploaded when there is signal. Undo by reopening.
- **Send stops to another driver** (route ⋮ menu, Standard plan): pick stops, show a QR code or send a link; the other driver taps **Receive stops** (side menu), scans or types the code, and picks a route. A code works once for 48 hours and the stops leave the sender's route. **Export file** (CSV) works on any plan; the receiver imports it.
- **Plans**: Free = every feature, 10 stops per route, one phone. **Lite** = no stop limit, one phone. **Standard** = Lite + sending stops + up to 3 phones (a new sign-in beyond the limit signs out the phone used least recently). Checked on the server, so the limit holds even offline-then-sync.

## Google Play subscriptions (set up once)

1. Play Console → Monetize → Subscriptions: create `lite_monthly` and `standard_monthly`, each with a monthly base plan and a **14-day free trial** offer (new customers). Set prices per country there (NPR and AUD).
2. Google Cloud: create a service account, download its JSON key to `deploy/secrets/play_service_account.json`. Play Console → Users and permissions: invite it with *View financial data* and *Manage orders and subscriptions*.
3. Real-time notifications: create a Pub/Sub topic, set it in Play Console → Monetization setup, and add a **push** subscription to `https://API_DOMAIN/v1/billing/google/notify?secret=...` with the value of `Billing__GooglePlay__NotificationSecret` in `.env`.
4. Purchases only work in a build installed from Play (internal testing track is enough) by a tester account. In Development the server also accepts test tokens `test:lite` / `test:standard` (never in production: it refuses to start).

## Limits

- Live traffic is not used (OpenStreetMap routing has no traffic data); drive times are typical times. No satellite map view (no free satellite tiles).
- Android Auto is not in this release (it needs a separate Google review).
- In-app directions need signal to start (the route is computed on the server); after that the line is followed on the phone. Offline, use the hand-off to Google Maps with its offline maps.
- Label and photo reading is tuned for English (Latin) text. Devanagari labels would need the extra ML Kit model (about 4 MB more app size).
- Voice-to-text on a CPU takes roughly a quarter of the recording's length with the small model.


- The map needs a connection the first time an area is viewed (MapLibre caches what was seen). Downloadable offline map packs come with navigation in milestone 3.
- Search needs a connection. Offline, the driver can type an address (saved without a position) and set its location on the cached map from the stop itself.
- Nepal: few houses are numbered in OpenStreetMap, so most searches match a street or area. Those stops are marked **Confirm location** and the driver sets the pin.
- Accounts: e-mail confirmation is asked but not required yet; it becomes required for the free trial in milestone 3. Account deletion arrives with the store work in milestone 4.

## Release to Google Play (milestone 4)

**Play requirements already in place:** in-app account deletion (Settings → Delete account), a web deletion page at
`/delete-account`, a privacy policy at `/privacy` (set `Legal__Operator` and `Legal__ContactEmail` in `deploy/.env`),
HTTPS-only release builds, no background location. App ID: `com.nephoenix.routeoptimizer`.

**Upload key (once, on your own computer; keep the file and passwords safe, never commit them):**

```
keytool -genkeypair -v -keystore ~/routeoptimizer-upload.jks -keyalg RSA -keysize 4096 -validity 10000 -alias upload
```

Then create `mobile/android/key.properties` (gitignored):

```
storeFile=/Users/you/routeoptimizer-upload.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

**Build the bundle:** bump `version:` in `mobile/pubspec.yaml` (the number after `+` must go up every upload), then

```
cd mobile && flutter build appbundle --release --dart-define=API_BASE_URL=https://route.nephoenix.com
```

Upload `build/app/outputs/bundle/release/app-release.aab` in Play Console. Without `key.properties` the bundle is
signed with the debug key and Play refuses it.

**End-to-end test** on an emulator or phone, against the live server (it creates and then deletes its own account):

```
cd mobile && flutter test integration_test --dart-define=API_BASE_URL=https://route.nephoenix.com
```

## Operations (milestone 5)

- **E-mail:** Titan Mail (`smtp.titan.email`, port 587) from `noreply@nurseswift.com`; settings in `deploy/.env`.
- **Crash reports:** the app sends errors to `POST /v1/diagnostics/crash`; kept 90 days in `crash_reports`.
  The first occurrence of an error each day is e-mailed to `Alerts__Email`.
- **Backups:** `deploy/backup.sh` nightly at 3:00 AM Nepal time: database dump plus photos and voice, 14 days on the
  VPS in `/opt/apps/route-backups/daily`, then an encrypted copy (rclone crypt) to Google Drive, 30 days.
  The decryption passwords are in `~/Documents/RouteOptimizer-keys/offsite-backup-passwords.txt` on the owner's Mac.
- **Uptime:** `deploy/watchdog.py` every 5 minutes e-mails `Alerts__Email` after 10 minutes down and on recovery.

Crontab of the `deploy` user:

```
15 21 * * * /opt/apps/route/deploy/backup.sh >> /opt/apps/route-backups/backup.log 2>&1
*/5 * * * * /usr/bin/python3 /opt/apps/route/deploy/watchdog.py https://route.nephoenix.com >> /opt/apps/route-backups/watchdog.log 2>&1
```

Restore: `gunzip -c database.sql.gz | docker compose exec -T db psql -U routeopt routeopt` into an empty database,
and `docker compose exec -T api tar -xz -C /data < files.tar.gz`. From Drive: `rclone copy gcrypt:RouteOptimizer/<stamp> .` first.
