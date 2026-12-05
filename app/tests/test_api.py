
from unittest.mock import patch

from fastapi.testclient import TestClient

from app.src.main import app

client = TestClient(app)


def test_health_check():
    with patch("app.src.main.get_backend_type", return_value="postgres"):
        response = client.get("/healthz")

    assert response.status_code == 200

    data = response.json()

    assert data["status"] == "ok"
    assert data["db"] == "postgres"
    assert "ts" in data
