import 'package:flutter/material.dart';

class ColorPickerWidget extends StatelessWidget {
  final String selectedColor;
  final ValueChanged<String> onColorSelected;
  final List<String> colorOptions;

  const ColorPickerWidget({
    super.key,
    required this.selectedColor,
    required this.onColorSelected,
    required this.colorOptions,
  });

  static const List<String> defaultColorOptions = [
    '#FFB3B3',
    '#A3E4D7',
    '#C8F7DC',
    '#FFF0A3',
    '#C7B3F9',
    '#FFB6E1',
    '#A3C4FF',
    '#B89AE6',
    '#7EDCD5',
    '#C8CED0',
  ];

  Color _hexToColor(String hex) {
    return Color(int.parse(hex.replaceFirst('#', '0xFF')));
  }

  String _colorToHex(Color color) {
    return '#${color.toARGB32().toRadixString(16).substring(2).toUpperCase()}';
  }

  bool _isPreset(String hex) {
    return colorOptions.contains(hex);
  }

  Future<void> _openColorPicker(BuildContext context) async {
    final currentColor = _hexToColor(selectedColor);
    final picked = await showDialog<Color>(
      context: context,
      builder: (context) => _ColorPickerDialog(initialColor: currentColor),
    );
    if (picked != null) {
      onColorSelected(_colorToHex(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final crossAxisCount = width >= 500 ? 6 : 5;
        final spacing = 12.0;
        final swatchSize =
            (width - spacing * (crossAxisCount - 1)) / crossAxisCount;

        final allColors = [...colorOptions];
        final totalItems = allColors.length + 1;
        final rowCount = (totalItems / crossAxisCount).ceil();

        return SizedBox(
          height: rowCount * swatchSize + (rowCount - 1) * spacing,
          child: Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: [
              ...allColors.map((colorHex) {
                final color = _hexToColor(colorHex);
                final isSelected = selectedColor == colorHex;
                return GestureDetector(
                  onTap: () => onColorSelected(colorHex),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: swatchSize,
                    height: swatchSize,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(12),
                      border: isSelected
                          ? Border.all(
                              color: Theme.of(context).colorScheme.onSurface,
                              width: 3,
                            )
                          : null,
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, color: Colors.white, size: 20)
                        : null,
                  ),
                );
              }),
              if (!_isPreset(selectedColor))
                GestureDetector(
                  onTap: () => onColorSelected(selectedColor),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: swatchSize,
                    height: swatchSize,
                    decoration: BoxDecoration(
                      color: _hexToColor(selectedColor),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.onSurface,
                        width: 3,
                      ),
                    ),
                    child:
                        const Icon(Icons.check, color: Colors.white, size: 20),
                  ),
                ),
              GestureDetector(
                onTap: () => _openColorPicker(context),
                child: Container(
                  width: swatchSize,
                  height: swatchSize,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Theme.of(context).dividerColor,
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    Icons.palette_outlined,
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ColorPickerDialog extends StatefulWidget {
  final Color initialColor;

  const _ColorPickerDialog({required this.initialColor});

  @override
  State<_ColorPickerDialog> createState() => _ColorPickerDialogState();
}

class _ColorPickerDialogState extends State<_ColorPickerDialog> {
  late Color _selectedColor;
  late TextEditingController _rController;
  late TextEditingController _gController;
  late TextEditingController _bController;
  late TextEditingController _hexController;

  @override
  void initState() {
    super.initState();
    _selectedColor = widget.initialColor;
    _rController = TextEditingController(text: '${(_selectedColor.r * 255).round()}');
    _gController = TextEditingController(text: '${(_selectedColor.g * 255).round()}');
    _bController = TextEditingController(text: '${(_selectedColor.b * 255).round()}');
    _hexController = TextEditingController(
      text: _selectedColor.toARGB32().toRadixString(16).substring(2).toUpperCase(),
    );
  }

  @override
  void dispose() {
    _rController.dispose();
    _gController.dispose();
    _bController.dispose();
    _hexController.dispose();
    super.dispose();
  }

  void _updateFromSliders() {
    final r = (_selectedColor.r * 255).round();
    final g = (_selectedColor.g * 255).round();
    final b = (_selectedColor.b * 255).round();
    _rController.text = '$r';
    _gController.text = '$g';
    _bController.text = '$b';
    _hexController.text = _selectedColor.toARGB32().toRadixString(16).substring(2).toUpperCase();
  }

  void _updateFromRgbText() {
    final r = int.tryParse(_rController.text) ?? 0;
    final g = int.tryParse(_gController.text) ?? 0;
    final b = int.tryParse(_bController.text) ?? 0;
    setState(() {
      _selectedColor = Color.fromARGB(255, r.clamp(0, 255), g.clamp(0, 255), b.clamp(0, 255));
      _hexController.text = _selectedColor.toARGB32().toRadixString(16).substring(2).toUpperCase();
    });
  }

  void _updateFromHexText() {
    var hex = _hexController.text.replaceAll('#', '');
    if (hex.length == 6) {
      final value = int.tryParse('FF$hex', radix: 16);
      if (value != null) {
        setState(() {
          _selectedColor = Color(value);
          _rController.text = '${(_selectedColor.r * 255).round()}';
          _gController.text = '${(_selectedColor.g * 255).round()}';
          _bController.text = '${(_selectedColor.b * 255).round()}';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Pick a Color'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              height: 60,
              decoration: BoxDecoration(
                color: _selectedColor,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            const SizedBox(height: 16),
            _buildRgbRow('R', _rController, (v) {
              setState(() {
                _selectedColor = Color.fromARGB(255, v,
                    (_selectedColor.g * 255).round(), (_selectedColor.b * 255).round());
              });
              _updateFromSliders();
            }),
            const SizedBox(height: 8),
            _buildRgbRow('G', _gController, (v) {
              setState(() {
                _selectedColor = Color.fromARGB(255, (_selectedColor.r * 255).round(),
                    v, (_selectedColor.b * 255).round());
              });
              _updateFromSliders();
            }),
            const SizedBox(height: 8),
            _buildRgbRow('B', _bController, (v) {
              setState(() {
                _selectedColor = Color.fromARGB(255, (_selectedColor.r * 255).round(),
                    (_selectedColor.g * 255).round(), v);
              });
              _updateFromSliders();
            }),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('#', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(width: 4),
                Expanded(
                  child: TextField(
                    controller: _hexController,
                    maxLength: 6,
                    style: const TextStyle(fontSize: 14, fontFamily: 'monospace'),
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: 'FFFFFF',
                      filled: true,
                      fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                    onSubmitted: (_) => _updateFromHexText(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _selectedColor),
          child: const Text('Select'),
        ),
      ],
    );
  }

  Widget _buildRgbRow(String label, TextEditingController controller, ValueChanged<int> onChanged) {
    return Row(
      children: [
        SizedBox(
          width: 18,
          child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        ),
        Expanded(
          child: SliderTheme(
            data: SliderThemeData(
              activeTrackColor: label == 'R'
                  ? Colors.red
                  : label == 'G'
                      ? Colors.green
                      : Colors.blue,
              thumbColor: label == 'R'
                  ? Colors.red
                  : label == 'G'
                      ? Colors.green
                      : Colors.blue,
            ),
            child: Slider(
              value: double.tryParse(controller.text) ?? 0,
              min: 0,
              max: 255,
              onChanged: (v) => onChanged(v.round()),
            ),
          ),
        ),
        SizedBox(
          width: 52,
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            style: const TextStyle(fontSize: 13, fontFamily: 'monospace'),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
            onSubmitted: (_) => _updateFromRgbText(),
          ),
        ),
      ],
    );
  }
}
