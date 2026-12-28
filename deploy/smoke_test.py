#!/usr/bin/env python3
"""End-to-end checks against a running API. Usage: BASE_URL=https://api.example.com python3 deploy/smoke_test.py
Creates a throw-away account (smoke-<random>@example.com). Needs only the Python standard library."""
import json, os, sys, time, uuid, urllib.parse, urllib.request, urllib.error

BASE = os.environ.get("BASE_URL", "http://localhost:5080").rstrip("/")
opener = urllib.request.build_opener(urllib.request.ProxyHandler({}) if "localhost" in BASE or "127.0.0.1" in BASE else urllib.request.ProxyHandler())
passed = failed = 0

def call(method, path, body=None, token=None, _tries=8):
    # The live server allows 20 sign-in calls per 5 minutes per IP; wait instead of failing.
    s, b = _call(method, path, body, token)
    while s == 429 and _tries > 0:
        time.sleep(30); _tries -= 1
        s, b = _call(method, path, body, token)
    return s, b

def _call(method, path, body=None, token=None):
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

def upload(path, fields, filename, content, token):
    """multipart/form-data POST with one file."""
    boundary = uuid.uuid4().hex
    parts = []
    for k, v in fields.items():
        parts.append(f'--{boundary}\r\nContent-Disposition: form-data; name="{k}"\r\n\r\n{v}\r\n'.encode())
    parts.append(f'--{boundary}\r\nContent-Disposition: form-data; name="file"; filename="{filename}"\r\nContent-Type: application/octet-stream\r\n\r\n'.encode() + content + b"\r\n")
    parts.append(f"--{boundary}--\r\n".encode())
    req = urllib.request.Request(BASE + path, data=b"".join(parts), method="POST")
    req.add_header("content-type", f"multipart/form-data; boundary={boundary}")
    req.add_header("authorization", "Bearer " + token)
    try:
        with opener.open(req, timeout=60) as r:
            raw = r.read(); return r.status, (json.loads(raw) if raw else None)
    except urllib.error.HTTPError as e:
        raw = e.read()
        try: return e.code, json.loads(raw)
        except Exception: return e.code, raw.decode(errors="replace")

def get_bytes(path, token):
    req = urllib.request.Request(BASE + path); req.add_header("authorization", "Bearer " + token)
    try:
        with opener.open(req, timeout=20) as r: return r.status, r.read()
    except urllib.error.HTTPError as e: return e.code, e.read()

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
# The free plan allows one phone, so this sign-in ends the one from registering. Carry on with the new one.
tok, refresh = b["accessToken"], b["refreshToken"]
s, b = call("GET", "/v1/me"); check("me needs a token", s == 401, b)
s, b = call("GET", "/v1/me", token=tok); check("me", s == 200 and b["email"] == email, b)
s, b = call("PATCH", "/v1/me", {"themeMode": "dark", "countryCode": "NP"}, tok); check("update profile", s == 200 and b["themeMode"] == "dark" and b["countryCode"] == "NP", b)
s, b = call("PATCH", "/v1/me", {"countryCode": "US"}, tok); check("unsupported country refused", s == 400, b)
s, b = call("POST", "/v1/me/confirm-email", {"code": "000000"}, tok); check("wrong confirmation code refused", s == 400, b)

s, b = call("POST", "/v1/auth/refresh", {"refreshToken": refresh}); check("refresh rotates", s == 200 and b["refreshToken"] != refresh, b)
lost_refresh = b["refreshToken"]
s, b = call("POST", "/v1/auth/refresh", {"refreshToken": refresh}); check("refresh retried after a lost answer", s == 200 and b["refreshToken"] != lost_refresh, b)
s, b = call("POST", "/v1/auth/refresh", {"refreshToken": b["refreshToken"]}); check("refresh again", s == 200, b)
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

# Voice: upload a recording, get text back (when a transcription server is set up), play it back.
clip, audio = mid(), b"RIFF fake m4a bytes " + os.urandom(2000)
s, b = upload(f"/v1/voice/{clip}/audio", {"routeId": r2, "durationMs": 4200}, "clip.m4a", audio, tok)
check("voice upload kept", s == 200 and b["status"] in ("done", "uploaded"), b)
if os.environ.get("EXPECT_TRANSCRIPT"):
    check("voice transcribed", b.get("status") == "done" and os.environ["EXPECT_TRANSCRIPT"] in b.get("transcript", ""), b)
s2, b2 = upload(f"/v1/voice/{clip}/audio", {"routeId": r2, "durationMs": 4200}, "clip.m4a", b"different", tok)
check("voice re-upload keeps the first recording", s2 == 200 and b2["status"] == b["status"] and b2["transcript"] == b["transcript"], b2)
s, got = get_bytes(f"/v1/voice/{clip}/audio", tok); check("voice playback returns the audio", s == 200 and got == audio, s)
s, got = get_bytes(f"/v1/voice/{clip}/audio", other); check("another account cannot play it", s == 404, s)
s, b = upload(f"/v1/voice/{mid()}/audio", {"routeId": r2, "durationMs": 1}, "clip.exe", b"x", tok); check("voice refuses other file types", s == 400, b)
s, b = upload(f"/v1/voice/{mid()}/audio", {"routeId": route, "durationMs": 1}, "clip.m4a", b"x", other); check("voice refuses another account's route", s == 400 and b["error"] == "forbidden", b)
vs = mid()
s, b = call("POST", "/v1/sync/push", {"mutations": [
    {"id": mid(), "entity": "stop", "op": "upsert", "entityId": vs, "fields": {"routeId": r2, "sequence": 9, "address": {"line1": "12 King St", "countryCode": "AU"}, "voiceClipId": clip}},
    {"id": mid(), "entity": "voice_clip", "op": "upsert", "entityId": clip, "fields": {"stopsCreated": True, "status": "pending"}},
]}, tok)
check("stops link to their recording", s == 200 and all(x["status"] == "applied" for x in b["results"]), b)
s, b = call("GET", "/v1/sync/pull?since=0", token=tok)
vc = [x for x in b["voiceClips"] if x["id"] == clip]
check("pull returns recordings", vc and vc[0]["hasAudio"] and vc[0]["stopsCreated"] and vc[0]["status"] != "pending" and vc[0]["durationMs"] == 4200, vc)
check("pull returns the stop's recording link", any(x["id"] == vs and x["voiceClipId"] == clip for x in b["stops"]), "")

# Milestone 3: directions, proof of delivery.
s, b = call("POST", "/v1/directions", {"countryCode": "AU", "from": {"lat": -33.9, "lng": 151.2}, "to": {"lat": -33.89, "lng": 151.21}}, tok)
check("directions answer (route, or 503 if Valhalla is not running)", (s == 200 and len(b["maneuvers"]) > 0) or (s == 503 and b["error"] == "directions_unavailable"), b)
photo, sig = mid(), mid()
s, b = upload(f"/v1/pod/{photo}", {"stopId": vs, "kind": "photo"}, "p.jpg", b"\xff\xd8\xff fake jpeg", tok); check("proof photo upload", s == 204, b)
s, b = upload(f"/v1/pod/{photo}", {"stopId": vs, "kind": "photo"}, "p.jpg", b"\xff\xd8\xff fake jpeg", tok); check("proof photo retry is accepted", s == 204, b)
s, b = upload(f"/v1/pod/{sig}", {"stopId": vs, "kind": "signature"}, "s.png", b"\x89PNG fake", tok); check("signature upload", s == 204, b)
s, b = upload(f"/v1/pod/{mid()}", {"stopId": vs, "kind": "photo"}, "p.jpg", b"x", other); check("another account cannot attach to this stop", s == 404, b)
s, got = get_bytes(f"/v1/pod/{photo}", tok); check("proof photo download", s == 200 and got.startswith(b"\xff\xd8"), s)
s, got = get_bytes(f"/v1/pod/{photo}", other); check("another account cannot see the photo", s == 404, s)
s, b = call("POST", "/v1/sync/push", {"mutations": [
    {"id": mid(), "entity": "stop", "op": "upsert", "entityId": vs, "fields": {"status": "delivered", "completedAt": "2026-12-24T03:15:00Z", "completedLat": -33.9, "completedLng": 151.2, "podPhotos": [photo], "podSignature": sig, "podSignedBy": "Jane", "podNotes": "Left with neighbour"}},
    {"id": mid(), "entity": "stop", "op": "upsert", "entityId": vs, "fields": {"failureReason": "lost_in_space"}},
]}, tok)
check("delivered with proof syncs; unknown failure reason refused", s == 200 and [x["status"] for x in b["results"]] == ["applied", "rejected"], b)
s, b = call("GET", "/v1/sync/pull?since=0", token=tok)
x = next((x for x in b["stops"] if x["id"] == vs), {})
check("pull returns the proof", x.get("status") == "delivered" and x.get("podPhotos") == [photo] and x.get("podSignature") == sig and x.get("podSignedBy") == "Jane", x)

# Plans and driver-to-driver transfer.
s, b = call("GET", "/v1/billing/status", token=tok); check("free plan by default", s == 200 and b["status"]["plan"] == "free" and b["status"]["stopsPerRoute"] == 10, b)
r3 = mid(); muts = [{"id": mid(), "entity": "route", "op": "upsert", "entityId": r3, "fields": {"name": "Cap", "routeDate": "2026-12-25"}}]
cap_ids = [mid() for _ in range(11)]
muts += [{"id": mid(), "entity": "stop", "op": "upsert", "entityId": sid, "fields": {"routeId": r3, "sequence": i, "address": {"line1": f"{i} King St", "countryCode": "AU"}, "lat": -33.9, "lng": 151.2 + i / 1000}} for i, sid in enumerate(cap_ids)]
s, b = call("POST", "/v1/sync/push", {"mutations": muts}, tok)
st = [x["status"] for x in b["results"]]
check("free plan stops at 10 stops per route", st.count("applied") == 11 and b["results"][-1]["error"] == "plan_limit", b["results"][-1])
s, b = call("POST", "/v1/transfers", {"stopIds": cap_ids[:2]}, tok); check("transfer needs Standard", s == 402 and b["error"] == "plan_required", b)
s, b = call("POST", "/v1/billing/google", {"productId": "standard_monthly", "purchaseToken": "test:standard:" + mid()}, tok)
if s == 503: print("  (skipped plan purchase checks: test purchases are only on in Development)")
else:
    check("Standard purchase verified", s == 200 and b["plan"] == "standard" and b["stopsPerRoute"] is None and b["canTransfer"], b)
    s, b = call("POST", "/v1/transfers", {"stopIds": cap_ids[:2], "note": "Two for Bondi"}, tok); code = (b or {}).get("code", "")
    check("transfer created", s == 200 and len(code) == 8 and b["count"] == 2, b)
    s, b = call("GET", f"/v1/transfers/{code.lower()}", token=other); check("receiver sees the preview", s == 200 and b["count"] == 2 and b["note"] == "Two for Bondi", b)
    s, b = call("GET", f"/v1/transfers/{code}", token=tok); check("sender cannot receive own transfer", s == 400, b)
    s, b = call("POST", f"/v1/transfers/{code}/accept", {"routeName": "From a friend"}, other); new_route = (b or {}).get("routeId")
    check("receiver accepts", s == 200 and b["count"] == 2, b)
    s, b = call("POST", f"/v1/transfers/{code}/accept", {}, other); check("a code works once", s == 409 and b["error"] == "transfer_used", b)
    s, b = call("GET", "/v1/sync/pull?since=0", token=tok)
    gone = {x["id"] for x in b["stops"] if x["deleted"]}
    check("sender's stops leave their route", set(cap_ids[:2]) <= gone, "")
    s, b = call("GET", "/v1/sync/pull?since=0", token=other)
    got = [x for x in b["stops"] if x.get("routeId") == new_route and not x["deleted"]]
    check("receiver gets the stops with their details", len(got) == 2 and got[0]["address"]["line1"] == "0 King St" and got[0]["lat"] == -33.9, got)
    s, raw = get_bytes(f"/t/{code}", tok); check("share link page", s == 200 and code.encode() in raw, s)
s, b = call("POST", "/v1/billing/google/notify?secret=wrong", {"message": {"data": ""}}); check("store notifications need the secret", s == 401, b)

s, b = call("POST", "/v1/auth/logout", {"refreshToken": new_refresh}); check("logout", s == 204, b)

# Crash reports (kept on our own server).
crash = {"appVersion": "smoke", "platform": "smoke-test", "message": "Smoke test error 123", "stack": "#0 main (smoke.dart:1)", "fatal": False}
s, b = call("POST", "/v1/diagnostics/crash", crash); check("crash report from a signed-out phone", s == 204, b)
s, b = call("POST", "/v1/diagnostics/crash", crash, tok); check("crash report from a signed-in phone", s == 204, b)
s, b = call("POST", "/v1/diagnostics/crash", {**crash, "message": ""}); check("empty crash report refused", s == 400, b)

# Account deletion (Google Play requires it in the app and on the web) and the privacy page.
def form_post(path, fields):
    req = urllib.request.Request(BASE + path, data=urllib.parse.urlencode(fields).encode(), method="POST")
    req.add_header("content-type", "application/x-www-form-urlencoded")
    try:
        with opener.open(req, timeout=20) as r: return r.status
    except urllib.error.HTTPError as e: return e.code
def plain_get(path):
    try:
        with opener.open(urllib.request.Request(BASE + path), timeout=20) as r: return r.status, r.read()
    except urllib.error.HTTPError as e: return e.code, b""
s, raw = plain_get("/privacy"); check("privacy policy page", s == 200 and b"privacy policy" in raw.lower(), s)
s, raw = plain_get("/delete-account"); check("delete-account page", s == 200 and b"<form" in raw, s)
gone_email = f"smoke-del-{uuid.uuid4().hex[:10]}@example.com"
s, b = call("POST", "/v1/auth/register", {"email": gone_email, "password": "password123", "countryCode": "NP"}); gone_tok = b["accessToken"]
s, b = call("POST", "/v1/me/delete", {"password": "wrongpass1"}, gone_tok); check("delete account needs the password", s == 401, b)
s, b = call("POST", "/v1/me/delete", {"password": "password123"}, gone_tok); check("delete account in the app", s == 204, b)
s, b = call("POST", "/v1/auth/login", {"email": gone_email, "password": "password123"}); check("deleted account can't sign in", s == 401, b)
s, b = call("POST", "/v1/auth/register", {"email": gone_email, "password": "password123", "countryCode": "NP"}); check("e-mail free again after deletion", s == 200, b)
check("web delete refuses a wrong password", form_post("/delete-account", {"email": gone_email, "password": "wrongpass1", "confirm": "yes"}) == 401)
check("web delete", form_post("/delete-account", {"email": gone_email, "password": "password123", "confirm": "yes"}) == 200)
s, b = call("POST", "/v1/auth/login", {"email": gone_email, "password": "password123"}); check("web-deleted account can't sign in", s == 401, b)
# Clean up this run's main test account too, so the live database keeps no test users.
s, b = call("POST", "/v1/auth/login", {"email": email, "password": "password123"})
if s == 200: call("POST", "/v1/me/delete", {"password": "password123"}, b["accessToken"])
s, b = call("POST", "/v1/auth/login", {"email": "other-" + email, "password": "password123"})
if s == 200: call("POST", "/v1/me/delete", {"password": "password123"}, b["accessToken"])

print(f"\n{passed} passed, {failed} failed")
sys.exit(1 if failed else 0)
