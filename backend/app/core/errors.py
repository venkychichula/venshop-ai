"""Application-level errors and their HTTP representation."""

from fastapi import Request
from fastapi.responses import JSONResponse


class AppError(Exception):
    """Expected application error safe to return to an API client."""

    def __init__(
        self,
        message: str,
        *,
        status_code: int = 400,
        code: str = "application_error",
    ) -> None:
        super().__init__(message)
        self.message = message
        self.status_code = status_code
        self.code = code


async def app_error_handler(_: Request, exc: AppError) -> JSONResponse:
    """Return a predictable error shape without exposing internal details."""
    return JSONResponse(
        status_code=exc.status_code,
        content={
            "error": {
                "code": exc.code,
                "message": exc.message,
            }
        },
    )
