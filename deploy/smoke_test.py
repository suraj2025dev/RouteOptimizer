#!/usr/bin/env python3
"""End-to-end checks against a running API. Usage: BASE_URL=https://api.example.com python3 deploy/smoke_test.py
Creates a throw-away account (smoke-<random>@example.com). Needs only the Python standard library."""
import json, os, sys, uuid, urllib.request, urllib.error

BASE = os.environ.get("BASE_URL", "http://localhost:5080").rstrip("/")
opener = urllib.request.build_opener(urllib.request.ProxyHandler({}) if "localhost" in BASE or "127.0.0.1" in BASE else urllib.request.ProxyHandler())
passed = failed = 0

def call(method, path, body=None, token=None):
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(BASE + path, data=data, method=method)
    req.add_header("content-type", "application/json")
    if token: req.add_header("authorization", "Bearer " + token)
    try:
        with opener.open(req, timeout=20) as r:
            raw = r.read()
            return r.status, (json.loads(raw) if raw else None)
    except urllib.error.HTTPError as e:
        raw = e.read()
        try: return e.code, json.loads(raw)
        except Exception: return e.code, raw.decode(errors="replace")

def check(name, cond, detail=""):
    global passed, failed
    if cond: passed += 1; print("  ok  ", name)
    else: failed += 1; print("  FAIL", name, detail)

def mid(): return str(uuid.uuid4())

print("API:", BASE)
s, b = call("GET", "/health"); check("health", s == 200 and b["status"] == "ok", b)

email = f"smoke-{uuid.uuid4().hex[:10]}@example.com"
s, b = call("POST", "/v1/auth/register", {"email": email, "password": "short"}); check("short password refused", s == 400 and b["error"] == "validation", b)
s, b = call("POST", "/v1/auth/register", {"email": "not-an-email", "password": "password123"}); check("bad e-mail refused", s == 400, b)
s, b = call("POST", "/v1/auth/register", {"email": email, "password": "password123", "countryCode": "AU", "displayName": "Smoke", "deviceName": "smoke"})
check("register", s == 200 and b["profile"]["countryCode"] == "AU" and not b["profile"]["emailConfirmed"], b)
tok, refresh = b["accessToken"], b["refreshToken"]
s, b = call("POST", "/v1/auth/register", {"email": email.upper(), "password": "password123"}); check("duplicate e-mail refused (case-insensitive)", s == 409, b)
s, b = call("POST", "/v1/auth/login", {"email": email, "password": "wrongpass1"}); check("wrong password refused", s == 401 and b["error"] == "invalid_credentials", b)
s, b = call("POST", "/v1/auth/login", {"email": email, "password": "password123"}); check("login", s == 200 and b["accessToken"], b)
s, b = call("GET", "/v1/me"); check("me needs a token", s == 401, b)
s, b = call("GET", "/v1/me", token=tok); check("me", s == 200 and b["email"] == email, b)
s, b = call("PATCH", "/v1/me", {"themeMode": "dark", "countryCode": "NP"}, tok); check("update profile", s == 200 and b["themeMode"] == "dark" and b["countryCode"] == "NP", b)
s, b = call("PATCH", "/v1/me", {"countryCode": "US"}, tok); check("unsupported country refused", s == 400, b)
s, b = call("POST", "/v1/me/confirm-email", {"code": "000000"}, tok); check("wrong confirmation code refused", s == 400, b)

s, b = call("POST", "/v1/auth/refresh", {"refreshToken": refresh}); check("refresh rotates", s == 200 and b["refreshToken"] != refresh, b)
new_refresh = b["refreshToken"]
s, b = call("POST", "/v1/auth/refresh", {"refreshToken": refresh}); check("re-used refresh token refused", s == 401, b)
s, b = call("POST", "/v1/auth/refresh", {"refreshToken": new_refresh}); check("re-use revoked the whole sign-in", s == 401, b)

s, b = call("GET", "/v1/sync/pull?since=0", token=tok)
check("pull: built-in stop types", s == 200 and sorted(t["name"] for t in b["stopTypes"]) == ["Delivery", "Pickup"], b)
cursor = b["cursor"]

route, stop, stop2, stype = mid(), mid(), mid(), mid()
m1, m2, m3, m4, m5 = mid(), mid(), mid(), mid(), mid()
push = {"mutations": [
    {"id": m1, "entity": "route", "op": "upsert", "entityId": route, "fields": {"name": "Monday", "routeDate": "2026-12-22"}},
    {"id": m2, "entity": "stop_type", "op": "upsert", "entityId": stype, "fields": {"name": "Business hours", "color": "#8e24aa", "defaultWindowStart": "09:00", "defaultWindowEnd": "17:00"}},
    {"id": m3, "entity": "stop", "op": "upsert", "entityId": stop, "fields": {"routeId": route, "stopTypeId": stype, "sequence": 0,
        "address": {"line1": "1 George St", "locality": "Sydney", "region": "NSW", "postcode": "2000", "countryCode": "AU"},
        "lat": -33.8688, "lng": 151.2093, "timeWindows": ["13:00-15:00", "09:00-11:00"], "packageLongitudinal": "rear", "packageSide": "left", "packageLevel": "shelf", "referenceNumber": "PKG-1"}},
    {"id": m4, "entity": "stop", "op": "upsert", "entityId": stop2, "fields": {"routeId": route, "lat": 5}},
    {"id": m5, "entity": "stop", "op": "upsert", "entityId": mid(), "fields": {"routeId": route, "timeWindows": ["11:00-09:00"]}},
]}
s, b = call("POST", "/v1/sync/push", push, tok)
st = {r["id"]: r for r in b["results"]} if s == 200 else {}
check("push applies valid changes", s == 200 and all(st[x]["status"] == "applied" for x in (m1, m2, m3)), b)
check("push rejects lat without lng", st.get(m4, {}).get("status") == "rejected", st.get(m4))
check("push rejects a backwards window", st.get(m5, {}).get("status") == "rejected", st.get(m5))
s, b = call("POST", "/v1/sync/push", push, tok)
check("retried upload answered, not re-applied", s == 200 and [r["status"] for r in b["results"]] == ["applied", "applied", "applied", "rejected", "rejected"], b)

s, b = call("GET", f"/v1/sync/pull?since={cursor}", token=tok)
stops = {x["id"]: x for x in b["stops"]}
check("pull returns the new route and stop", len(b["routes"]) == 1 and stop in stops and stop2 not in stops, b)
check("windows sorted", stops.get(stop, {}).get("timeWindows") == ["09:00-11:00", "13:00-15:00"], stops.get(stop))
check("location marked exact", stops.get(stop, {}).get("locationStatus") == "exact", stops.get(stop))
cursor = b["cursor"]

# Two phones edit different fields of the same stop: both survive.
s, _ = call("POST", "/v1/sync/push", {"mutations": [{"id": mid(), "entity": "stop", "op": "upsert", "entityId": stop, "fields": {"notes": "Gate 4"}}]}, tok)
s, _ = call("POST", "/v1/sync/push", {"mutations": [{"id": mid(), "entity": "stop", "op": "upsert", "entityId": stop, "fields": {"phone": "+61 400 000 000"}}]}, tok)
s, b = call("GET", f"/v1/sync/pull?since={cursor}", token=tok)
x = b["stops"][0] if b["stops"] else {}
check("field patches merge", x.get("notes") == "Gate 4" and x.get("phone") == "+61 400 000 000" and x.get("referenceNumber") == "PKG-1", x)

s, b = call("POST", "/v1/sync/push", {"mutations": [{"id": mid(), "entity": "stop_type", "op": "delete", "entityId": stype}]}, tok)
check("custom stop type deleted", b["results"][0]["status"] == "applied", b)
s, b = call("GET", f"/v1/sync/pull?since={cursor}", token=tok)
x = {s_["id"]: s_ for s_ in b["stops"]}.get(stop, {})
check("its stops fall back to no type", x.get("stopTypeId") is None, x)

s, b = call("POST", "/v1/sync/push", {"mutations": [{"id": mid(), "entity": "route", "op": "delete", "entityId": route}]}, tok)
s, b = call("POST", "/v1/sync/push", {"mutations": [{"id": mid(), "entity": "stop", "op": "upsert", "entityId": stop, "fields": {"notes": "late edit"}}]}, tok)
check("delete wins over a later edit", b["results"][0]["status"] == "rejected" and b["results"][0]["error"] == "deleted", b)
s, b = call("GET", f"/v1/sync/pull?since={cursor}", token=tok)
check("route delete removes its stops", any(x["id"] == stop and x["deleted"] for x in b["stops"]), b)

# Another account cannot touch these rows.
s, b = call("POST", "/v1/auth/register", {"email": "other-" + email, "password": "password123"})
other = b["accessToken"]
s, b = call("POST", "/v1/sync/push", {"mutations": [{"id": mid(), "entity": "route", "op": "upsert", "entityId": route, "fields": {"name": "hijack"}}]}, other)
check("another account is refused", b["results"][0]["error"] == "forbidden", b)
s, b = call("GET", "/v1/sync/pull?since=0", token=other)
check("another account sees only its own rows", len(b["routes"]) == 0 and len(b["stopTypes"]) == 2, b)

s, b = call("GET", "/v1/map/config", token=tok); check("map config", s == 200 and b["lightStyleUrl"].startswith("https://"), b)
s, b = call("GET", "/v1/geocode/search?q=george&country=AU", token=tok)
check("geocode answers (results, or 503 if Photon is not running)", s in (200, 503), b)
s, b = call("GET", "/v1/geocode/search?q=x&country=US", token=tok); check("geocode refuses other countries", s == 400, b)

# Milestone 2: breaks/zones/legs sync, import templates, optimiser.
r2 = mid()
brk = {"id": mid(), "durationMinutes": 30, "windowStart": "12:00", "windowEnd": "13:00"}
zone = {"id": mid(), "name": "North", "order": 0, "polygon": [[27.70, 85.30], [27.72, 85.30], [27.72, 85.33]]}
s, b = call("POST", "/v1/sync/push", {"mutations": [
    {"id": mid(), "entity": "route", "op": "upsert", "entityId": r2, "fields": {"name": "Plan", "routeDate": "2026-12-23", "breaks": [brk], "zones": [zone], "defaultDwellSeconds": 180}},
    {"id": mid(), "entity": "route", "op": "upsert", "entityId": r2, "fields": {"breaks": [{"id": mid(), "durationMinutes": 0, "windowStart": "12:00", "windowEnd": "13:00"}]}},
    {"id": mid(), "entity": "import_template", "op": "upsert", "entityId": mid(), "fields": {"name": "Depot sheet", "signature": "ref|name|address", "mapping": {"referenceNumber": 0, "recipientName": 1, "fullAddress": 2}}},
    {"id": mid(), "entity": "import_template", "op": "upsert", "entityId": mid(), "fields": {"signature": "x", "mapping": {"password": 0}}},
]}, tok)
check("breaks, zones and templates sync", s == 200 and [x["status"] for x in b["results"]] == ["applied", "rejected", "applied", "rejected"], b)
s, b = call("GET", "/v1/sync/pull?since=0", token=tok)
rr = [x for x in b["routes"] if x["id"] == r2]
check("pull returns breaks and zones", rr and rr[0]["breaks"][0]["durationMinutes"] == 30 and rr[0]["zones"][0]["name"] == "North" and rr[0]["defaultDwellSeconds"] == 180, rr)
check("pull returns import templates", len(b["importTemplates"]) == 1 and b["importTemplates"][0]["mapping"]["fullAddress"] == 2, b["importTemplates"])
opt = {"countryCode": "NP", "start": {"lat": 27.70, "lng": 85.30}, "endMode": "open", "startSeconds": 8 * 3600, "defaultDwellSeconds": 120,
       "stops": [{"id": mid(), "lat": 27.70, "lng": 85.30 + i * 0.01, "timeWindows": [], "orderPin": "none"} for i in range(1, 6)], "breaks": [], "zones": []}
s, b = call("POST", "/v1/optimize", opt, tok)
check("optimise", s == 200 and len(b["stops"]) == 5 and b["stops"][0]["sequence"] == 0, b)
s, b = call("POST", "/v1/optimize", dict(opt, stops=[]), tok); check("optimise refuses an empty route", s == 400, b)

s, b = call("POST", "/v1/auth/logout", {"refreshToken": new_refresh}); check("logout", s == 204, b)

print(f"\n{passed} passed, {failed} failed")
sys.exit(1 if failed else 0)
