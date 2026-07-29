import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/date_helpers.dart';
import '../../providers/habit_provider.dart';
import '../widgets/habit_card.dart';
import '../widgets/progress_ring.dart';
import '../widgets/empty_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<HabitProvider>(
      builder: (context, provider, child) {
        final habits = provider.habits;
        final completed = provider.getCompletedToday();
        final total = provider.totalHabits;
        final progress = provider.todayProgress;

        return Scaffold(
          appBar: AppBar(
            title: const SizedBox.shrink(),
            toolbarHeight: 0,
          ),
          body: habits.isEmpty
              ? const EmptyState(
                  title: 'No Habits Yet',
                  subtitle:
                      'Tap the + button below to add your first habit and start tracking!',
                  icon: Icons.playlist_add,
                )
              : RefreshIndicator(
                  onRefresh: () async {},
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      const SizedBox(height: 8),
                      Text(
                        DateHelpers.getGreeting(),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      Text(
                        DateHelpers.formatFullDate(DateTime.now()),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 36),
                      Center(
                        child: Text(
                          'HAT',
                          style: Theme.of(context).textTheme.headlineLarge,
                        ),
                      ),
                      const SizedBox(height: 36),
                      Center(
                        child: ProgressRing(
                          progress: progress,
                          size: 130,
                          strokeWidth: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: Text(
                          '$completed of $total habits completed',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      const SizedBox(height: 28),
                      Text(
                        "Today's Habits",
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 12),
                      ...habits.map(
                        (habit) => HabitCard(
                          habit: habit,
                          isCompleted:
                              provider.isCompleted(habit.id, DateTime.now()),
                          onToggle: () => provider.toggleCompletion(
                            habit.id,
                            DateTime.now(),
                          ),
                          onEdit: () {
                            Navigator.pushNamed(
                              context,
                              '/edit-habit',
                              arguments: habit,
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => Navigator.pushNamed(context, '/add-habit'),
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}
