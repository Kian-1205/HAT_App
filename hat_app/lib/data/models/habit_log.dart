import 'package:hive/hive.dart';

part 'habit_log.g.dart';

@HiveType(typeId: 2)
class HabitLog extends HiveObject {
  @HiveField(0)
  final String habitId;

  @HiveField(1)
  final DateTime date;

  @HiveField(2)
  bool completed;

  @HiveField(3)
  DateTime? completedAt;

  HabitLog({
    required this.habitId,
    required this.date,
    this.completed = false,
    this.completedAt,
  });

  String get dateKey =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
