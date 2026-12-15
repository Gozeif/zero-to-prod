import pytest
from fastapi.testclient import TestClient


@pytest.fixture
def client(tmp_path, monkeypatch):
    # Each test gets its own throwaway database file.
    monkeypatch.setattr("app.db.DB_PATH", str(tmp_path / "test.db"))
    from app.main import app

    with TestClient(app) as c:
        yield c


def test_health(client):
    r = client.get("/health")
    assert r.status_code == 200
    assert r.json() == {"status": "ok"}


def test_create_and_follow_link(client):
    r = client.post("/links", json={"url": "https://example.com/some/long/path"})
    assert r.status_code == 201
    code = r.json()["code"]
    assert len(code) == 6

    r = client.get(f"/{code}", follow_redirects=False)
    assert r.status_code == 307
    assert r.headers["location"] == "https://example.com/some/long/path"


def test_hits_are_counted(client):
    code = client.post("/links", json={"url": "https://example.com"}).json()["code"]
    for _ in range(3):
        client.get(f"/{code}", follow_redirects=False)
    assert client.get(f"/links/{code}").json()["hits"] == 3


def test_unknown_code_is_404(client):
    assert client.get("/nope42", follow_redirects=False).status_code == 404


def test_invalid_url_is_rejected(client):
    assert client.post("/links", json={"url": "not a url"}).status_code == 422
