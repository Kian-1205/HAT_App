import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';

class ThemeToggle extends StatelessWidget {
  final bool isDarkMode;
  final VoidCallback onToggle;
  final GlobalKey? toggleKey;

  const ThemeToggle({
    super.key,
    required this.isDarkMode,
    required this.onToggle,
    this.toggleKey,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: toggleKey,
      onTap: onToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDarkMode
              ? AppColors.lightCard
              : AppColors.darkCard,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: Icon(
            isDarkMode
                ? Icons.light_mode_rounded
                : Icons.dark_mode_rounded,
            key: ValueKey(isDarkMode),
            color: isDarkMode
                ? AppColors.darkBackground
                : Colors.white,
            size: 32,
          ),
        ),
      ),
    );
  }
}
