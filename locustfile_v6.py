"""CS361 V6 benchmark. Single-process Locust only.
Default: read-only. Mixed mode requires five authorized test sessions.
No JWT signing keys, AWS credentials, or tokens are logged.
"""
import itertools
import json
import os
import random
import re
import sys
from datetime import date, datetime, timedelta
from pathlib import Path
from uuid import uuid4
from urllib.parse import urlsplit

from locust import HttpUser, LoadTestShape, between, task
from locust.exception import StopUser

MODE = os.getenv("CS361_LOADTEST_MODE", "read").lower()
if MODE not in {"read", "mixed"}:
    raise ValueError("CS361_LOADTEST_MODE must be read or mixed")

HOST = os.getenv("CS361_TEST_HOST", "https://i1125qz211.execute-api.us-east-1.amazonaws.com").rstrip("/")
parsed = urlsplit(HOST)
if parsed.scheme != "https" or not parsed.hostname or parsed.username or parsed.password or parsed.query or parsed.fragment or parsed.path:
    raise ValueError("CS361_TEST_HOST must be an HTTPS origin")

DETAIL_IDS = ["107", "214", "215", "301", "302", "303", "304", "305", "314", "315", "316"]
BOOKABLE_ROOMS = ["214", "215", "301", "302", "303", "304", "305", "314", "315", "316"]
RUN_ID = os.getenv("CS361_RUN_ID", uuid4().hex[:10])
if not re.fullmatch(r"[a-z0-9]{10}", RUN_ID):
    raise ValueError("CS361_RUN_ID must be 10 lowercase letters/digits")
MAX_DAYS = 60
SESSIONS = {}
RUN_START_DATE = None

if MODE == "mixed":
    if os.getenv("CS361_ALLOW_WRITES") != "YES" or not os.getenv("CS361_TEST_HOST"):
        raise ValueError("Mixed mode requires explicit test host and CS361_ALLOW_WRITES=YES")
    RUN_START_DATE = date.fromisoformat(os.environ["CS361_LOADTEST_START_DATE"])
    if RUN_START_DATE <= date.today():
        raise ValueError("Booking test start date must be in the future")
    SESSIONS = json.loads(Path(os.environ["CS361_TEST_SESSIONS"]).read_text(encoding="utf-8-sig"))
    if not isinstance(SESSIONS, dict) or not 1 <= len(SESSIONS) <= 5:
        raise ValueError("Expected 1-5 authorized test account sessions")
    if any(not isinstance(t, str) or not re.fullmatch(r"[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+", t) for t in SESSIONS.values()):
        raise ValueError("Use session_token values only")
    if len(set(SESSIONS.values())) != len(SESSIONS):
        raise ValueError("Expected distinct session tokens")

_user_sequence = itertools.count()
_booking_sequence = itertools.count()


def new_booking_payload():
    if MODE != "mixed":
        raise RuntimeError("Writes disabled")
    sequence = next(_booking_sequence)
    room = BOOKABLE_ROOMS[sequence % len(BOOKABLE_ROOMS)]
    slot_index = sequence // len(BOOKABLE_ROOMS)
    day_offset, slot_in_day = divmod(slot_index, 16)
    if day_offset >= MAX_DAYS:
        raise StopUser("Reserved test date range exhausted")
    start = datetime.combine(RUN_START_DATE + timedelta(days=day_offset), datetime.min.time()) + timedelta(hours=9, minutes=30 * slot_in_day)
    end = start + timedelta(minutes=30)
    return {
        "roomNumber": room,
        "purpose": f"LOADTEST-CS361-RUN-{RUN_ID}-{sequence:06d}",
        "participants": 1,
        "date": start.date().isoformat(),
        "startTime": start.strftime("%H:%M"),
        "endTime": end.strftime("%H:%M"),
        "note": "CS361 template-based Locust load test",
    }


class TeamUser(HttpUser):
    host = HOST
    wait_time = between(1, 3)

    def on_start(self):
        if self.host.rstrip("/") != HOST:
            raise StopUser("Configured host does not match CS361_TEST_HOST")
        if MODE == "mixed":
            self.token = list(SESSIONS.values())[next(_user_sequence) % len(SESSIONS)]

    @task(4)
    def list_page(self):
        self.client.get("/rooms", name="GET /rooms", timeout=30, allow_redirects=False)

    @task(4)
    def detail_page(self):
        room = random.choice(DETAIL_IDS)
        self.client.get(f"/rooms/{room}", name="GET /rooms/{room_number}", timeout=30, allow_redirects=False)

    if MODE == "mixed":
        @task(2)
        def save(self):
            payload = new_booking_payload()
            with self.client.post(
                "/bookings", json=payload,
                headers={"Cookie": f"session_token={self.token}"},
                name="POST /bookings", catch_response=True,
                timeout=30, allow_redirects=False,
            ) as response:
                code = response.status_code
                if code == 201:
                    response.success()
                elif code == 409:
                    response.failure("HTTP 409 booking conflict")
                elif code >= 500:
                    response.failure(f"HTTP {code} server error")
                else:
                    response.failure(f"HTTP {code} unexpected response")


class StepLoad(LoadTestShape):
    steps = [(120, 10), (240, 20), (360, 40), (720, 80)]
    spawn_rate = 5

    def tick(self):
        for end, users in self.steps:
            if self.get_run_time() < end:
                return users, self.spawn_rate
        return None


def preflight():
    """Read-only permission check; never create a booking or print a token."""
    import requests
    if MODE != "mixed":
        print("Read mode: no session required")
        return
    for i, (username, token) in enumerate(SESSIONS.items(), 1):
        try:
            response = requests.get(HOST + "/me/permissions",
                headers={"Cookie": f"session_token={token}"},
                timeout=30, allow_redirects=False)
            if response.status_code != 200:
                raise ValueError(f"HTTP {response.status_code}")
            data = response.json()
            if data.get("user", {}).get("username") != username:
                raise ValueError("session identity mismatch")
            if not any(str(r.get("room_type_id")) == "3" and r.get("can_book") is True
                       for r in data.get("room_types", [])):
                raise ValueError("room type 3 booking permission missing")
        except Exception:
            raise SystemExit(f"Session {i}: preflight failed (check identity, expiry, permissions)")
        print(f"Session {i}: PASS")
    print(f"All {len(SESSIONS)} test sessions passed. No bookings created.")


if __name__ == "__main__":
    if sys.argv[1:] != ["--preflight"]:
        raise SystemExit("Use Locust CLI to run; use --preflight to check sessions")
    preflight()
else:
    print(f"[CS361] mode={MODE}; run_id={RUN_ID}; start_date={RUN_START_DATE}")
