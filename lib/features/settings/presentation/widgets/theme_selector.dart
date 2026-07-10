import 'package:flutter/material.dart';

class ThemeSelector extends StatelessWidget {
  final String selectedMode;
  final ValueChanged<String> onSelected;

  const ThemeSelector({
    Key? key,
    required this.selectedMode,
    required this.onSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final modes = ['system', 'light', 'dark'];
    const skyBlue = Color(0xFF1390D8);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: modes.map((mode) {
          final isSelected = selectedMode == mode;
          String label = mode.toUpperCase();

          return ChoiceChip(
            label: Text(label),
            selected: isSelected,
            onSelected: (val) {
              if (val) onSelected(mode);
            },
            selectedColor: skyBlue.withOpacity(0.14),
            checkmarkColor: skyBlue,
            labelStyle: TextStyle(
              color: isSelected
                  ? skyBlue
                  : Theme.of(context).textTheme.bodyMedium?.color,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              fontSize: 12,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: isSelected ? skyBlue : Colors.transparent,
                width: 1,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
