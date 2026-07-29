import 'package:flutter/material.dart';
import '../../data/models/habit.dart';

class CategoryInfo {
  final String name;
  final IconData icon;
  final Color color;

  const CategoryInfo({
    required this.name,
    required this.icon,
    required this.color,
  });
}

const Map<HabitCategory, CategoryInfo> categoryInfo = {
  HabitCategory.health: CategoryInfo(
    name: 'Health & Fitness',
    icon: Icons.favorite_outline,
    color: Color(0xFFFF6B6B),
  ),
  HabitCategory.productivity: CategoryInfo(
    name: 'Productivity',
    icon: Icons.psychology_outlined,
    color: Color(0xFF4ECDC4),
  ),
  HabitCategory.mindfulness: CategoryInfo(
    name: 'Mindfulness',
    icon: Icons.spa_outlined,
    color: Color(0xFFA8E6CF),
  ),
  HabitCategory.selfCare: CategoryInfo(
    name: 'Self-Care',
    icon: Icons.star_outline,
    color: Color(0xFFFFD93D),
  ),
  HabitCategory.social: CategoryInfo(
    name: 'Social',
    icon: Icons.people_outline,
    color: Color(0xFF6C5CE7),
  ),
  HabitCategory.custom: CategoryInfo(
    name: 'Custom',
    icon: Icons.tune,
    color: Color(0xFF95A5A6),
  ),
};
