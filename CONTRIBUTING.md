# Contributing to Taski

## Branch Naming

```
feature/<description>   — new functionality
fix/<description>       — bug fixes
refactor/<description>  — code restructuring
docs/<description>      — documentation only
test/<description>      — adding/fixing tests
```

**Examples:**
- `feature/search-page`
- `fix/auth-token-refresh`
- `docs/api-endpoints`

## Commit Messages (Conventional Commits)

Format: `<type>(<scope>): <short description>`

| Type | When to use |
|---|---|
| `feat` | New feature |
| `fix` | Bug fix |
| `test` | Adding or updating tests |
| `docs` | Documentation changes |
| `refactor` | Code restructuring (no behavior change) |
| `chore` | Build system, CI, dependencies |
| `perf` | Performance improvements |

**Scopes:** `auth`, `tasks`, `backend`, `flutter`, `cicd`, `db`

**Examples:**
```
feat(tasks): add category filtering to task list
fix(auth): handle expired refresh token gracefully
test(tasks): add bulk status update test
docs: update API endpoints table in README
```

## Pull Request Process

1. Branch from `develop` (never from `main`)
2. Write tests for new features
3. Ensure CI passes: `pytest` and `flutter test`
4. Run linting: `ruff check backend/` and `flutter analyze`
5. Fill in the PR template checklist
6. Request review from at least one team member
7. Squash or rebase before merging

## Code Style

### Backend (Python)
- Formatter: `ruff format`
- Linter: `ruff check`
- Follow PEP 8, type hints everywhere
- Use `async/await` throughout (no sync DB calls)

### Mobile (Dart/Flutter)
- Follow `flutter_lints` rules
- BLoC pattern for state management
- Clean Architecture: data → domain → presentation
- Use `Either<Failure, T>` for error handling in repositories

## Git Flow

```
main (protected — production)
  └── develop (integration)
        ├── feature/*
        ├── fix/*
        └── docs/*
```

- `feature/*` → `develop` via PR
- `develop` → `main` via PR after full testing
- Tags: `vMAJOR.MINOR.PATCH` on `main`
