# Taski — Task Management App

A full-stack task management application built with **Flutter** (mobile) and **FastAPI** (backend), backed by **PostgreSQL**.

## Architecture

```
taski/
├── backend/                  # FastAPI + PostgreSQL
│   ├── app/
│   │   ├── api/v1/          # Route handlers
│   │   ├── core/            # Config, security, DB
│   │   ├── models/          # SQLAlchemy ORM models
│   │   ├── schemas/         # Pydantic v2 schemas
│   │   ├── services/        # Business logic layer
│   │   ├── repositories/    # Data access layer
│   │   └── tests/           # pytest unit + integration
│   ├── alembic/             # DB migrations
│   ├── Dockerfile
│   └── render.yaml
├── mobile/                   # Flutter app
│   ├── lib/
│   │   ├── core/            # Theme, constants, DI
│   │   ├── features/
│   │   │   ├── auth/        # Login, register
│   │   │   ├── tasks/       # CRUD, filters
│   │   │   └── profile/     # User settings
│   │   └── shared/          # Widgets, utils
│   └── test/                # Unit + widget + integration tests
├── .github/
│   └── workflows/           # CI/CD pipelines
└── README.md
```

## Tech Stack

| Layer | Technology |
|---|---|
| Mobile | Flutter 3.24+, Dart 3.5+ |
| State Management | flutter_bloc 8.x + hydrated_bloc |
| HTTP Client | dio 5.x + retrofit |
| Local Storage | flutter_secure_storage, hive |
| DI | get_it + injectable |
| Backend | FastAPI 0.115+, Python 3.12 |
| ORM | SQLAlchemy 2.x (async) |
| DB | PostgreSQL 16 (Render managed) |
| Auth | JWT (python-jose) + bcrypt |
| Validation | Pydantic v2 |
| Migrations | Alembic |
| Hosting | Render (backend + DB) |
| CI/CD | GitHub Actions |
| Testing (BE) | pytest + httpx (async) |
| Testing (FE) | flutter_test + mocktail |

## Features

- **Authentication** — JWT-based register/login with refresh tokens
- **Task CRUD** — Create, read, update, delete tasks
- **Filtering** — By status, priority, category, search, due date
- **Pagination** — Efficient paginated task list
- **Bulk Operations** — Update multiple task statuses at once
- **Statistics** — Task stats by status/priority, overdue count
- **Profile** — User profile management, settings
- **Search** — Real-time debounced search
- **Offline Support** — Local cache with Hive when offline

## Prerequisites

- Flutter 3.24+ / Dart 3.5+
- Python 3.12+
- PostgreSQL 16 (or Docker)
- Docker (optional)

## Local Development Setup

### Backend

```bash
cd backend
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
# Edit .env with your DATABASE_URL and SECRET_KEY

# Run migrations
alembic upgrade head

# Start server
uvicorn app.main:app --reload --port 8000
```

API docs available at: http://localhost:8000/docs

### Flutter

```bash
cd mobile
flutter pub get
flutter run
```

## Running Tests

### Backend
```bash
cd backend
pytest app/tests/ -v --cov=app --cov-report=term-missing
```

### Flutter
```bash
cd mobile
flutter test
```

## Environment Variables

See `backend/.env.example` for all required variables.

## Deployment

Backend is deployed on [Render](https://render.com). See `backend/render.yaml` for configuration.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for branch naming conventions and commit message format.

## License

MIT
