import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/empty_state_view.dart';
import '../../tasks/domain/entities/task.dart';
import '../../tasks/presentation/bloc/tasks_bloc.dart';
import '../../tasks/presentation/widgets/add_edit_task_sheet.dart';
import '../../tasks/presentation/widgets/task_card.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  CalendarFormat _format = CalendarFormat.month;

  List<Task> _tasksForDay(List<Task> allTasks, DateTime day) {
    return allTasks.where((t) {
      if (t.dueDate == null) return false;
      final d = t.dueDate!;
      return d.year == day.year && d.month == day.month && d.day == day.day;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
        actions: [
          IconButton(
            icon: Icon(
              _format == CalendarFormat.month
                  ? Icons.view_week_outlined
                  : Icons.calendar_month_outlined,
            ),
            onPressed: () => setState(() {
              _format = _format == CalendarFormat.month
                  ? CalendarFormat.week
                  : CalendarFormat.month;
            }),
          ),
        ],
      ),
      body: BlocBuilder<TasksBloc, TasksState>(
        builder: (context, state) {
          final allTasks =
              state is TasksLoaded ? state.tasks : <Task>[];
          final selectedTasks = _tasksForDay(allTasks, _selectedDay);

          return Column(
            children: [
              TableCalendar<Task>(
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: _focusedDay,
                selectedDayPredicate: (d) => isSameDay(d, _selectedDay),
                calendarFormat: _format,
                eventLoader: (day) => _tasksForDay(allTasks, day),
                onDaySelected: (selected, focused) {
                  setState(() {
                    _selectedDay = selected;
                    _focusedDay = focused;
                  });
                },
                onFormatChanged: (format) =>
                    setState(() => _format = format),
                onPageChanged: (focused) =>
                    setState(() => _focusedDay = focused),
                calendarStyle: CalendarStyle(
                  todayDecoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                  ),
                  selectedDecoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  markerDecoration: const BoxDecoration(
                    color: AppColors.primaryDark,
                    shape: BoxShape.circle,
                  ),
                  weekendTextStyle:
                      const TextStyle(color: AppColors.textSecondary),
                  defaultTextStyle:
                      const TextStyle(color: AppColors.textPrimary),
                  outsideTextStyle:
                      const TextStyle(color: AppColors.textMuted),
                  todayTextStyle: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                  selectedTextStyle: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                headerStyle: HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                  titleTextStyle: AppTextStyles.h3,
                  leftChevronIcon: const Icon(
                    Icons.chevron_left,
                    color: AppColors.textSecondary,
                  ),
                  rightChevronIcon: const Icon(
                    Icons.chevron_right,
                    color: AppColors.textSecondary,
                  ),
                ),
                daysOfWeekStyle: const DaysOfWeekStyle(
                  weekdayStyle:
                      TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  weekendStyle:
                      TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ),
              const Divider(height: 1, color: AppColors.border),
              Expanded(
                child: selectedTasks.isEmpty
                    ? const EmptyStateView(
                        title: 'No tasks',
                        message: 'No tasks due on this day',
                        icon: Icons.event_available_outlined,
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: selectedTasks.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, i) => TaskCard(
                          task: selectedTasks[i],
                          onTap: () => AddEditTaskSheet.show(
                            context,
                            task: selectedTasks[i],
                          ),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
