"""ASGI entry point.

Keep this file deliberately small. Application construction belongs in
app_factory.py; routes and business logic live in their own modules.
"""

from app.app_factory import create_app

app = create_app()
