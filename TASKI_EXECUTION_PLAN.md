# Taski — Full Project Execution Plan
> Flutter (Mobile) + FastAPI (Backend) + PostgreSQL + GitHub Actions CI/CD

---

## 🧭 How to Use This Plan

1. Open **Claude Code** (`claude` CLI in your terminal)
2. For each **Phase**, paste the prompt block into Claude Code
3. Each phase creates a **Git branch**, implements features, runs tests, then merges
4. Follow phases in order — each builds on the previous

---

## 🏗️ Architecture Overview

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
│   └── workflows/
│       ├── backend-ci.yml
│       └── flutter-ci.yml
└── README.md
```

### Tech Stack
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

---

## 📋 Branching Strategy

```
main (protected)
  └── develop (integration branch)
        ├── feature/backend-setup
        ├── feature/auth-backend
        ├── feature/tasks-backend
        ├── feature/flutter-setup
        ├── feature/auth-flutter
        ├── feature/tasks-flutter
        ├── feature/cicd
        └── feature/documentation
```

**Rules:**
- All work happens in `feature/*` branches
- PRs merge into `develop`
- `develop` → `main` only after full testing
- Commit messages follow Conventional Commits: `feat:`, `fix:`, `test:`, `docs:`

---

## Phase 0 — Repository & Project Bootstrap

### Claude Code Prompt:
```
Create a new project called "taski" with this structure:
1. Initialize a Git repository
2. Create the folder structure: backend/, mobile/, .github/workflows/
3. Create a root README.md with project overview (Flutter + FastAPI Todo app)
4. Create a .gitignore covering Python, Flutter, and common IDEs
5. Create backend/requirements.txt with these pinned versions:
   fastapi==0.115.5, uvicorn[standard]==0.32.1, sqlalchemy==2.0.36,
   asyncpg==0.30.0, alembic==1.14.0, pydantic==2.10.3,
   pydantic-settings==2.7.0, python-jose[cryptography]==3.3.0,
   passlib[bcrypt]==1.7.4, httpx==0.28.1, pytest==8.3.4,
   pytest-asyncio==0.24.0, pytest-cov==6.0.0
6. Initialize Flutter project in mobile/ with: flutter create --org com.taski --project-name taski mobile
7. Create initial commit on main branch
8. Create and switch to develop branch
```

---

## Phase 1 — Backend Core Setup

**Branch:** `feature/backend-setup`

### Claude Code Prompt:
```
In the backend/ folder, set up a production-grade FastAPI project:

1. Create backend/app/core/config.py:
   - Use pydantic-settings BaseSettings
   - Settings: DATABASE_URL, SECRET_KEY, ALGORITHM="HS256",
     ACCESS_TOKEN_EXPIRE_MINUTES=30, REFRESH_TOKEN_EXPIRE_DAYS=7,
     ENVIRONMENT="development", CORS_ORIGINS (list)
   - Load from .env file

2. Create backend/app/core/database.py:
   - Async SQLAlchemy engine using asyncpg
   - AsyncSession with sessionmaker
   - get_db() dependency (async generator)
   - Base declarative class

3. Create backend/app/models/base.py:
   - TimestampMixin with created_at, updated_at (auto-managed)
   - UUIDMixin with id as UUID primary key (default uuid4)

4. Create backend/app/core/security.py:
   - hash_password(plain) -> str using bcrypt
   - verify_password(plain, hashed) -> bool
   - create_access_token(data, expires_delta) -> str
   - create_refresh_token(data) -> str
   - decode_token(token) -> dict (raises HTTPException 401 on invalid)

5. Create backend/app/main.py:
   - FastAPI app with title="Taski API", version="1.0.0"
   - CORSMiddleware configured from settings
   - /health endpoint returning {"status": "ok", "version": "1.0.0"}
   - Include router from app/api/v1/router.py (create empty router)
   - Lifespan context manager for startup/shutdown

6. Create backend/Dockerfile:
   - Python 3.12-slim base
   - Non-root user for security
   - Copy requirements, install, copy app
   - CMD: uvicorn app.main:app --host 0.0.0.0 --port 8000

7. Create backend/.env.example with all required env vars

8. Create backend/alembic.ini and alembic/ folder with env.py configured for async SQLAlchemy

9. Write tests in backend/app/tests/test_health.py:
   - Test GET /health returns 200 with correct schema
   - Use httpx AsyncClient with ASGITransport

10. Commit as: feat(backend): core setup with FastAPI, SQLAlchemy async, JWT security
```

---

## Phase 2 — Authentication Backend

**Branch:** `feature/auth-backend`

### Claude Code Prompt:
```
Implement full JWT authentication in the FastAPI backend:

1. Create backend/app/models/user.py:
   - User model extending UUIDMixin + TimestampMixin
   - Fields: email (unique, indexed), hashed_password, full_name,
     is_active (default True), is_verified (default False)

2. Create backend/app/schemas/auth.py with Pydantic v2 models:
   - UserCreate: email, password (min 8 chars, validated), full_name
   - UserLogin: email, password
   - UserResponse: id, email, full_name, is_active, created_at (no password)
   - TokenResponse: access_token, refresh_token, token_type="bearer"
   - TokenRefresh: refresh_token

3. Create backend/app/repositories/user_repository.py:
   - get_by_email(email) -> User | None
   - get_by_id(id) -> User | None
   - create(user_create_schema) -> User
   - update(user, data) -> User

4. Create backend/app/services/auth_service.py:
   - register(user_create) -> User (check duplicate email -> 409)
   - login(email, password) -> TokenResponse (verify password -> 401)
   - refresh_token(refresh_token_str) -> TokenResponse
   - get_current_user(token) dependency -> User

5. Create backend/app/api/v1/auth.py router:
   - POST /auth/register -> UserResponse (201)
   - POST /auth/login -> TokenResponse (200)
   - POST /auth/refresh -> TokenResponse
   - GET /auth/me -> UserResponse (requires auth)

6. Create Alembic migration: "create users table"

7. Write comprehensive tests in backend/app/tests/test_auth.py:
   - test_register_success
   - test_register_duplicate_email (expect 409)
   - test_register_weak_password (expect 422)
   - test_login_success
   - test_login_wrong_password (expect 401)
   - test_get_me_authenticated
   - test_get_me_no_token (expect 401)
   - test_refresh_token

   Use pytest fixtures: async_client, db_session (with rollback)
   Use factory functions to create test users

8. Commit: feat(auth): JWT authentication with register, login, refresh
```

---

## Phase 3 — Tasks Backend

**Branch:** `feature/tasks-backend`

### Claude Code Prompt:
```
Implement the full Task CRUD API in FastAPI:

1. Create backend/app/models/task.py:
   - Task model with UUIDMixin + TimestampMixin
   - Fields:
     * title: str (max 200 chars, not null)
     * description: str | None (text)
     * status: Enum("todo", "in_progress", "done") default "todo"
     * priority: Enum("low", "medium", "high") default "medium"
     * due_date: datetime | None
     * category: str | None (max 50 chars)
     * user_id: UUID ForeignKey(users.id, ondelete=CASCADE)
     * position: int (for ordering, default 0)
   - Index on (user_id, status), (user_id, priority), (user_id, due_date)

2. Create backend/app/schemas/task.py:
   - TaskCreate: title (required), description, status, priority, due_date, category
   - TaskUpdate: all optional fields (PATCH semantics)
   - TaskResponse: all fields + id + timestamps
   - TaskListResponse: items: list[TaskResponse], total: int, page: int, size: int
   - TaskFilter query params: status, priority, category, search (title contains), 
     due_before, due_after, page (default 1), size (default 20, max 100)

3. Create backend/app/repositories/task_repository.py:
   - get_all(user_id, filters: TaskFilter) -> tuple[list[Task], int]
     * Apply all filters dynamically
     * Paginate results
     * Order by position, then created_at desc
   - get_by_id(id, user_id) -> Task | None (ownership check!)
   - create(task_create, user_id) -> Task
   - update(task, task_update) -> Task
   - delete(task) -> None
   - bulk_update_status(ids: list[UUID], status, user_id) -> int

4. Create backend/app/services/task_service.py:
   - Wraps repository with business logic
   - get_tasks, get_task, create_task, update_task, delete_task, bulk_update
   - Raises 404 if task not found or doesn't belong to user

5. Create backend/app/api/v1/tasks.py router (all routes require auth):
   - GET /tasks -> TaskListResponse (with filters as query params)
   - POST /tasks -> TaskResponse (201)
   - GET /tasks/{id} -> TaskResponse
   - PATCH /tasks/{id} -> TaskResponse
   - DELETE /tasks/{id} -> 204 No Content
   - PATCH /tasks/bulk-status -> {"updated": int} (body: {ids, status})
   - GET /tasks/stats -> {total, by_status, by_priority, overdue_count}

6. Create Alembic migration: "create tasks table"

7. Write tests in backend/app/tests/test_tasks.py:
   - test_create_task_success
   - test_create_task_missing_title (422)
   - test_get_tasks_empty
   - test_get_tasks_with_filters (status, priority, search)
   - test_get_tasks_pagination
   - test_get_task_by_id
   - test_get_task_not_owned (404 — other user's task)
   - test_update_task_partial
   - test_delete_task
   - test_bulk_update_status
   - test_task_stats

8. Commit: feat(tasks): full CRUD API with filtering, pagination, bulk ops, stats
```

---

## Phase 4 — Flutter App Setup & Architecture

**Branch:** `feature/flutter-setup`

### Claude Code Prompt:
```
Set up the Flutter project with clean architecture and all dependencies:

1. Update mobile/pubspec.yaml with these dependencies:
   # State Management
   flutter_bloc: ^8.1.6
   hydrated_bloc: ^9.1.5
   bloc_concurrency: ^0.2.5
   
   # DI
   get_it: ^8.0.2
   injectable: ^2.5.0
   
   # Networking
   dio: ^5.7.0
   retrofit: ^4.4.1
   pretty_dio_logger: ^1.4.0
   
   # Storage
   flutter_secure_storage: ^9.2.2
   hive_flutter: ^1.1.0
   
   # UI
   flutter_screenutil: ^5.9.3
   google_fonts: ^6.2.1
   flutter_svg: ^2.0.10+1
   lottie: ^3.1.3
   shimmer: ^3.0.0
   
   # Utils
   intl: ^0.19.0
   uuid: ^4.5.1
   dartz: ^0.10.1
   freezed_annotation: ^2.4.4
   json_annotation: ^4.9.0
   
   # Dev
   build_runner: ^2.4.13
   injectable_generator: ^2.6.2
   retrofit_generator: ^9.1.5
   freezed: ^2.5.7
   json_serializable: ^6.8.0
   flutter_lints: ^5.0.0
   mocktail: ^1.0.4

2. Create mobile/lib/core/ structure:
   - theme/app_theme.dart: Dark theme with #0D1117 bg, #6C47FF primary, 
     Poppins font, custom color scheme
   - theme/app_colors.dart: All color constants
   - theme/app_text_styles.dart: Typography scale
   - constants/app_constants.dart: API base URL, storage keys
   - errors/failures.dart: Sealed class for ServerFailure, NetworkFailure, etc
   - errors/exceptions.dart: Custom exception types
   - network/dio_client.dart: Dio instance with interceptors:
     * AuthInterceptor (adds Bearer token, handles 401 refresh)
     * LoggingInterceptor (pretty_dio_logger)
     * ErrorInterceptor (maps errors to Failures)
   - di/injection.dart: GetIt setup with @injectable
   - utils/date_formatter.dart: Formatting helpers
   - utils/validators.dart: Email, password validators

3. Create mobile/lib/shared/widgets/:
   - app_button.dart: Primary, secondary, ghost, danger variants
   - app_text_field.dart: Styled input with validation
   - app_chip.dart: Priority/status chips with colors
   - loading_shimmer.dart: Shimmer skeleton for task list
   - error_view.dart: Error state widget with retry
   - empty_state_view.dart: Empty state with illustration
   - app_snackbar.dart: Success/error snackbar helper

4. Create mobile/analysis_options.yaml with strict linting rules

5. Create mobile/lib/main.dart:
   - Initialize HydratedBloc storage
   - Initialize Hive
   - Initialize GetIt injection
   - Run app with BlocObserver in debug mode
   - MaterialApp.router with GoRouter

6. Commit: feat(flutter): project setup with clean arch, DI, theming, shared widgets
```

---

## Phase 5 — Flutter Authentication Feature

**Branch:** `feature/auth-flutter`

### Claude Code Prompt:
```
Implement the authentication feature in Flutter using clean architecture:

1. Create mobile/lib/features/auth/ with structure:
   data/
     models/user_model.dart (Freezed + JsonSerializable)
     models/token_model.dart
     datasources/auth_remote_datasource.dart (Retrofit API calls)
     repositories/auth_repository_impl.dart
   domain/
     entities/user.dart (Freezed entity)
     repositories/auth_repository.dart (abstract)
     usecases/login_usecase.dart
     usecases/register_usecase.dart
     usecases/get_current_user_usecase.dart
     usecases/logout_usecase.dart
   presentation/
     bloc/auth_bloc.dart + auth_event.dart + auth_state.dart
     pages/login_page.dart
     pages/register_page.dart
     widgets/auth_form_field.dart

2. auth_remote_datasource.dart with Retrofit:
   - POST /auth/login -> TokenModel
   - POST /auth/register -> UserModel
   - GET /auth/me -> UserModel
   - POST /auth/refresh -> TokenModel

3. auth_repository_impl.dart:
   - Wraps datasource with try/catch -> Either<Failure, T>
   - Stores tokens in flutter_secure_storage
   - Retrieves stored user

4. AuthBloc states: AuthInitial, AuthLoading, AuthAuthenticated(user),
   AuthUnauthenticated, AuthError(message)
   Events: AuthLoginRequested, AuthRegisterRequested, 
           AuthLogoutRequested, AuthCheckRequested

5. LoginPage UI:
   - Dark themed matching Stitch designs
   - Email + Password fields with validation
   - "Login" button (shows loading spinner)
   - Navigate to Register
   - Show SnackBar on error
   - BlocListener to navigate to home on success

6. RegisterPage UI:
   - Full Name, Email, Password, Confirm Password fields
   - Password strength indicator
   - Validation with real-time feedback

7. AuthGuard / GoRouter redirect logic:
   - Check AuthBloc state on app start
   - Redirect unauthenticated users to /login
   - Redirect authenticated users to /home

8. Write tests in mobile/test/features/auth/:
   - auth_bloc_test.dart: Test all state transitions with mocktail
   - login_usecase_test.dart
   - auth_repository_test.dart (mock datasource)
   - login_page_test.dart (widget test)

9. Commit: feat(auth-flutter): authentication screens with BLoC, JWT storage, routing
```

---

## Phase 6 — Flutter Tasks Feature

**Branch:** `feature/tasks-flutter`

### Claude Code Prompt:
```
Implement the full Tasks feature in Flutter:

1. Create mobile/lib/features/tasks/ with clean architecture:
   data/
     models/task_model.dart (Freezed: id, title, description, status, 
       priority, dueDate, category, createdAt, updatedAt)
     models/task_list_response_model.dart (items, total, page, size)
     models/task_stats_model.dart
     datasources/task_remote_datasource.dart (Retrofit)
   domain/
     entities/task.dart + enums/task_status.dart + enums/task_priority.dart
     repositories/task_repository.dart (abstract)
     usecases/get_tasks_usecase.dart (with TaskFilter params)
     usecases/create_task_usecase.dart
     usecases/update_task_usecase.dart
     usecases/delete_task_usecase.dart
     usecases/get_stats_usecase.dart
   presentation/
     bloc/tasks_bloc/ (list/filter state)
     bloc/task_form_bloc/ (create/edit form state)
     pages/home_page.dart
     pages/task_detail_page.dart
     widgets/task_card.dart
     widgets/task_filter_chips.dart
     widgets/add_edit_task_sheet.dart
     widgets/stats_row.dart
     widgets/priority_selector.dart

2. task_remote_datasource.dart Retrofit:
   - GET /tasks (with query params: status, priority, search, page, size)
   - POST /tasks
   - GET /tasks/{id}
   - PATCH /tasks/{id}
   - DELETE /tasks/{id}
   - GET /tasks/stats

3. TasksBloc states: TasksInitial, TasksLoading, TasksLoaded(tasks, stats, 
   hasMore, filters), TasksError, TasksEmpty
   Events: TasksLoadRequested, TasksFilterChanged, TasksLoadMore(pagination),
           TaskCreated, TaskUpdated, TaskDeleted

4. HomePage UI (matches Stitch design):
   - AppBar with greeting + avatar
   - StatsRow with 3 animated counter cards (Total/Done/In Progress)
   - Filter chips row: All | High | Medium | Low
   - Animated task list with SliverList
   - Shimmer loading skeleton
   - Pull-to-refresh
   - FAB to open AddEditTaskSheet
   - Swipe-to-delete with confirmation
   - Tap to open TaskDetailPage

5. TaskCard widget:
   - Circle checkbox (toggle status)
   - Title with strikethrough if done
   - Priority colored left border
   - Due date with overdue indicator (red if past)
   - Category chip
   - Smooth completion animation

6. AddEditTaskSheet (bottom sheet):
   - Animated bottom sheet using DraggableScrollableSheet
   - All fields: title, description, priority selector, 
     date picker, category, status
   - Form validation
   - Save/Cancel actions
   - Works for both create and edit mode

7. TaskDetailPage:
   - Full detail view
   - "Mark as Done" / status change
   - Edit button opens sheet
   - Delete with confirmation dialog

8. Write tests in mobile/test/features/tasks/:
   - tasks_bloc_test.dart (load, filter, create, update, delete)
   - task_card_test.dart (widget test)
   - add_edit_task_sheet_test.dart
   - task_repository_test.dart

9. Commit: feat(tasks-flutter): full task management UI with BLoC, animations, CRUD
```

---

## Phase 7 — Profile Feature + Polish

**Branch:** `feature/profile-flutter`

### Claude Code Prompt:
```
Add the Profile/Settings screen and final UI polish:

1. Create mobile/lib/features/profile/:
   - ProfilePage with user info, settings toggles
   - EditProfileSheet (name, email update)
   - ChangePasswordSheet (current + new password)
   - Settings: Dark mode toggle, notifications
   - "Export Tasks" (downloads JSON)
   - "Clear Completed Tasks" with confirmation
   - Logout with confirmation

2. Update navigation:
   - Bottom NavigationBar: Home | Search | Add (center FAB) | Calendar | Profile
   - GoRouter with shell route for persistent nav bar
   - Transition animations (fade + slide)

3. Add SearchPage:
   - Real-time search with debounce (300ms)
   - Search by title using GET /tasks?search=
   - Show results in same TaskCard format

4. Add offline detection:
   - connectivity_plus package
   - Show banner when offline
   - Cache last loaded tasks in Hive for offline viewing

5. Final polish:
   - App icon and splash screen
   - Error boundaries with fallback UI
   - Loading states on all async operations
   - Empty states with illustrations
   - Smooth page transitions
   - Keyboard dismiss on tap outside

6. Commit: feat(profile): profile, search, offline support, navigation polish
```

---

## Phase 8 — CI/CD with GitHub Actions

**Branch:** `feature/cicd`

### Claude Code Prompt:
```
Set up complete GitHub Actions CI/CD pipelines:

1. Create .github/workflows/backend-ci.yml:
   name: Backend CI
   Triggers: push/PR to develop and main affecting backend/**
   
   Jobs:
   a) test:
      - ubuntu-latest, Python 3.12
      - Cache pip dependencies
      - Install requirements
      - Run: pytest backend/app/tests/ -v --cov=backend/app --cov-report=xml
      - Upload coverage to Codecov
   
   b) lint:
      - ruff check backend/
      - ruff format --check backend/
   
   c) docker-build:
      - Build Docker image (no push on PR, push to GHCR on main/develop)

2. Create .github/workflows/flutter-ci.yml:
   name: Flutter CI
   Triggers: push/PR to develop and main affecting mobile/**
   
   Jobs:
   a) test:
      - ubuntu-latest
      - Use subosito/flutter-action@v2 with Flutter stable channel
      - Cache Flutter pub cache
      - flutter pub get
      - flutter analyze
      - flutter test --coverage
      - Upload coverage
   
   b) build-android:
      - Only on push to main/develop (not PRs)
      - flutter build apk --release
      - Upload APK as artifact

3. Create .github/workflows/deploy-backend.yml:
   name: Deploy Backend
   Triggers: push to main only
   
   Job: deploy
   - Uses render-deploy action
   - Requires secret: RENDER_API_KEY, RENDER_SERVICE_ID
   - Runs after backend tests pass

4. Create backend/render.yaml:
   - Web service config for Render
   - PostgreSQL database config
   - Environment variables references
   - Auto-deploy on push to main

5. Add branch protection rules documentation in README

6. Commit: feat(cicd): GitHub Actions for testing, linting, build, deploy to Render
```

---

## Phase 9 — Documentation & Final Merge

**Branch:** `feature/documentation`

### Claude Code Prompt:
```
Create comprehensive project documentation and finalize the repository:

1. Update root README.md with:
   - Project description and screenshots section
   - Architecture diagram (ASCII art)
   - Tech stack table
   - Prerequisites
   - Local development setup (backend + flutter)
   - Environment variables guide
   - Running tests (backend + flutter)
   - API documentation link (FastAPI /docs)
   - Deployment guide (Render)
   - Contributing guide (branch naming, commit messages)
   - Project structure explanation

2. Create backend/README.md:
   - API endpoints table with methods, paths, auth required, description
   - Local setup with virtualenv
   - Running migrations
   - Running tests with coverage

3. Create mobile/README.md:
   - Flutter setup and run instructions
   - Architecture explanation (Clean Arch + BLoC)
   - Testing guide
   - Building release APK

4. Create CONTRIBUTING.md:
   - Branch naming conventions
   - Commit message format (Conventional Commits)
   - PR template

5. Create .github/pull_request_template.md:
   - Checklist: tests added, linting passes, docs updated

6. Create backend/app/tests/README.md explaining test structure

7. Verify all tests pass:
   - cd backend && pytest --cov=app --cov-report=term-missing
   - cd mobile && flutter test

8. Final commits and merge all feature branches into develop, then develop into main

9. Tag release: git tag v1.0.0 -m "Initial release: Taski Todo App"

10. Commit: docs: comprehensive documentation, README, contributing guide
```

---

## 🚀 Render Deployment Checklist

After Phase 9, configure Render:

1. **Create PostgreSQL database** on Render (free tier)
2. **Create Web Service** connected to your GitHub repo
3. **Set environment variables:**
   ```
   DATABASE_URL=postgresql+asyncpg://...  (from Render DB)
   SECRET_KEY=<generate with: openssl rand -hex 32>
   ENVIRONMENT=production
   CORS_ORIGINS=["*"]  # Restrict after getting Flutter app URL
   ```
4. **Build command:** `pip install -r requirements.txt && alembic upgrade head`
5. **Start command:** `uvicorn app.main:app --host 0.0.0.0 --port $PORT`
6. **Update Flutter** `app_constants.dart` with the Render API URL

---

## 📦 GitHub Secrets Required

Add these in GitHub repo Settings → Secrets:
```
RENDER_API_KEY          # From Render dashboard
RENDER_SERVICE_ID       # Your Render service ID
CODECOV_TOKEN           # From Codecov (optional)
```

---

## ✅ Assessment Evaluation Checklist

| Criterion | Implementation |
|---|---|
| Clean Architecture | ✅ 3-layer (data/domain/presentation) in Flutter, Repository pattern in FastAPI |
| Security | ✅ JWT auth, bcrypt hashing, ownership checks, CORS, non-root Docker user |
| Scalability | ✅ Async SQLAlchemy, DB indexes, pagination, stateless API |
| Maintainability | ✅ SOLID principles, DI, BLoC pattern, typed code, linting |
| Testing | ✅ Unit + integration tests backend (pytest), unit + widget tests Flutter |
| CI/CD | ✅ GitHub Actions: test → lint → build → deploy |
| Documentation | ✅ README, API docs, contributing guide, code comments |
| Feature Completeness | ✅ CRUD, priority, status, due dates, categories, search, stats, profile |
| Code Quality | ✅ ruff linting, flutter_lints, conventional commits |
| Deployment | ✅ Render (backend) + PostgreSQL |

---

## 🎯 Tips for the Assessment

- **Start each Claude Code session** by sharing the relevant phase prompt above
- **Commit frequently** — evaluators look at commit history
- **Keep branches clean** — one feature per branch
- **Don't skip tests** — they demonstrate professional standards
- **Add brief comments** on non-obvious logic
- **Use `dartz` Either** for error handling to show FP knowledge
- **The stats endpoint** (`GET /tasks/stats`) is a nice touch that shows initiative

Good luck, Salim! 🚀
```

---

*Generated for the Taski technical assessment. Flutter 3.24 + FastAPI 0.115 + PostgreSQL 16.*
