import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/habit_provider.dart';
import '../../data/models/habit.dart';
import '../../core/constants/categories.dart';
import '../../core/constants/colors.dart';
import '../widgets/theme_toggle.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with TickerProviderStateMixin {
  final GlobalKey _toggleKey = GlobalKey();
  late AnimationController _expandController;
  late AnimationController _fadeController;
  late AnimationController _headerFooterController;
  late Animation<double> _expandAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _headerFooterAnimation;
  Offset _rippleCenter = Offset.zero;
  double _rippleMaxRadius = 0;
  double _rippleRadius = 0;
  bool _rippleActive = false;
  bool _wasDarkMode = false;
  Color? _oldHeaderColor;
  Color? _oldBodyLargeColor;
  Color? _oldBodyMediumColor;

  @override
  void initState() {
    super.initState();
    _expandController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _headerFooterController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _expandAnimation = CurvedAnimation(
      parent: _expandController,
      curve: Curves.linear,
    );
    _fadeAnimation = Tween<double>(begin: 1, end: 0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );
    _headerFooterAnimation = CurvedAnimation(
      parent: _headerFooterController,
      curve: Curves.easeInOut,
    );
    _expandAnimation.addListener(() {
      setState(() {
        _rippleRadius = _rippleMaxRadius * _expandAnimation.value;
      });
    });
  }

  @override
  void dispose() {
    _expandController.dispose();
    _fadeController.dispose();
    _headerFooterController.dispose();
    super.dispose();
  }

  void _handleToggle() {
    if (_expandController.isAnimating) return;
    _fadeController.reset();
    _headerFooterController.reset();

    final renderBox =
        _toggleKey.currentContext!.findRenderObject() as RenderBox;
    final size = renderBox.size;
    final offset = renderBox.localToGlobal(Offset.zero);

    _rippleCenter = Offset(
      offset.dx + size.width / 2,
      offset.dy + size.height / 2,
    );

    final screenSize = MediaQuery.of(context).size;
    _rippleMaxRadius = sqrt(
      screenSize.width * screenSize.width +
          screenSize.height * screenSize.height,
    );

    final themeProvider = context.read<ThemeProvider>();
    _wasDarkMode = themeProvider.isDarkMode;
    _oldHeaderColor = Theme.of(context).textTheme.headlineMedium?.color;
    _oldBodyLargeColor = Theme.of(context).textTheme.bodyLarge?.color;
    _oldBodyMediumColor = Theme.of(context).textTheme.bodyMedium?.color;
    _rippleActive = true;
    _rippleRadius = 0;

    _expandController.forward(from: 0).then((_) {
      themeProvider.toggleTheme();
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          _fadeController.forward().then((_) {
            _rippleActive = false;
          });
        }
      });
    });

    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted) _headerFooterController.forward();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
          body: Stack(
            children: [
              if (_rippleActive)
                AnimatedBuilder(
                  animation: _fadeAnimation,
                  builder: (context, _) {
                    return Positioned.fill(
                      child: Opacity(
                        opacity: _fadeAnimation.value,
                        child: CustomPaint(
                          painter: _RipplePainter(
                            center: _rippleCenter,
                            radius: _rippleRadius,
                            color: _wasDarkMode
                                ? AppColors.lightBackground
                                : AppColors.darkBackground,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ListView(
                padding: EdgeInsets.zero,
                children: [
                  const SizedBox(height: 8),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: AnimatedBuilder(
                      animation: _headerFooterAnimation,
                      builder: (context, _) {
                        return _TimedRippleText(
                          data: 'Appearance',
                          style: Theme.of(context).textTheme.headlineMedium,
                          fromColor: _oldHeaderColor,
                          toColor: Theme.of(context).textTheme.headlineMedium?.color,
                          progress: _headerFooterAnimation.value,
                        );
                      },
                    ),
                  ),
                  Center(
                    child: ThemeToggle(
                      toggleKey: _toggleKey,
                      isDarkMode: isDark,
                      onToggle: _handleToggle,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: _RippleText(
                      data: isDark ? 'Dark Mode' : 'Light Mode',
                      style: Theme.of(context).textTheme.bodyMedium,
                      rippleCenter: _rippleCenter,
                      rippleRadius: _rippleRadius,
                      rippleActive: _rippleActive,
                      wasDark: _wasDarkMode,
                    ),
                  ),
                  const Divider(),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: _RippleText(
                      data: 'Manage Habits',
                      style: Theme.of(context).textTheme.headlineMedium,
                      rippleCenter: _rippleCenter,
                      rippleRadius: _rippleRadius,
                      rippleActive: _rippleActive,
                      wasDark: _wasDarkMode,
                    ),
                  ),
                  Consumer<HabitProvider>(
                    builder: (context, provider, child) {
                      final habits = provider.allHabits;
                      if (habits.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('No habits to manage'),
                        );
                      }

                      return Column(
                        children: habits.map((habit) {
                          final info = categoryInfo[habit.category]!;
                          final catColor = Color(
                              int.parse(habit.color.replaceFirst('#', '0xFF')));

                          return ListTile(
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: catColor.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(info.icon, color: catColor, size: 20),
                            ),
                            title: _RippleText(
                              data: habit.name,
                              style: Theme.of(context).textTheme.bodyLarge,
                              rippleCenter: _rippleCenter,
                              rippleRadius: _rippleRadius,
                              rippleActive: _rippleActive,
                              wasDark: _wasDarkMode,
                            ),
                            subtitle: _RippleText(
                              data: info.name,
                              style: Theme.of(context).textTheme.bodyMedium,
                              rippleCenter: _rippleCenter,
                              rippleRadius: _rippleRadius,
                              rippleActive: _rippleActive,
                              wasDark: _wasDarkMode,
                            ),
                            trailing: PopupMenuButton(
                              itemBuilder: (context) => [
                                const PopupMenuItem(
                                  value: 'edit',
                                  child: Row(
                                    children: [
                                      Icon(Icons.edit, size: 18),
                                      SizedBox(width: 8),
                                      Text('Edit'),
                                    ],
                                  ),
                                ),
                                const PopupMenuItem(
                                  value: 'archive',
                                  child: Row(
                                    children: [
                                      Icon(Icons.archive, size: 18),
                                      SizedBox(width: 8),
                                      Text('Archive'),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      Icon(Icons.delete,
                                          size: 18,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .error),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Delete',
                                        style: TextStyle(
                                          color:
                                              Theme.of(context).colorScheme.error,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              onSelected: (value) {
                                if (value == 'edit') {
                                  Navigator.pushNamed(context, '/edit-habit',
                                      arguments: habit);
                                } else if (value == 'archive') {
                                  provider.archiveHabit(habit.id);
                                } else if (value == 'delete') {
                                  _confirmDelete(context, provider, habit);
                                }
                              },
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                  const Divider(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Data',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        TextButton.icon(
                          onPressed: () => _confirmClearData(context),
                          icon: const Icon(Icons.delete_sweep_outlined),
                          label: const Text('Clear All Data'),
                          style: TextButton.styleFrom(
                            foregroundColor: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: AnimatedBuilder(
                      animation: _headerFooterAnimation,
                      builder: (context, _) {
                        return _TimedRippleText(
                          data: 'HAT - Habit App Tracker',
                          style: Theme.of(context).textTheme.bodyLarge,
                          fromColor: _oldBodyLargeColor,
                          toColor: Theme.of(context).textTheme.bodyLarge?.color,
                          progress: _headerFooterAnimation.value,
                        );
                      },
                    ),
                    subtitle: AnimatedBuilder(
                      animation: _headerFooterAnimation,
                      builder: (context, _) {
                        return _TimedRippleText(
                          data: 'Version 1.0.0',
                          style: Theme.of(context).textTheme.bodyMedium,
                          fromColor: _oldBodyMediumColor,
                          toColor: Theme.of(context).textTheme.bodyMedium?.color,
                          progress: _headerFooterAnimation.value,
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ],
          ),
    );
  }

  void _confirmDelete(
      BuildContext context, HabitProvider provider, Habit habit) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Habit'),
        content: Text('Are you sure you want to delete "${habit.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              provider.deleteHabit(habit.id);
              Navigator.pop(context);
            },
            child: Text(
              'Delete',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmClearData(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text(
          'This will permanently delete all habits, logs, and settings. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<HabitProvider>().clearAllData();
              Navigator.pop(context);
            },
            child: Text(
              'Clear Everything',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
  }
}

class _RippleText extends StatelessWidget {
  final String data;
  final TextStyle? style;
  final Offset rippleCenter;
  final double rippleRadius;
  final bool rippleActive;
  final bool wasDark;
  final GlobalKey _key = GlobalKey();

  _RippleText({
    required this.data,
    this.style,
    required this.rippleCenter,
    required this.rippleRadius,
    required this.rippleActive,
    required this.wasDark,
  });

  @override
  Widget build(BuildContext context) {
    Color? computedColor = style?.color;

    if (rippleActive && computedColor != null) {
      final renderBox =
          _key.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox != null) {
        final offset = renderBox.localToGlobal(Offset.zero);
        final center = Offset(
          offset.dx + renderBox.size.width / 2,
          offset.dy + renderBox.size.height / 2,
        );

        final distance = (center - rippleCenter).distance;
        const edgeWidth = 150.0;

        double coverage;
        if (distance <= rippleRadius - edgeWidth) {
          coverage = 1.0;
        } else if (distance >= rippleRadius + edgeWidth) {
          coverage = 0.0;
        } else {
          coverage =
              1.0 - (distance - (rippleRadius - edgeWidth)) / (edgeWidth * 2);
        }

        coverage = coverage.clamp(0.0, 1.0);

        if (coverage > 0) {
          final invertedColor =
              wasDark ? AppColors.darkText : AppColors.lightText;
          computedColor = Color.lerp(computedColor, invertedColor, coverage);
        }
      }
    }

    return Text(
      data,
      key: _key,
      style: style?.copyWith(color: computedColor),
    );
  }
}

class _TimedRippleText extends StatelessWidget {
  final String data;
  final TextStyle? style;
  final Color? fromColor;
  final Color? toColor;
  final double progress;

  const _TimedRippleText({
    required this.data,
    this.style,
    this.fromColor,
    this.toColor,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final computedColor = (fromColor == null || progress >= 1.0)
        ? toColor
        : Color.lerp(fromColor, toColor, progress);

    return Text(
      data,
      style: style?.copyWith(color: computedColor),
    );
  }
}

class _RipplePainter extends CustomPainter {
  final Offset center;
  final double radius;
  final Color color;

  _RipplePainter({
    required this.center,
    required this.radius,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (radius <= 0) return;
    final paint = Paint()..color = color;
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _RipplePainter oldDelegate) =>
      oldDelegate.radius != radius || oldDelegate.color != color;
}
