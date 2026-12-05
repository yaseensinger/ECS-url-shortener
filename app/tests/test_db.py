
from unittest.mock import MagicMock, patch

import psycopg2

from app.src import db


def test_postgres_backend(monkeypatch):
    # Reset cached backend between tests
    monkeypatch.setattr(db, "_backend", None)

    monkeypatch.setenv("DATABASE_URL", "postgresql://test:test@localhost/test")
    monkeypatch.delenv("TABLE_NAME", raising=False)

    # Mock PostgreSQL connection
    mock_connection = MagicMock()
    mock_cursor = MagicMock()

    mock_connection.cursor.return_value.__enter__.return_value = mock_cursor

    mock_cursor.fetchone.return_value = {
        "id": "abc12345",
        "url": "https://example.com",
        "clicks": 5,
    }

    with patch.object(psycopg2, "connect", return_value=mock_connection):

        # Initialise PostgreSQL backend
        assert db.get_backend_type() == "postgres"

        # Test saving a URL
        db.put_mapping("abc12345", "https://example.com")

        # Test retrieving a URL
        result = db.get_mapping("abc12345")

        assert result["id"] == "abc12345"
        assert result["url"] == "https://example.com"
        assert result["clicks"] == 5

        # Test incrementing clicks
        db.increment_clicks("abc12345")

    # Verify database operations were called
    assert mock_connection.cursor.call_count == 4

    monkeypatch.setattr(db, "_backend", None)
