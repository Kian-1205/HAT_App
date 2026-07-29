import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/categories.dart';
import '../../data/models/habit.dart';
import '../../providers/habit_provider.dart';
import '../widgets/category_picker.dart';
import '../widgets/color_picker_widget.dart';

class EditHabitScreen extends StatefulWidget {
  final Habit habit;

  const EditHabitScreen({super.key, required this.habit});

  @override
  State<EditHabitScreen> createState() => _EditHabitScreenState();
}

class _EditHabitScreenState extends State<EditHabitScreen> {
  late TextEditingController _nameController;
  late HabitCategory _selectedCategory;
  late String _selectedColor;
  TimeOfDay? _reminderTime;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.habit.name);
    _selectedCategory = widget.habit.category;
    _selectedColor = widget.habit.color;
    if (widget.habit.reminderTime != null) {
      final parts = widget.habit.reminderTime!.split(':');
      _reminderTime = TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a habit name')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final provider = context.read<HabitProvider>();
    final updated = widget.habit.copyWith(
      name: _nameController.text.trim(),
      category: _selectedCategory,
      color: _selectedColor,
      reminderTime: _reminderTime != null
          ? '${_reminderTime!.hour.toString().padLeft(2, '0')}:${_reminderTime!.minute.toString().padLeft(2, '0')}'
          : null,
    );
    await provider.updateHabit(updated);

    if (mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _reminderTime ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (time != null) {
      setState(() => _reminderTime = time);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Habit'),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _save,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.accentGreen,
              textStyle: const TextStyle(fontWeight: FontWeight.w600),
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Name',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              hintText: 'e.g., Morning Run, Read 30 min',
              filled: true,
              fillColor:
                  Theme.of(context).colorScheme.surfaceContainerHighest,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 24),

          Text(
            'Category',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 12),
          CategoryPicker(
            selected: _selectedCategory,
            onSelected: (category) {
              setState(() {
                _selectedCategory = category;
                _selectedColor =
                    '#${categoryInfo[category]!.color.toARGB32().toRadixString(16).substring(2).toUpperCase()}';
              });
            },
          ),
          const SizedBox(height: 24),

          Text(
            'Color',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 12),
          ColorPickerWidget(
            selectedColor: _selectedColor,
            onColorSelected: (color) => setState(() => _selectedColor = color),
            colorOptions: ColorPickerWidget.defaultColorOptions,
          ),
          const SizedBox(height: 24),

          Text(
            'Reminder',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: _pickTime,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color:
                    Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.notifications_outlined),
                  const SizedBox(width: 12),
                  Text(
                    _reminderTime != null
                        ? _reminderTime!.format(context)
                        : 'Set reminder time (optional)',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          ),
          if (_reminderTime != null) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => setState(() => _reminderTime = null),
              child: const Text('Remove reminder'),
            ),
          ],
        ],
      ),
    );
  }
}
