# Venshop AI

**Venshop AI** is an AI-powered shopping intelligence product by **VENSELI**.

## Project principles
- Never invent prices, ratings, availability, or review facts.
- Clearly distinguish verified data from estimates and unavailable data.
- Keep integrations, business logic, API routes, and application startup separate.
- Keep secrets in environment variables; never commit real credentials.

## Repository layout
```
backend/
  app/
    api/              # API router composition and route handlers
    core/             # Settings, logging, and shared error handling
    services/         # Application services and business logic
    main.py           # ASGI entry point only
    app_factory.py    # FastAPI application construction
  tests/
frontend/             # React + Vite client (added in the frontend phase)
docs/
.github/workflows/    # Automated checks
```

## Backend quick start
From the repository root:

```bash
python -m venv .venv
# Activate the virtual environment, then:
pip install -r backend/requirements.txt
cp .env.example backend/.env
cd backend
uvicorn app.main:app --reload
```

Run the starter tests from `backend/` with `python -m pytest -q`.

Health check: `GET http://127.0.0.1:8000/api/v1/health`

Interactive API documentation: `http://127.0.0.1:8000/docs`

## Configuration
Copy `.env.example` to `backend/.env` for local development. Never commit `.env` or production secrets.

Available settings include `APP_NAME`, `APP_VERSION`, `API_PREFIX`, `ENVIRONMENT`, and `LOG_LEVEL`.

## Automated tests
GitHub Actions runs the backend test suite on pushes to `main` and Phase 1 branches, and on pull requests targeting `main`.

## Status
Backend foundation scaffold. Retailer integrations, authentication, AI workflows, database access, and the frontend will be added in separate modules and tested incrementally.
