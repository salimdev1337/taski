import uuid
from datetime import datetime

from pydantic import BaseModel, Field

from app.models.task import TaskPriority, TaskStatus


class TaskCreate(BaseModel):
    title: str = Field(..., max_length=200, min_length=1)
    description: str | None = None
    status: TaskStatus = TaskStatus.todo
    priority: TaskPriority = TaskPriority.medium
    due_date: datetime | None = None
    category: str | None = Field(None, max_length=50)


class TaskUpdate(BaseModel):
    title: str | None = Field(None, max_length=200, min_length=1)
    description: str | None = None
    status: TaskStatus | None = None
    priority: TaskPriority | None = None
    due_date: datetime | None = None
    category: str | None = Field(None, max_length=50)
    position: int | None = None


class TaskResponse(BaseModel):
    model_config = {"from_attributes": True}

    id: uuid.UUID
    title: str
    description: str | None
    status: TaskStatus
    priority: TaskPriority
    due_date: datetime | None
    category: str | None
    position: int
    user_id: uuid.UUID
    created_at: datetime
    updated_at: datetime


class TaskListResponse(BaseModel):
    items: list[TaskResponse]
    total: int
    page: int
    size: int


class TaskFilter(BaseModel):
    status: TaskStatus | None = None
    priority: TaskPriority | None = None
    category: str | None = None
    search: str | None = None
    due_before: datetime | None = None
    due_after: datetime | None = None
    page: int = Field(1, ge=1)
    size: int = Field(20, ge=1, le=100)


class BulkStatusUpdate(BaseModel):
    ids: list[uuid.UUID]
    status: TaskStatus


class TaskStats(BaseModel):
    total: int
    by_status: dict[str, int]
    by_priority: dict[str, int]
    overdue_count: int
