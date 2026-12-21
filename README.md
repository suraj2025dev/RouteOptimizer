# Route Optimizer

Offline-first multi-stop delivery route planner for **Android** (Flutter), with its own server (.NET 10 API + PostgreSQL).
Built in four milestones from `spoke_route_planner_ai_agent_skills.md`. Countries: **Nepal** and **Australia**.

| Milestone | Scope | Status |
|---|---|---|
| 1 Foundation | Sign-in, offline sync, automatic light/dark theme, routes, stops, stop types, Package Finder, address search, map pin drop | **done, waiting for your review** |
| 2 Planning | Voice, camera and file import, route optimiser, time windows, breaks, lasso zones | next |
| 3 On the road | Navigation and hand-off to Google Maps/Waze, delivered/failed with proof, driver-to-driver transfer, 10-stop free plan and Google Play subscriptions | |
| 4 Release | Emulator tests, signed release bundle, Google Play checklist | |

## Why these map services (cost)

Google Maps bills per map load, address search and route, so cost grows with every driver and stop. Instead:

| Need | Service | Cost |
|---|---|---|
| Map tiles (whole world) | [OpenFreeMap](https://openfreemap.org) (`liberty` and `dark` styles) | free, no key, no limit |
| Address search, Nepal + Australia | Photon (OpenStreetMap), self-hosted, one container per country | only your server |
| Road routing for the optimiser (milestone 2) | Valhalla, self-hosted, Nepal + Australia | only your server |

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
python3 deploy/smoke_test.py             # 34 end-to-end checks (BASE_URL=... for another server)
dotnet test backend/RouteOptimizer.slnx  # unit tests
ROUTEOPT_TEST_PG='Host=localhost;Database=ro_test;Username=ro;Password=ro' dotnet test backend/RouteOptimizer.slnx   # + database concurrency test (THROW-AWAY database)
```

In Development, e-mails (confirmation and reset codes) are printed to the log instead of sent, and a throw-away token key is used.
Address search needs Photon: `docker run -p 2322:2322 -e COUNTRY_CODE=np rtuszik/photon-docker` (and `-p 2323:2322 -e COUNTRY_CODE=au` for Australia).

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
3. `docker compose up -d --build`. The first start downloads the address search data (Australia takes a while).
4. `BASE_URL=https://api.yourdomain python3 smoke_test.py`
5. Build the app with `--dart-define=API_BASE_URL=https://api.yourdomain`.

## How offline sync works

Every change on the phone is written to its local database at once and queued. The sync engine uploads the queue, then
downloads every row changed after its cursor (one server-wide version number orders all changes). Changes are field patches,
so two phones editing different fields of a stop both win; for the same field the later upload wins; a delete always wins.
A download never undoes an edit that is still queued. Refused changes are listed (banner) with Retry and Discard.
Sync runs on every change (after 2 s), every minute, on app start and resume, and when the network returns; the phone beeps
and vibrates when the connection drops or comes back.

## Milestone 1 limits

- The map needs a connection the first time an area is viewed (MapLibre caches what was seen). Downloadable offline map packs come with navigation in milestone 3.
- Search needs a connection. Offline, the driver can type an address (saved without a position) or drop a pin on cached map.
- Nepal: few houses are numbered in OpenStreetMap, so most searches match a street or area. Those stops are marked **Confirm location** and the driver sets the pin.
- Accounts: e-mail confirmation is asked but not required yet; it becomes required for the free trial in milestone 3. Account deletion arrives with the store work in milestone 4.
