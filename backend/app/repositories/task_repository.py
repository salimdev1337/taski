import uuid
from datetime import datetime, timezone

from sqlalchemy import func, select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.task import Task, TaskStatus
from app.schemas.task import TaskCreate, TaskFilter, TaskUpdate


class TaskRepository:
    def __init__(self, session: AsyncSession):
        self.session = session

    async def get_all(
        self, user_id: uuid.UUID, filters: TaskFilter
    ) -> tuple[list[Task], int]:
        query = select(Task).where(Task.user_id == user_id)

        # Apply filters
        if filters.status:
            query = query.where(Task.status == filters.status)
        if filters.priority:
            query = query.where(Task.priority == filters.priority)
        if filters.category:
            query = query.where(Task.category == filters.category)
        if filters.search:
            query = query.where(Task.title.ilike(f"%{filters.search}%"))
        if filters.due_before:
            query = query.where(Task.due_date <= filters.due_before)
        if filters.due_after:
            query = query.where(Task.due_date >= filters.due_after)

        # Count total
        count_query = select(func.count()).select_from(query.subquery())
        total_result = await self.session.execute(count_query)
        total = total_result.scalar_one()

        # Paginate & order
        offset = (filters.page - 1) * filters.size
        query = (
            query.order_by(Task.position.asc(), Task.created_at.desc())
            .offset(offset)
            .limit(filters.size)
        )
        result = await self.session.execute(query)
        return result.scalars().all(), total

    async def get_by_id(self, task_id: uuid.UUID, user_id: uuid.UUID) -> Task | None:
        result = await self.session.execute(
            select(Task).where(Task.id == task_id, Task.user_id == user_id)
        )
        return result.scalar_one_or_none()

    async def create(self, task_data: TaskCreate, user_id: uuid.UUID) -> Task:
        task = Task(
            title=task_data.title,
            description=task_data.description,
            status=task_data.status,
            priority=task_data.priority,
            due_date=task_data.due_date,
            category=task_data.category,
            user_id=user_id,
        )
        self.session.add(task)
        await self.session.flush()
        await self.session.refresh(task)
        return task

    async def update(self, task: Task, task_data: TaskUpdate) -> Task:
        update_data = task_data.model_dump(exclude_unset=True)
        for key, value in update_data.items():
            setattr(task, key, value)
        await self.session.flush()
        await self.session.refresh(task)
        return task

    async def delete(self, task: Task) -> None:
        await self.session.delete(task)
        await self.session.flush()

    async def bulk_update_status(
        self, ids: list[uuid.UUID], status: TaskStatus, user_id: uuid.UUID
    ) -> int:
        result = await self.session.execute(
            update(Task)
            .where(Task.id.in_(ids), Task.user_id == user_id)
            .values(status=status)
        )
        await self.session.flush()
        return result.rowcount

    async def get_stats(self, user_id: uuid.UUID) -> dict:
        now = datetime.now(timezone.utc)

        # Total
        total_result = await self.session.execute(
            select(func.count()).where(Task.user_id == user_id)
        )
        total = total_result.scalar_one()

        # By status
        status_result = await self.session.execute(
            select(Task.status, func.count()).where(Task.user_id == user_id).group_by(Task.status)
        )
        by_status = {row[0].value: row[1] for row in status_result}

        # By priority
        priority_result = await self.session.execute(
            select(Task.priority, func.count())
            .where(Task.user_id == user_id)
            .group_by(Task.priority)
        )
        by_priority = {row[0].value: row[1] for row in priority_result}

        # Overdue: due_date < now and status != done
        overdue_result = await self.session.execute(
            select(func.count()).where(
                Task.user_id == user_id,
                Task.due_date < now,
                Task.status != TaskStatus.done,
            )
        )
        overdue_count = overdue_result.scalar_one()

        return {
            "total": total,
            "by_status": by_status,
            "by_priority": by_priority,
            "overdue_count": overdue_count,
        }
