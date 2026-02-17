import uuid

from fastapi import HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.task import Task
from app.models.user import User
from app.repositories.task_repository import TaskRepository
from app.schemas.task import (
    BulkStatusUpdate,
    TaskCreate,
    TaskFilter,
    TaskListResponse,
    TaskResponse,
    TaskStats,
    TaskUpdate,
)


class TaskService:
    def __init__(self, session: AsyncSession):
        self.repo = TaskRepository(session)

    async def get_tasks(self, user: User, filters: TaskFilter) -> TaskListResponse:
        tasks, total = await self.repo.get_all(user.id, filters)
        return TaskListResponse(
            items=[TaskResponse.model_validate(t) for t in tasks],
            total=total,
            page=filters.page,
            size=filters.size,
        )

    async def get_task(self, task_id: uuid.UUID, user: User) -> Task:
        task = await self.repo.get_by_id(task_id, user.id)
        if not task:
            raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Task not found")
        return task

    async def create_task(self, task_data: TaskCreate, user: User) -> Task:
        return await self.repo.create(task_data, user.id)

    async def update_task(self, task_id: uuid.UUID, task_data: TaskUpdate, user: User) -> Task:
        task = await self.get_task(task_id, user)
        return await self.repo.update(task, task_data)

    async def delete_task(self, task_id: uuid.UUID, user: User) -> None:
        task = await self.get_task(task_id, user)
        await self.repo.delete(task)

    async def bulk_update(self, body: BulkStatusUpdate, user: User) -> dict:
        updated = await self.repo.bulk_update_status(body.ids, body.status, user.id)
        return {"updated": updated}

    async def get_stats(self, user: User) -> TaskStats:
        data = await self.repo.get_stats(user.id)
        return TaskStats(**data)
