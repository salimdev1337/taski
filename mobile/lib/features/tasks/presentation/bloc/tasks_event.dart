part of 'tasks_bloc.dart';

sealed class TasksEvent {
  const TasksEvent();
}

class TasksLoadRequested extends TasksEvent {
  final TaskFilter? filter;
  const TasksLoadRequested({this.filter});
}

class TasksFilterChanged extends TasksEvent {
  final TaskFilter filter;
  const TasksFilterChanged(this.filter);
}

class TaskCreated extends TasksEvent {
  final CreateTaskParams params;
  const TaskCreated(this.params);
}

class TaskUpdated extends TasksEvent {
  final UpdateTaskParams params;
  const TaskUpdated(this.params);
}

class TaskDeleted extends TasksEvent {
  final String id;
  const TaskDeleted(this.id);
}

class TaskStatusToggled extends TasksEvent {
  final String id;
  final TaskStatus newStatus;
  const TaskStatusToggled(this.id, this.newStatus);
}
