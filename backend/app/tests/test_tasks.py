import uuid

import pytest
from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.security import hash_password
from app.models.task import Task, TaskPriority, TaskStatus
from app.models.user import User

# ── Helpers ───────────────────────────────────────────────────────────────────

async def create_user(
    session: AsyncSession,
    email: str = "tasks@example.com",
    password: str = "password123",
) -> tuple[User, str]:
    """Create a user and return (user, access_token)."""
    user = User(
        email=email,
        hashed_password=hash_password(password),
        full_name="Task Tester",
    )
    session.add(user)
    await session.flush()
    await session.refresh(user)

    from app.core.security import create_access_token
    token = create_access_token({"sub": str(user.id)})
    return user, token


async def create_task(
    session: AsyncSession,
    user: User,
    title: str = "Test Task",
    status: TaskStatus = TaskStatus.todo,
    priority: TaskPriority = TaskPriority.medium,
) -> Task:
    task = Task(
        title=title,
        status=status,
        priority=priority,
        user_id=user.id,
    )
    session.add(task)
    await session.flush()
    await session.refresh(task)
    return task


# ── Create ────────────────────────────────────────────────────────────────────

@pytest.mark.asyncio
async def test_create_task_success(async_client: AsyncClient, db_session: AsyncSession):
    _, token = await create_user(db_session, "create@example.com")
    response = await async_client.post(
        "/api/v1/tasks",
        json={"title": "Buy groceries", "priority": "high"},
        headers={"Authorization": f"Bearer {token}"},
    )
    assert response.status_code == 201
    data = response.json()
    assert data["title"] == "Buy groceries"
    assert data["priority"] == "high"
    assert data["status"] == "todo"


@pytest.mark.asyncio
async def test_create_task_missing_title(async_client: AsyncClient, db_session: AsyncSession):
    _, token = await create_user(db_session, "notitle@example.com")
    response = await async_client.post(
        "/api/v1/tasks",
        json={"priority": "high"},
        headers={"Authorization": f"Bearer {token}"},
    )
    assert response.status_code == 422


# ── List ──────────────────────────────────────────────────────────────────────

@pytest.mark.asyncio
async def test_get_tasks_empty(async_client: AsyncClient, db_session: AsyncSession):
    _, token = await create_user(db_session, "empty@example.com")
    response = await async_client.get(
        "/api/v1/tasks",
        headers={"Authorization": f"Bearer {token}"},
    )
    assert response.status_code == 200
    data = response.json()
    assert data["items"] == []
    assert data["total"] == 0


@pytest.mark.asyncio
async def test_get_tasks_with_status_filter(async_client: AsyncClient, db_session: AsyncSession):
    user, token = await create_user(db_session, "filter@example.com")
    await create_task(db_session, user, "Task 1", status=TaskStatus.todo)
    await create_task(db_session, user, "Task 2", status=TaskStatus.done)
    await create_task(db_session, user, "Task 3", status=TaskStatus.done)

    response = await async_client.get(
        "/api/v1/tasks?status=done",
        headers={"Authorization": f"Bearer {token}"},
    )
    assert response.status_code == 200
    data = response.json()
    assert data["total"] == 2
    assert all(t["status"] == "done" for t in data["items"])


@pytest.mark.asyncio
async def test_get_tasks_with_priority_filter(async_client: AsyncClient, db_session: AsyncSession):
    user, token = await create_user(db_session, "priority@example.com")
    await create_task(db_session, user, "Low Task", priority=TaskPriority.low)
    await create_task(db_session, user, "High Task", priority=TaskPriority.high)

    response = await async_client.get(
        "/api/v1/tasks?priority=high",
        headers={"Authorization": f"Bearer {token}"},
    )
    assert response.status_code == 200
    data = response.json()
    assert data["total"] == 1
    assert data["items"][0]["priority"] == "high"


@pytest.mark.asyncio
async def test_get_tasks_search(async_client: AsyncClient, db_session: AsyncSession):
    user, token = await create_user(db_session, "search@example.com")
    await create_task(db_session, user, "Buy groceries")
    await create_task(db_session, user, "Read book")
    await create_task(db_session, user, "Buy coffee")

    response = await async_client.get(
        "/api/v1/tasks?search=buy",
        headers={"Authorization": f"Bearer {token}"},
    )
    assert response.status_code == 200
    data = response.json()
    assert data["total"] == 2


@pytest.mark.asyncio
async def test_get_tasks_pagination(async_client: AsyncClient, db_session: AsyncSession):
    user, token = await create_user(db_session, "page@example.com")
    for i in range(5):
        await create_task(db_session, user, f"Task {i}")

    response = await async_client.get(
        "/api/v1/tasks?page=1&size=2",
        headers={"Authorization": f"Bearer {token}"},
    )
    assert response.status_code == 200
    data = response.json()
    assert len(data["items"]) == 2
    assert data["total"] == 5


# ── Get by ID ─────────────────────────────────────────────────────────────────

@pytest.mark.asyncio
async def test_get_task_by_id(async_client: AsyncClient, db_session: AsyncSession):
    user, token = await create_user(db_session, "byid@example.com")
    task = await create_task(db_session, user, "Find me")

    response = await async_client.get(
        f"/api/v1/tasks/{task.id}",
        headers={"Authorization": f"Bearer {token}"},
    )
    assert response.status_code == 200
    assert response.json()["title"] == "Find me"


@pytest.mark.asyncio
async def test_get_task_not_owned(async_client: AsyncClient, db_session: AsyncSession):
    user1, _ = await create_user(db_session, "owner@example.com")
    _, token2 = await create_user(db_session, "other@example.com")
    task = await create_task(db_session, user1, "Private Task")

    response = await async_client.get(
        f"/api/v1/tasks/{task.id}",
        headers={"Authorization": f"Bearer {token2}"},
    )
    assert response.status_code == 404


# ── Update ────────────────────────────────────────────────────────────────────

@pytest.mark.asyncio
async def test_update_task_partial(async_client: AsyncClient, db_session: AsyncSession):
    user, token = await create_user(db_session, "update@example.com")
    task = await create_task(db_session, user, "Original Title")

    response = await async_client.patch(
        f"/api/v1/tasks/{task.id}",
        json={"title": "Updated Title", "status": "in_progress"},
        headers={"Authorization": f"Bearer {token}"},
    )
    assert response.status_code == 200
    data = response.json()
    assert data["title"] == "Updated Title"
    assert data["status"] == "in_progress"


# ── Delete ────────────────────────────────────────────────────────────────────

@pytest.mark.asyncio
async def test_delete_task(async_client: AsyncClient, db_session: AsyncSession):
    user, token = await create_user(db_session, "delete@example.com")
    task = await create_task(db_session, user, "Delete me")

    response = await async_client.delete(
        f"/api/v1/tasks/{task.id}",
        headers={"Authorization": f"Bearer {token}"},
    )
    assert response.status_code == 204

    # Verify deleted
    get_response = await async_client.get(
        f"/api/v1/tasks/{task.id}",
        headers={"Authorization": f"Bearer {token}"},
    )
    assert get_response.status_code == 404


# ── Bulk update ───────────────────────────────────────────────────────────────

@pytest.mark.asyncio
async def test_bulk_update_status(async_client: AsyncClient, db_session: AsyncSession):
    user, token = await create_user(db_session, "bulk@example.com")
    t1 = await create_task(db_session, user, "Bulk Task 1")
    t2 = await create_task(db_session, user, "Bulk Task 2")

    response = await async_client.patch(
        "/api/v1/tasks/bulk-status",
        json={"ids": [str(t1.id), str(t2.id)], "status": "done"},
        headers={"Authorization": f"Bearer {token}"},
    )
    assert response.status_code == 200
    assert response.json()["updated"] == 2


# ── Stats ─────────────────────────────────────────────────────────────────────

@pytest.mark.asyncio
async def test_task_stats(async_client: AsyncClient, db_session: AsyncSession):
    user, token = await create_user(db_session, "stats@example.com")
    await create_task(db_session, user, "T1", status=TaskStatus.todo)
    await create_task(db_session, user, "T2", status=TaskStatus.done)
    await create_task(db_session, user, "T3", status=TaskStatus.done)

    response = await async_client.get(
        "/api/v1/tasks/stats",
        headers={"Authorization": f"Bearer {token}"},
    )
    assert response.status_code == 200
    data = response.json()
    assert data["total"] == 3
    assert data["by_status"].get("done") == 2
    assert data["by_status"].get("todo") == 1
