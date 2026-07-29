import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../core/utils/date_helpers.dart';
import '../../providers/habit_provider.dart';
import '../widgets/progress_ring.dart';
import '../widgets/monthly_heatmap.dart';
import '../widgets/empty_state.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  late int _selectedYear;
  late int _selectedMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedYear = now.year;
    _selectedMonth = now.month;
  }

  void _previousMonth() {
    setState(() {
      _selectedMonth--;
      if (_selectedMonth < 1) {
        _selectedMonth = 12;
        _selectedYear--;
      }
    });
  }

  void _nextMonth() {
    setState(() {
      _selectedMonth++;
      if (_selectedMonth > 12) {
        _selectedMonth = 1;
        _selectedYear++;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HabitProvider>(
      builder: (context, provider, child) {

        return Scaffold(
          appBar: AppBar(
            title: const Text('Statistics'),
          ),
          body: provider.totalHabits == 0
              ? const EmptyState(
                  title: 'No Data Yet',
                  subtitle:
                      'Add some habits and start tracking to see your progress here!',
                  icon: Icons.bar_chart,
                )
              : ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    const SizedBox(height: 8),
                    Text(
                      'Weekly Progress',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 16),
                    _WeeklyDayRings(provider: provider),
                    const SizedBox(height: 32),
                    Wrap(
                      alignment: WrapAlignment.center,
                      runAlignment: WrapAlignment.center,
                      children: [
                        Text(
                          'Monthly Overview',
                          style:
                              Theme.of(context).textTheme.headlineMedium,
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: _previousMonth,
                              icon: const Icon(Icons.chevron_left),
                            ),
                            Text(
                              DateHelpers.formatMonthYear(
                                  DateTime(_selectedYear, _selectedMonth)),
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            IconButton(
                              onPressed: _nextMonth,
                              icon: const Icon(Icons.chevron_right),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    MonthlyHeatmap(
                      year: _selectedYear,
                      month: _selectedMonth,
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
        );
      },
    );
  }
}

class _WeeklyDayRings extends StatelessWidget {
  final HabitProvider provider;

  const _WeeklyDayRings({required this.provider});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final weekStart = DateHelpers.getWeekStart(now);
    final dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Wrap(
      alignment: WrapAlignment.center,
      runSpacing: 16,
      spacing: 12,
      children: List.generate(7, (index) {
            final day = weekStart.add(Duration(days: index));
            final isToday = DateHelpers.isToday(day);
            final completed = provider.getCompletedCount(day);
            final total = provider.totalHabits;
            final ratio = total > 0 ? completed / total : 0.0;

            return Column(
              children: [
                Text(
                  dayLabels[index],
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 12,
                        fontWeight:
                            isToday ? FontWeight.bold : FontWeight.normal,
                        color: isToday
                            ? AppColors.accentGreen
                            : null,
                      ),
                ),
                const SizedBox(height: 8),
                ProgressRing(
                  progress: ratio,
                  size: 52,
                  strokeWidth: 5,
                  showLabel: false,
                ),
                const SizedBox(height: 6),
                Text(
                  '$completed/$total',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 11,
                      ),
                ),
              ],
            );
          }),
    );
  }
}
