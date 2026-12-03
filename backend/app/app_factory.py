"""Create and configure the FastAPI application."""

from fastapi import FastAPI

from app.api.router import api_router
from app.core.config import settings


def create_app() -> FastAPI:
    """Build the application and register its API routes."""
    application = FastAPI(
        title=settings.app_name,
        version=settings.app_version,
    )
    application.include_router(api_router, prefix=settings.api_prefix)
    return application
