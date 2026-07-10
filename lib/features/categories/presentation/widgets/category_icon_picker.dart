import 'package:flutter/material.dart';
import 'category_constants.dart';

/// Material 3 bottom-sheet icon picker for category icons.
class CategoryIconPicker extends StatefulWidget {
  final String selectedIcon;
  final ValueChanged<String> onIconSelected;

  const CategoryIconPicker({
    Key? key,
    required this.selectedIcon,
    required this.onIconSelected,
  }) : super(key: key);

  static Future<String?> show(
    BuildContext context, {
    required String currentIcon,
  }) async {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => CategoryIconPicker(
        selectedIcon: currentIcon,
        onIconSelected: (icon) => Navigator.of(ctx).pop(icon),
      ),
    );
  }

  @override
  State<CategoryIconPicker> createState() => _CategoryIconPickerState();
}

class _CategoryIconPickerState extends State<CategoryIconPicker> {
  late String _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.selectedIcon;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.85,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: isDark ? Colors.grey[900] : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Drag handle
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.dividerColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Choose Icon',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: GridView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: kCategoryIcons.length,
                  itemBuilder: (context, i) {
                    final entry = kCategoryIcons[i] as Map<String, dynamic>;
                    final iconName = entry['name'] as String;
                    final label = entry['label'] as String;
                    final isSelected = _selected == iconName;
                    final accentColor = const Color(0xFF0CA678);

                    return Semantics(
                      label: '$label icon',
                      selected: isSelected,
                      button: true,
                      child: GestureDetector(
                        onTap: () {
                          setState(() => _selected = iconName);
                          widget.onIconSelected(iconName);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? accentColor.withOpacity(0.12)
                                : (isDark
                                      ? Colors.grey[800]
                                      : Colors.grey[100]),
                            borderRadius: BorderRadius.circular(14),
                            border: isSelected
                                ? Border.all(color: accentColor, width: 2)
                                : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                categoryIconData(iconName),
                                color: isSelected
                                    ? accentColor
                                    : theme.iconTheme.color,
                                size: 26,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                label,
                                style: TextStyle(
                                  fontSize: 9,
                                  color: isSelected
                                      ? accentColor
                                      : theme.hintColor,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
