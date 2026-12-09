import os
import pytest
from fastapi.testclient import TestClient

os.environ["DATABASE_URL"] = "sqlite:///./test_codeclash.db"
os.environ["JWT_SECRET_KEY"] = "test-secret-key-for-ci-only-32-chars"
os.environ["ADMIN_BOOTSTRAP_USERNAME"] = "admin"
os.environ["ADMIN_BOOTSTRAP_PASSWORD"] = "SuperSecurePass123!"

from app.main import app  # noqa: E402


@pytest.fixture(scope="module")
def client():
    with TestClient(app) as c:
        yield c
    if os.path.exists("test_codeclash.db"):
        os.remove("test_codeclash.db")


def test_health_and_installation_analytics(client):
    r = client.get("/api/v1/health")
    assert r.status_code == 200
    assert r.json()["status"] == "ok"

    reg = client.post(
        "/api/v1/installations/register",
        json={
            "installation_id": "11111111-2222-3333-4444-555555555555",
            "app_version": "1.3.0",
            "platform": "android",
            "os_version": "Android 15",
            "fcm_token": "fake-fcm-token-abc",
            "analytics_opt_out": False,
        },
    )
    assert reg.status_code == 200
    assert reg.json()["registered"] is True

    hb = client.post(
        "/api/v1/installations/heartbeat",
        json={
            "installation_id": "11111111-2222-3333-4444-555555555555",
            "app_version": "1.3.0",
            "platform": "android",
        },
    )
    assert hb.status_code == 200

    ev = client.post(
        "/api/v1/analytics/event",
        json={
            "installation_id": "11111111-2222-3333-4444-555555555555",
            "event_name": "arena_open",
            "properties": {"tab": "github"},
        },
    )
    assert ev.status_code == 200
    assert ev.json()["accepted"] is True


def test_admin_auth_announcements_updates_and_notifications(client):
    # Unauthenticated access rejected
    assert client.get("/api/v1/admin/analytics").status_code == 401

    login = client.post(
        "/api/v1/admin/login",
        json={"username": "admin", "password": "SuperSecurePass123!"},
    )
    assert login.status_code == 200
    token = login.json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    analytics = client.get("/api/v1/admin/analytics", headers=headers)
    assert analytics.status_code == 200
    assert analytics.json()["total_registered_installations"] >= 1

    # Create announcement
    ann = client.post(
        "/api/v1/admin/announcements",
        headers=headers,
        json={
            "title": "CODE CLASH 1.3.0 RELEASED",
            "summary": "GitHub Arena & Head-to-Head Comparisons are live.",
            "body": "Full release notes for CODE CLASH 1.3.0.",
            "category": "app_update",
            "priority": "high",
            "external_url": "https://github.com/venkatengineer/leetcode_ranker/releases",
            "internal_route": "github_arena",
            "version_tag": "1.3.0",
            "is_published": True,
        },
    )
    assert ann.status_code == 200
    ann_id = ann.json()["id"]

    # Public fetch & mark read
    pub = client.get("/api/v1/announcements")
    assert pub.status_code == 200
    assert any(a["id"] == ann_id for a in pub.json())

    read_resp = client.post(
        f"/api/v1/announcements/{ann_id}/read",
        json={"installation_id": "11111111-2222-3333-4444-555555555555"},
    )
    assert read_resp.status_code == 200

    # Notification requires explicit confirmation
    unconfirmed = client.post(
        "/api/v1/admin/notifications/send",
        headers=headers,
        json={
            "title": "Test",
            "body": "Body",
            "confirmed": False,
        },
    )
    assert unconfirmed.status_code == 400

    # Untrusted external URL rejected
    untrusted = client.post(
        "/api/v1/admin/notifications/send",
        headers=headers,
        json={
            "title": "Test",
            "body": "Body",
            "external_url": "https://evil.example.com/phish",
            "confirmed": True,
        },
    )
    assert untrusted.status_code == 400

    # Confirmed notification dispatch appears in /notifications/feed
    sent = client.post(
        "/api/v1/admin/notifications/send",
        headers=headers,
        json={
            "title": "ARENA LIVE",
            "body": "Check out the new season.",
            "category": "general",
            "audience": "all_active",
            "internal_route": "github_arena",
            "confirmed": True,
        },
    )
    assert sent.status_code == 200
    feed = client.get(
        "/api/v1/notifications/feed?installation_id=11111111-2222-3333-4444-555555555555"
    )
    assert feed.status_code == 200
    assert any(n["title"] == "ARENA LIVE" for n in feed.json())

    # Update release config & check semver comparison
    upd = client.put(
        "/api/v1/admin/updates",
        headers=headers,
        json={
            "latest_version": "1.4.0",
            "minimum_supported_version": "1.2.0",
            "release_title": "CODE CLASH 1.4.0",
            "release_notes": "New season brackets.",
            "github_release_url": "https://github.com/venkatengineer/leetcode_ranker/releases/tag/v1.4.0",
            "apk_download_url": "https://github.com/venkatengineer/leetcode_ranker/releases/download/v1.4.0/app-release.apk",
            "is_mandatory": False,
        },
    )
    assert upd.status_code == 200

    check_old = client.get("/api/v1/updates/check?version=1.3.0")
    assert check_old.status_code == 200
    assert check_old.json()["update_available"] is True
    assert check_old.json()["is_mandatory"] is False

    check_ancient = client.get("/api/v1/updates/check?version=1.1.0")
    assert check_ancient.status_code == 200
    assert check_ancient.json()["is_mandatory"] is True

    # Installation management + deactivation + audit logs
    insts = client.get("/api/v1/admin/installations", headers=headers)
    assert insts.status_code == 200
    assert len(insts.json()) >= 1

    deact = client.patch(
        "/api/v1/admin/installations/11111111-2222-3333-4444-555555555555/deactivate?active=false",
        headers=headers,
    )
    assert deact.status_code == 200
    assert deact.json()["is_active"] is False

    logs = client.get("/api/v1/admin/audit-logs", headers=headers)
    assert logs.status_code == 200
    assert any(l["action"] == "installation_status_changed" for l in logs.json())


def test_alembic_upgrade_head_on_clean_sqlite(tmp_path):
    from alembic import command
    from alembic.config import Config

    db_file = tmp_path / "alembic_test.db"
    cfg = Config("alembic.ini")
    os.environ["DATABASE_URL"] = f"sqlite:///{db_file}"
    cfg.set_main_option("sqlalchemy.url", f"sqlite:///{db_file}")
    command.upgrade(cfg, "head")
    assert db_file.exists()

