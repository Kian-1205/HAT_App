import 'package:hive/hive.dart';

part 'habit.g.dart';

@HiveType(typeId: 0)
enum HabitCategory {
  @HiveField(0)
  health,
  @HiveField(1)
  productivity,
  @HiveField(2)
  mindfulness,
  @HiveField(3)
  selfCare,
  @HiveField(4)
  social,
  @HiveField(5)
  custom,
}

@HiveType(typeId: 1)
class Habit extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  HabitCategory category;

  @HiveField(3)
  String color;

  @HiveField(4)
  String? reminderTime;

  @HiveField(5)
  final DateTime createdAt;

  @HiveField(6)
  bool isArchived;

  Habit({
    required this.id,
    required this.name,
    required this.category,
    required this.color,
    this.reminderTime,
    required this.createdAt,
    this.isArchived = false,
  });

  Habit copyWith({
    String? name,
    HabitCategory? category,
    String? color,
    String? reminderTime,
    bool? isArchived,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      color: color ?? this.color,
      reminderTime: reminderTime ?? this.reminderTime,
      createdAt: createdAt,
      isArchived: isArchived ?? this.isArchived,
    );
  }
}
