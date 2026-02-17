# Taski — Task Management App

> A full-stack task management application built with **Flutter** (mobile) and **FastAPI** (backend), backed by **PostgreSQL**.

[![Backend CI](https://github.com/YOUR_USER/taski/actions/workflows/backend-ci.yml/badge.svg)](https://github.com/YOUR_USER/taski/actions/workflows/backend-ci.yml)
[![Flutter CI](https://github.com/YOUR_USER/taski/actions/workflows/flutter-ci.yml/badge.svg)](https://github.com/YOUR_USER/taski/actions/workflows/flutter-ci.yml)

---

## Architecture

```
taski/
├── backend/                  # FastAPI + PostgreSQL
│   ├── app/
│   │   ├── api/v1/          # Route handlers (auth, tasks)
│   │   ├── core/            # Config, security, DB
│   │   ├── models/          # SQLAlchemy ORM models
│   │   ├── schemas/         # Pydantic v2 schemas
│   │   ├── services/        # Business logic layer
│   │   ├── repositories/    # Data access layer
│   │   └── tests/           # pytest unit + integration
│   ├── alembic/             # DB migrations
│   ├── Dockerfile
│   └── render.yaml
├── mobile/                   # Flutter app (clean architecture)
│   ├── lib/
│   │   ├── core/            # Theme, constants, DI, network
│   │   ├── features/
│   │   │   ├── auth/        # data / domain / presentation
│   │   │   ├── tasks/       # data / domain / presentation
│   │   │   └── profile/     # presentation
│   │   ├── router/          # GoRouter configuration
│   │   └── shared/          # Widgets, utils
│   └── test/                # Unit + BLoC tests
├── .github/
│   └── workflows/           # backend-ci, flutter-ci, deploy
└── README.md
```

---

## Tech Stack

| Layer | Technology |
|---|---|
| Mobile | Flutter 3.24+, Dart 3.5+ |
| State Management | flutter_bloc 8.x |
| HTTP Client | dio 5.x |
| Local Storage | flutter_secure_storage, hive |
| DI | get_it + injectable |
| Navigation | go_router |
| Backend | FastAPI 0.115+, Python 3.12 |
| ORM | SQLAlchemy 2.x (async) |
| DB | PostgreSQL 16 (Render managed) |
| Auth | JWT + bcrypt |
| Validation | Pydantic v2 |
| Migrations | Alembic |
| Hosting | Render (backend + DB) |
| CI/CD | GitHub Actions |
| Testing (BE) | pytest + httpx (async) |
| Testing (FE) | flutter_test + mocktail |

---

## Features

| Feature | Details |
|---|---|
| Authentication | JWT register/login/refresh, secure token storage |
| Task CRUD | Create, read, update, delete with validation |
| Filtering | By status, priority, category, search, due date |
| Pagination | Efficient server-side pagination |
| Bulk Operations | Update multiple task statuses at once |
| Statistics | Total / by status / by priority / overdue count |
| Profile | User profile, sign out |
| Offline Support | Local Hive cache |

---

## Prerequisites

- Flutter 3.24+ / Dart 3.5+
- Python 3.12+
- PostgreSQL 16 (or Docker)

---

## Local Development Setup

### Backend

```bash
cd backend
python -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
pip install -r requirements.txt
pip install pydantic[email] aiosqlite   # dev extras

# Configure environment
cp .env.example .env
# Edit .env: set DATABASE_URL and SECRET_KEY

# Run database migrations
alembic upgrade head

# Start the API server (hot-reload)
uvicorn app.main:app --reload --port 8000
```

**API docs:** http://localhost:8000/docs

### Flutter

```bash
cd mobile
flutter pub get
flutter run
```

**Note:** Update `lib/core/constants/app_constants.dart` `baseUrl` to point to your backend.
- Android emulator: `http://10.0.2.2:8000`
- iOS simulator: `http://localhost:8000`
- Physical device: your machine's LAN IP

---

## Running Tests

### Backend

```bash
cd backend
source .venv/bin/activate
pytest app/tests/ -v --cov=app --cov-report=term-missing
```

Tests run on SQLite in-memory — no external DB required.

### Flutter

```bash
cd mobile
flutter analyze    # lint check
flutter test       # run all tests
```

---

## Environment Variables

| Variable | Description | Default |
|---|---|---|
| `DATABASE_URL` | PostgreSQL connection string (asyncpg) | sqlite in tests |
| `SECRET_KEY` | JWT signing secret (32+ char hex) | — |
| `ALGORITHM` | JWT algorithm | `HS256` |
| `ACCESS_TOKEN_EXPIRE_MINUTES` | Access token TTL | `30` |
| `REFRESH_TOKEN_EXPIRE_DAYS` | Refresh token TTL | `7` |
| `ENVIRONMENT` | `development` or `production` | `development` |
| `CORS_ORIGINS` | Comma-separated allowed origins | `http://localhost:3000` |

---

## API Endpoints

| Method | Path | Auth | Description |
|---|---|---|---|
| GET | `/health` | ✗ | Health check |
| POST | `/api/v1/auth/register` | ✗ | Register user |
| POST | `/api/v1/auth/login` | ✗ | Login |
| POST | `/api/v1/auth/refresh` | ✗ | Refresh tokens |
| GET | `/api/v1/auth/me` | ✓ | Current user |
| GET | `/api/v1/tasks` | ✓ | List tasks (filtered, paginated) |
| POST | `/api/v1/tasks` | ✓ | Create task |
| GET | `/api/v1/tasks/stats` | ✓ | Task statistics |
| GET | `/api/v1/tasks/{id}` | ✓ | Get task |
| PATCH | `/api/v1/tasks/{id}` | ✓ | Update task |
| DELETE | `/api/v1/tasks/{id}` | ✓ | Delete task |
| PATCH | `/api/v1/tasks/bulk-status` | ✓ | Bulk status update |

---

## Deployment

### Render (Backend)

1. Create a **PostgreSQL** database on Render
2. Create a **Web Service** connected to your GitHub repo
3. Set **Build command:** `pip install -r requirements.txt && alembic upgrade head`
4. Set **Start command:** `uvicorn app.main:app --host 0.0.0.0 --port $PORT`
5. Configure env vars (see `backend/.env.example`)

Or use the `backend/render.yaml` blueprint for Infrastructure-as-Code.

### GitHub Secrets Required

```
RENDER_API_KEY      # From Render dashboard → Account → API Keys
RENDER_SERVICE_ID   # Your Render service ID
CODECOV_TOKEN       # From Codecov (optional)
```

---

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for branch naming conventions and commit message format.

## License

MIT
