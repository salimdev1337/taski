import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

enum TaskPriority {
  low,
  medium,
  high;

  String get value => name;

  static TaskPriority fromValue(String value) => switch (value) {
        'low' => TaskPriority.low,
        'medium' => TaskPriority.medium,
        'high' => TaskPriority.high,
        _ => TaskPriority.medium,
      };

  String get label => switch (this) {
        TaskPriority.low => 'Low',
        TaskPriority.medium => 'Medium',
        TaskPriority.high => 'High',
      };

  Color get color => switch (this) {
        TaskPriority.low => AppColors.priorityLow,
        TaskPriority.medium => AppColors.priorityMedium,
        TaskPriority.high => AppColors.priorityHigh,
      };
}
