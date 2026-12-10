import json
import os
from pathlib import Path

import pytest
from fastapi.testclient import TestClient

from routine import DATA_PATH, load_data

REPO_ROOT = Path(__file__).resolve().parents[2]
APP_ASSET_PATH = REPO_ROOT / "assets" / "data" / "exercises.json"


@pytest.fixture
def client(tmp_path, monkeypatch):
    monkeypatch.delenv("DATABASE_URL", raising=False)
    monkeypatch.setenv("WARMUP_DB_PATH", str(tmp_path / "test.db"))
    from main import app

    with TestClient(app) as c:
        yield c


@pytest.fixture(params=["sqlite", "postgres"])
def db_client(request, tmp_path, monkeypatch):
    """기록 API는 두 저장소에서 똑같이 동작해야 한다.

    Postgres는 `TEST_DATABASE_URL`이 있을 때만 돌린다.
    테이블을 지우므로 배포 DB 주소는 넣지 않는다.
    """
    if request.param == "sqlite":
        monkeypatch.delenv("DATABASE_URL", raising=False)
        monkeypatch.setenv("WARMUP_DB_PATH", str(tmp_path / "test.db"))
    else:
        url = os.environ.get("TEST_DATABASE_URL")
        if not url:
            pytest.skip("TEST_DATABASE_URL 없음")
        import psycopg

        with psycopg.connect(url) as conn:
            conn.execute("DROP TABLE IF EXISTS session")
        monkeypatch.setenv("DATABASE_URL", url)
        monkeypatch.delenv("DATABASE_URL_UNPOOLED", raising=False)
    from main import app

    with TestClient(app) as c:
        yield c


# ---------- 데이터 ----------


def test_app_asset_matches_server_data():
    """앱 내장 루틴(assets)과 서버 데이터가 같은지 확인."""
    assert json.loads(APP_ASSET_PATH.read_text("utf-8")) == json.loads(DATA_PATH.read_text("utf-8"))


def test_data_has_8_common_and_2_steps_per_area():
    data = load_data()
    commons = [s for s in data["steps"] if s["type"] == "common"]
    assert len(commons) == 8
    for area in data["areas"]:
        area_steps = [s for s in data["steps"] if s["area"] == area["id"]]
        assert len(area_steps) >= 2, area["id"]
        assert all(area["id"] in s["uses"] for s in area_steps)


def test_step_ids_unique():
    ids = [s["id"] for s in load_data()["steps"]]
    assert len(ids) == len(set(ids))


def test_no_forbidden_wording():
    text = DATA_PATH.read_text("utf-8")
    for word in ("치료", "부상 방지", "예방"):
        assert word not in text


# ---------- GET /health, /areas ----------


def test_health(client):
    assert client.get("/health").json() == {"status": "ok"}


def test_areas(client):
    ids = [a["id"] for a in client.get("/areas").json()["areas"]]
    assert ids == ["ankle", "knee", "thigh", "calf", "waist", "shoulder"]


# ---------- GET /routines ----------


def test_routine_default_is_common_only(client):
    body = client.get("/routines").json()
    assert len(body["steps"]) == 8
    assert all(s["type"] == "common" for s in body["steps"])
    assert body["notices"] == []
    assert 300 <= body["total_seconds"] <= 360
    assert "uses" not in body["steps"][0]


def test_routine_stiff_adds_area_steps(client):
    body = client.get("/routines", params={"stiff": "ankle,knee"}).json()
    area_steps = [s for s in body["steps"] if s["type"] == "area"]
    assert [s["area"] for s in area_steps] == ["ankle", "ankle", "knee", "knee"]
    assert body["total_seconds"] <= 360
    assert body["total_seconds"] == sum(s["seconds"] for s in body["steps"])


def test_routine_pain_skips_steps_and_adds_notice(client):
    body = client.get("/routines", params={"pain": "waist"}).json()
    ids = [s["id"] for s in body["steps"]]
    assert "waist_circle" not in ids
    assert all(s["type"] == "common" for s in body["steps"])
    assert [n["area"] for n in body["notices"]] == ["waist"]


def test_routine_pain_wins_over_stiff(client):
    body = client.get("/routines", params={"stiff": "knee", "pain": "knee"}).json()
    assert all(s["area"] != "knee" for s in body["steps"])
    assert [n["area"] for n in body["notices"]] == ["knee"]


def test_routine_area_step_using_pain_area_is_skipped(client):
    # 종아리 보강 중 발끝·뒤꿈치 걷기는 발목도 쓰므로 발목 통증이면 빠진다
    body = client.get("/routines", params={"stiff": "calf", "pain": "ankle"}).json()
    ids = [s["id"] for s in body["steps"]]
    assert "calf_stretch" in ids
    assert "toe_heel_walk" not in ids
    assert "jog" not in ids and "heel_raise" not in ids


def test_routine_all_stiff_stays_within_6_minutes(client):
    body = client.get("/routines", params={"stiff": "ankle,knee,thigh,calf,waist,shoulder"}).json()
    assert body["total_seconds"] <= 360
    assert all(s["seconds"] >= 20 for s in body["steps"])
    for area in ("ankle", "knee", "thigh", "calf", "waist", "shoulder"):
        assert any(s["area"] == area for s in body["steps"])


def test_routine_tolerates_spaces_and_duplicates(client):
    body = client.get("/routines", params={"stiff": " ankle , ankle,,"}).json()
    assert [s["area"] for s in body["steps"] if s["type"] == "area"] == ["ankle", "ankle"]


def test_routine_unknown_area_is_400(client):
    res = client.get("/routines", params={"stiff": "elbow"})
    assert res.status_code == 400
    assert "elbow" in res.json()["detail"]


# ---------- POST /sessions ----------

SESSION = {
    "match_time": "2026-12-11T19:00",
    "stiff": ["ankle"],
    "pain": [],
    "total_seconds": 330,
    "completed_at": "2026-12-11T18:55",
}


def test_create_session(db_client):
    res = db_client.post("/sessions", json=SESSION, headers={"X-Device-Id": "device-1"})
    assert res.status_code == 201
    first = res.json()["id"]
    res = db_client.post("/sessions", json=SESSION, headers={"X-Device-Id": "device-1"})
    second = res.json()["id"]
    assert second == first + 1


def test_create_session_without_match_time(db_client):
    body = {k: v for k, v in SESSION.items() if k != "match_time"}
    res = db_client.post("/sessions", json=body, headers={"X-Device-Id": "device-1"})
    assert res.status_code == 201


def test_create_session_requires_device_id(db_client):
    assert db_client.post("/sessions", json=SESSION).status_code == 422


def test_list_sessions_returns_own_device_newest_first(db_client):
    me = {"X-Device-Id": "device-me"}
    db_client.post("/sessions", json=SESSION, headers=me)
    later = {**SESSION, "stiff": [], "pain": ["waist"], "completed_at": "2026-12-12T18:55"}
    db_client.post("/sessions", json=later, headers=me)
    db_client.post("/sessions", json=SESSION, headers={"X-Device-Id": "someone-else"})

    sessions = db_client.get("/sessions", headers=me).json()["sessions"]
    assert len(sessions) == 2
    assert sessions[0]["pain"] == ["waist"]
    assert sessions[0]["completed_at"].startswith("2026-12-12T18:55")
    assert sessions[1]["stiff"] == ["ankle"]
    assert sessions[1]["match_time"].startswith("2026-12-11T19:00")
    assert set(sessions[0]) == {
        "id",
        "match_time",
        "stiff",
        "pain",
        "total_seconds",
        "completed_at",
    }


def test_list_sessions_empty_and_limit(db_client):
    me = {"X-Device-Id": "device-new"}
    assert db_client.get("/sessions", headers=me).json() == {"sessions": []}
    for _ in range(3):
        db_client.post("/sessions", json=SESSION, headers=me)
    assert len(db_client.get("/sessions", params={"limit": 2}, headers=me).json()["sessions"]) == 2


def test_list_sessions_requires_device_id(db_client):
    assert db_client.get("/sessions").status_code == 422


def test_create_session_validates_body(client):
    headers = {"X-Device-Id": "device-1"}
    bad_area = {**SESSION, "stiff": ["elbow"]}
    assert client.post("/sessions", json=bad_area, headers=headers).status_code == 422
    body = {k: v for k, v in SESSION.items() if k != "completed_at"}
    assert client.post("/sessions", json=body, headers=headers).status_code == 422


def test_routine_demo_combo(client):
    """시연 조합: 발목 뻐근 + 허리 아픔 (docs/SCENARIOS.md)."""
    body = client.get("/routines", params={"stiff": "ankle", "pain": "waist"}).json()
    types = [s["type"] for s in body["steps"]]
    assert types.count("common") == 7 and types.count("area") == 2
    assert body["total_seconds"] == 330


# ---------- 서버·앱 공통 케이스 (test/fixtures/routine_cases.json) ----------

ROUTINE_CASES = json.loads(
    (REPO_ROOT / "test" / "fixtures" / "routine_cases.json").read_text("utf-8")
)["cases"]


@pytest.mark.parametrize("case", ROUTINE_CASES, ids=[c["name"] for c in ROUTINE_CASES])
def test_routine_matches_shared_fixture(client, case):
    params = {}
    if case["stiff"]:
        params["stiff"] = ",".join(case["stiff"])
    if case["pain"]:
        params["pain"] = ",".join(case["pain"])
    body = client.get("/routines", params=params).json()
    assert body["total_seconds"] == case["expected"]["total_seconds"]
    assert [[s["id"], s["seconds"]] for s in body["steps"]] == case["expected"]["steps"]
    assert [n["area"] for n in body["notices"]] == case["expected"]["notices"]
