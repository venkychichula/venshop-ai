"""Tests for the shared application error handler."""

import asyncio

from fastapi import Request

from app.core.errors import AppError, app_error_handler


def test_app_error_handler_returns_safe_error_payload() -> None:
    request = Request({"type": "http", "method": "GET", "path": "/"})
    response = asyncio.run(
        app_error_handler(
            request,
            AppError("Product could not be found", status_code=404, code="not_found"),
        )
    )

    assert response.status_code == 404
    assert response.body == (
        b'{"error":{"code":"not_found","message":"Product could not be found"}}'
    )
