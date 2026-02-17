import pytest
from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.security import hash_password
from app.models.user import User

# ── Helpers ──────────────────────────────────────────────────────────────────

async def create_test_user(
    session: AsyncSession,
    email: str = "test@example.com",
    password: str = "password123",
    full_name: str = "Test User",
) -> User:
    user = User(
        email=email,
        hashed_password=hash_password(password),
        full_name=full_name,
    )
    session.add(user)
    await session.flush()
    await session.refresh(user)
    return user


# ── Registration ──────────────────────────────────────────────────────────────

@pytest.mark.asyncio
async def test_register_success(async_client: AsyncClient):
    response = await async_client.post(
        "/api/v1/auth/register",
        json={
            "email": "newuser@example.com",
            "password": "securepass123",
            "full_name": "New User",
        },
    )
    assert response.status_code == 201
    data = response.json()
    assert data["email"] == "newuser@example.com"
    assert data["full_name"] == "New User"
    assert "id" in data
    assert "hashed_password" not in data


@pytest.mark.asyncio
async def test_register_duplicate_email(async_client: AsyncClient, db_session: AsyncSession):
    await create_test_user(db_session, email="dup@example.com")
    response = await async_client.post(
        "/api/v1/auth/register",
        json={
            "email": "dup@example.com",
            "password": "securepass123",
            "full_name": "Dup User",
        },
    )
    assert response.status_code == 409


@pytest.mark.asyncio
async def test_register_weak_password(async_client: AsyncClient):
    response = await async_client.post(
        "/api/v1/auth/register",
        json={
            "email": "weak@example.com",
            "password": "short",
            "full_name": "Weak User",
        },
    )
    assert response.status_code == 422


# ── Login ─────────────────────────────────────────────────────────────────────

@pytest.mark.asyncio
async def test_login_success(async_client: AsyncClient, db_session: AsyncSession):
    await create_test_user(db_session, email="login@example.com", password="mypassword1")
    response = await async_client.post(
        "/api/v1/auth/login",
        json={"email": "login@example.com", "password": "mypassword1"},
    )
    assert response.status_code == 200
    data = response.json()
    assert "access_token" in data
    assert "refresh_token" in data
    assert data["token_type"] == "bearer"


@pytest.mark.asyncio
async def test_login_wrong_password(async_client: AsyncClient, db_session: AsyncSession):
    await create_test_user(db_session, email="wrongpw@example.com", password="rightpass1")
    response = await async_client.post(
        "/api/v1/auth/login",
        json={"email": "wrongpw@example.com", "password": "wrongpass1"},
    )
    assert response.status_code == 401


# ── Me endpoint ───────────────────────────────────────────────────────────────

@pytest.mark.asyncio
async def test_get_me_authenticated(async_client: AsyncClient, db_session: AsyncSession):
    await create_test_user(db_session, email="me@example.com", password="mepassword1")
    login = await async_client.post(
        "/api/v1/auth/login",
        json={"email": "me@example.com", "password": "mepassword1"},
    )
    token = login.json()["access_token"]

    response = await async_client.get(
        "/api/v1/auth/me",
        headers={"Authorization": f"Bearer {token}"},
    )
    assert response.status_code == 200
    assert response.json()["email"] == "me@example.com"


@pytest.mark.asyncio
async def test_get_me_no_token(async_client: AsyncClient):
    response = await async_client.get("/api/v1/auth/me")
    assert response.status_code == 401


# ── Refresh token ─────────────────────────────────────────────────────────────

@pytest.mark.asyncio
async def test_refresh_token(async_client: AsyncClient, db_session: AsyncSession):
    await create_test_user(db_session, email="refresh@example.com", password="refreshpass1")
    login = await async_client.post(
        "/api/v1/auth/login",
        json={"email": "refresh@example.com", "password": "refreshpass1"},
    )
    refresh_token = login.json()["refresh_token"]

    response = await async_client.post(
        "/api/v1/auth/refresh",
        json={"refresh_token": refresh_token},
    )
    assert response.status_code == 200
    data = response.json()
    assert "access_token" in data
    assert "refresh_token" in data
