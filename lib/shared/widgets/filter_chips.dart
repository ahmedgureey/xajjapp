import 'package:flutter/material.dart';

import '../../core/theme/design_tokens.dart';

/// Single-choice row of filter chips (Search, Bookmarks). Wraps onto more
/// lines instead of overflowing with large text.
class FilterChips extends StatelessWidget {
  const FilterChips({
    super.key,
    required this.ids,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
    this.keyPrefix = 'filter',
  });

  final List<String> ids;
  final String selected;
  final String Function(String id) labelOf;
  final ValueChanged<String> onSelected;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final String id in ids)
          ChoiceChip(
            key: ValueKey('$keyPrefix-$id'),
            label: Text(labelOf(id)),
            selected: id == selected,
            onSelected: (_) => onSelected(id),
          ),
      ],
    );
  }
}
