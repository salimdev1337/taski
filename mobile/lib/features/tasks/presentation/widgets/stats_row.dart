import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/repositories/task_repository.dart';

class StatsRow extends StatelessWidget {
  final TaskStats stats;

  const StatsRow({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatCard(
          label: 'Total',
          value: stats.total,
          color: AppColors.primary,
          icon: Icons.list_alt,
        ),
        const SizedBox(width: 10),
        _StatCard(
          label: 'Done',
          value: stats.byStatus['done'] ?? 0,
          color: AppColors.success,
          icon: Icons.check_circle_outline,
        ),
        const SizedBox(width: 10),
        _StatCard(
          label: 'In Progress',
          value: stats.byStatus['in_progress'] ?? 0,
          color: AppColors.info,
          icon: Icons.pending_outlined,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 6),
            Text(
              '$value',
              style: AppTextStyles.h2.copyWith(color: color),
            ),
            Text(label, style: AppTextStyles.caption),
          ],
        ),
      ),
    );
  }
}
