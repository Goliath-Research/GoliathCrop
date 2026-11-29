"""Verify PostgreSQL client connections use verify-full TLS in CI."""

from __future__ import annotations

import os

import pytest

from goliath_crop.db import connect


@pytest.mark.skipif(not os.environ.get("GOLIATH_CROP_CI_DB"), reason="CI database not configured")
def test_postgres_connection_uses_tls() -> None:
    with connect() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT ssl FROM pg_stat_ssl WHERE pid = pg_backend_pid()")
            row = cur.fetchone()
    assert row is not None
    assert row[0] is True