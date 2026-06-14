import 'package:flutter/material.dart';

/// A selectable pill used across the app (task categories, and the theme /
/// palette / font pickers). Filled and borderless with no checkmark: a stadium
/// shape when unselected and the default rounded shape when selected, filled
/// with the primary color when selected.
class GritChoiceChip extends StatelessWidget {
  const GritChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.labelStyle,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  /// Optional base style for the label (e.g. a specific font family); the
  /// foreground color is applied on top based on selection.
  final TextStyle? labelStyle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ChoiceChip(
      label: Text(
        label,
        style: (labelStyle ?? const TextStyle()).copyWith(
          color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
        ),
      ),
      selected: selected,
      showCheckmark: false,
      side: BorderSide.none,
      shape: selected ? null : const StadiumBorder(),
      backgroundColor: scheme.surfaceContainerHighest,
      selectedColor: scheme.primary,
      onSelected: (_) => onSelected(),
    );
  }
}
