import 'package:flutter/material.dart';
import '../../core/constants/categories.dart';
import '../../data/models/habit.dart';

class CategoryPicker extends StatelessWidget {
  final HabitCategory selected;
  final ValueChanged<HabitCategory> onSelected;

  const CategoryPicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final crossAxisCount = width >= 500 ? 3 : 2;
        final spacing = 12.0;
        final itemWidth = (width - spacing * (crossAxisCount - 1)) / crossAxisCount;
        final itemHeight = itemWidth * 0.55;
        final rowCount = (HabitCategory.values.length / crossAxisCount).ceil();

        return SizedBox(
          height: rowCount * itemHeight + (rowCount - 1) * spacing,
          child: Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: HabitCategory.values.map((category) {
              final info = categoryInfo[category]!;
              final isSelected = category == selected;

              return GestureDetector(
                onTap: () => onSelected(category),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: itemWidth,
                  height: itemHeight,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? info.color.withValues(alpha: 0.2)
                        : Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? info.color : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        info.icon,
                        color: isSelected
                            ? info.color
                            : Theme.of(context).textTheme.bodyMedium?.color,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          info.name,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontSize: 12,
                                color: isSelected ? info.color : null,
                                fontWeight:
                                    isSelected ? FontWeight.w600 : FontWeight.normal,
                              ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }
}
