# Venshop AI architecture

## Backend boundaries

- `app/main.py`: ASGI entry point; imports the application and exposes `app`.
- `app/app_factory.py`: constructs FastAPI, configures logging, registers error handling, and includes routers.
- `app/api/router.py`: combines route modules; no business logic.
- `app/api/routes/`: HTTP request/response handling only.
- `app/core/config.py`: centralized environment-backed settings.
- `app/core/logging.py`: shared application log configuration.
- `app/core/errors.py`: expected application errors and safe API responses.
- `app/services/`: business workflows, retailer adapters, pricing, AI orchestration, and persistence (added as each capability is implemented).

## API conventions

- All application API routes are mounted under the versioned prefix `/api/v1`.
- Expected application errors use a consistent `error.code` and `error.message` response.
- Unexpected internal errors must not expose stack traces, credentials, or implementation details to clients.

## Design rule

Do not grow a single giant `main.py`. Each feature should have a focused module with clear inputs/outputs and tests. Route handlers should call services; services should not depend on FastAPI request objects.

## Planned feature modules

- `services/catalog/`: product normalization and matching.
- `services/pricing/`: retailer price retrieval, provenance, and freshness.
- `services/ai/`: model gateway and shopping-assistant orchestration.
- `services/reviews/`: review ingestion and analysis.
- `services/memory/`: user preferences and shopping history.
- `integrations/retailers/`: retailer-specific API/adaptor implementations.
- `db/`: database session, repositories, and migrations.
