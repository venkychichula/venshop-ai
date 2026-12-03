"""Create and configure the FastAPI application."""

from fastapi import FastAPI

from app.api.router import api_router
from app.core.config import settings
from app.core.errors import AppError, app_error_handler
from app.core.logging import configure_logging


def create_app() -> FastAPI:
    """Build the application and register shared infrastructure."""
    configure_logging(settings.log_level)

    application = FastAPI(
        title=settings.app_name,
        version=settings.app_version,
    )
    application.add_exception_handler(AppError, app_error_handler)
    application.include_router(api_router, prefix=settings.api_prefix)
    return application
