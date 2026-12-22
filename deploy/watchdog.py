#!/usr/bin/env python3
"""Uptime alert: checks the public health URL and e-mails Alerts__Email when it goes down and when it recovers.

Run from cron every 5 minutes on the server, e.g.
  */5 * * * * /usr/bin/python3 /opt/apps/route/deploy/watchdog.py https://route.nephoenix.com
It reads the SMTP settings and Alerts__Email from deploy/.env, and keeps its state next to this file.
Two failed checks in a row (10 minutes) count as down, so a restart does not send an alert.
This cannot report the whole server being off; pair it with an outside monitor for that.
"""
import json, os, smtplib, ssl, sys, urllib.request
from email.message import EmailMessage
from datetime import datetime, timezone

HERE = os.path.dirname(os.path.abspath(__file__))
URL = (sys.argv[1] if len(sys.argv) > 1 else "https://route.nephoenix.com").rstrip("/") + "/health"
STATE = os.path.join(HERE, ".watchdog-state.json")

def env():
    vals = {}
    with open(os.path.join(HERE, ".env")) as f:
        for line in f:
            line = line.strip()
            if line and not line.startswith("#") and "=" in line:
                k, v = line.split("=", 1)
                vals[k.strip()] = v.strip()
    return vals

def healthy():
    try:
        with urllib.request.urlopen(urllib.request.Request(URL, headers={"user-agent": "route-watchdog"}), timeout=20) as r:
            return r.status == 200 and json.loads(r.read()).get("status") == "ok", f"HTTP {r.status}"
    except Exception as e:
        return False, str(e)[:300]

def send(cfg, subject, body):
    to = cfg.get("Alerts__Email", "")
    if not to or cfg.get("Smtp__Disabled", "").lower() == "true" or not cfg.get("Smtp__Host"):
        print(subject, "-", body); return
    msg = EmailMessage()
    msg["From"], msg["To"], msg["Subject"] = cfg.get("Smtp__From", cfg.get("Smtp__User", "")), to, subject
    msg.set_content(body)
    with smtplib.SMTP(cfg["Smtp__Host"], int(cfg.get("Smtp__Port", "587")), timeout=30) as s:
        if cfg.get("Smtp__UseSsl", "true").lower() == "true": s.starttls(context=ssl.create_default_context())
        if cfg.get("Smtp__User"): s.login(cfg["Smtp__User"], cfg.get("Smtp__Password", ""))
        s.send_message(msg)

def main():
    state = {"fails": 0, "down": False, "since": None}
    if os.path.exists(STATE):
        with open(STATE) as f: state.update(json.load(f))
    ok, detail = healthy()
    now = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M UTC")
    if ok:
        if state["down"]:
            send(env(), "Route Optimizer is back up", f"{URL} answers again at {now}. It was down since {state['since']}.")
        state = {"fails": 0, "down": False, "since": None}
    else:
        state["fails"] += 1
        if state["fails"] == 1: state["since"] = now
        if state["fails"] >= 2 and not state["down"]:
            send(env(), "Route Optimizer is DOWN", f"{URL} has failed since {state['since']}.\nLast error: {detail}\n\n"
                 "On the server: cd /opt/apps/route/deploy && docker compose ps && docker compose logs --tail 100 api")
            state["down"] = True
    with open(STATE, "w") as f: json.dump(state, f)

if __name__ == "__main__":
    main()
