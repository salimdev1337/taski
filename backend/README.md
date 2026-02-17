# Taski Backend

FastAPI + PostgreSQL backend for the Taski task management app.

## Local Setup

```bash
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
pip install pydantic[email] aiosqlite

cp .env.example .env
# Edit .env with your DATABASE_URL and SECRET_KEY

alembic upgrade head
uvicorn app.main:app --reload --port 8000
```

## API Docs

Swagger UI: http://localhost:8000/docs
ReDoc: http://localhost:8000/redoc

## Environment Variables

| Variable | Description |
|---|---|
| `DATABASE_URL` | `postgresql+asyncpg://user:pass@host:5432/db` |
| `SECRET_KEY` | 32+ char secret (generate: `openssl rand -hex 32`) |
| `ALGORITHM` | JWT algorithm (default: `HS256`) |
| `ACCESS_TOKEN_EXPIRE_MINUTES` | Access token TTL (default: `30`) |
| `REFRESH_TOKEN_EXPIRE_DAYS` | Refresh token TTL (default: `7`) |
| `ENVIRONMENT` | `development` or `production` |
| `CORS_ORIGINS` | Comma-separated allowed CORS origins |

## Database Migrations

```bash
# Create a new migration
alembic revision --autogenerate -m "description"

# Apply migrations
alembic upgrade head

# Rollback one step
alembic downgrade -1
```

## Running Tests

```bash
pytest app/tests/ -v
pytest app/tests/ -v --cov=app --cov-report=term-missing
```

Tests use SQLite in-memory via `aiosqlite` — no PostgreSQL required.

## API Endpoints

### Auth

| Method | Endpoint | Auth | Description |
|---|---|---|---|
| POST | `/api/v1/auth/register` | ✗ | Register a new user |
| POST | `/api/v1/auth/login` | ✗ | Login and get tokens |
| POST | `/api/v1/auth/refresh` | ✗ | Refresh access token |
| GET | `/api/v1/auth/me` | ✓ | Get current user info |

### Tasks

| Method | Endpoint | Auth | Description |
|---|---|---|---|
| GET | `/api/v1/tasks` | ✓ | List tasks (filter, paginate) |
| POST | `/api/v1/tasks` | ✓ | Create a task |
| GET | `/api/v1/tasks/stats` | ✓ | Get task statistics |
| GET | `/api/v1/tasks/{id}` | ✓ | Get a specific task |
| PATCH | `/api/v1/tasks/{id}` | ✓ | Partially update a task |
| DELETE | `/api/v1/tasks/{id}` | ✓ | Delete a task |
| PATCH | `/api/v1/tasks/bulk-status` | ✓ | Bulk update task statuses |

### Query Parameters for GET /tasks

| Param | Type | Description |
|---|---|---|
| `status` | `todo\|in_progress\|done` | Filter by status |
| `priority` | `low\|medium\|high` | Filter by priority |
| `category` | `string` | Filter by category |
| `search` | `string` | Search in title (case-insensitive) |
| `page` | `int` | Page number (default: 1) |
| `size` | `int` | Page size (default: 20, max: 100) |

## Project Structure

```
backend/
├── app/
│   ├── api/v1/         # Route handlers
│   │   ├── auth.py
│   │   ├── tasks.py
│   │   └── router.py
│   ├── core/           # Config, security, database
│   │   ├── config.py   # pydantic-settings
│   │   ├── database.py # async SQLAlchemy engine
│   │   └── security.py # JWT, bcrypt
│   ├── models/         # SQLAlchemy ORM models
│   │   ├── base.py     # UUID + Timestamp mixins
│   │   ├── user.py
│   │   └── task.py
│   ├── schemas/        # Pydantic v2 I/O schemas
│   │   ├── auth.py
│   │   └── task.py
│   ├── repositories/   # Data access layer
│   │   ├── user_repository.py
│   │   └── task_repository.py
│   ├── services/       # Business logic
│   │   ├── auth_service.py
│   │   └── task_service.py
│   └── tests/          # pytest test suite
├── alembic/            # Migration scripts
├── .env.example
├── Dockerfile
├── pytest.ini
├── render.yaml
└── requirements.txt
```
