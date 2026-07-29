import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../core/utils/date_helpers.dart';
import '../../providers/habit_provider.dart';

class MonthlyHeatmap extends StatelessWidget {
  final int year;
  final int month;

  const MonthlyHeatmap({
    super.key,
    required this.year,
    required this.month,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.read<HabitProvider>();
    final daysInMonth = DateHelpers.getDaysInMonth(year, month);
    final firstDay = DateHelpers.getFirstDayOfMonth(year, month);
    final startWeekday = firstDay.weekday;
    final today = DateTime.now();

    final cells = <Widget>[];

    for (int i = 1; i < startWeekday; i++) {
      cells.add(const SizedBox());
    }

    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(year, month, day);
      final isToday = DateHelpers.isToday(date);
      final completed = provider.getCompletedCount(date);
      final total = provider.totalHabits;
      final ratio = total > 0 ? completed / total : 0.0;
      final isFuture = date.isAfter(today);

      cells.add(
        _HeatmapCell(
          day: day,
          ratio: ratio,
          isToday: isToday,
          isFuture: isFuture,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
              .map((d) => Text(
                    d,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ))
              .toList(),
        ),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
          children: cells,
        ),
      ],
    );
  }
}

class _HeatmapCell extends StatelessWidget {
  final int day;
  final double ratio;
  final bool isToday;
  final bool isFuture;

  const _HeatmapCell({
    required this.day,
    required this.ratio,
    required this.isToday,
    required this.isFuture,
  });

  @override
  Widget build(BuildContext context) {
    final color = isFuture
        ? Theme.of(context).colorScheme.surfaceContainerHighest
        : Color.lerp(
            Theme.of(context).colorScheme.surfaceContainerHighest,
            AppColors.accentGreen,
            ratio,
          );

    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
        border: isToday
            ? Border.all(
                color: AppColors.accentGreen,
                width: 2,
              )
            : null,
      ),
      child: Center(
        child: Text(
          '$day',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 11,
                color: isFuture
                    ? Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.3)
                    : Theme.of(context).textTheme.bodyMedium?.color,
              ),
        ),
      ),
    );
  }
}
