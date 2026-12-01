"""Tests for the Friday App.

Run from the repository root:

    python3 -m pytest app/tests -v
"""

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))

import pytest  # noqa: E402

from app.app import app as flask_app  # noqa: E402


@pytest.fixture()
def client():
    flask_app.config["TESTING"] = True
    with flask_app.test_client() as client:
        yield client


def test_home_returns_200_and_shows_version(client, monkeypatch):
    monkeypatch.setenv("APP_VERSION", "1.2.3")
    monkeypatch.setenv("GIT_SHA", "abc1234")
    response = client.get("/")
    assert response.status_code == 200
    assert b"1.2.3" in response.data
    assert b"abc1234" in response.data


def test_health_returns_ok_json(client, monkeypatch):
    monkeypatch.setenv("APP_VERSION", "1.2.3")
    monkeypatch.setenv("GIT_SHA", "abc1234")
    response = client.get("/health")
    assert response.status_code == 200
    assert response.is_json
    assert response.get_json() == {
        "status": "ok",
        "version": "1.2.3",
        "sha": "abc1234",
    }


def test_health_defaults_when_no_env_set(client, monkeypatch):
    monkeypatch.delenv("APP_VERSION", raising=False)
    monkeypatch.delenv("GIT_SHA", raising=False)
    response = client.get("/health")
    assert response.status_code == 200
    assert response.get_json()["version"] == "1.0.0"
    assert response.get_json()["sha"] == "dev"


def test_health_returns_503_when_forced_unhealthy(client, monkeypatch):
    monkeypatch.setenv("FORCE_UNHEALTHY", "1")
    response = client.get("/health")
    assert response.status_code == 503
    assert response.get_json()["status"] == "unhealthy"


def test_unknown_route_returns_404(client):
    response = client.get("/no-such-page")
    assert response.status_code == 404
