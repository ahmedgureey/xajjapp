import 'package:flutter/material.dart';

import '../../core/theme/design_tokens.dart';
import 'app_surface.dart';

/// Large checkbox row for the travel checklist. The whole row is tappable.
class ChecklistTile extends StatelessWidget {
  const ChecklistTile({
    super.key,
    required this.label,
    required this.checked,
    required this.onChanged,
    this.onOpen,
  });

  final String label;
  final bool checked;
  final ValueChanged<bool> onChanged;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return MergeSemantics(
      child: AppSurface(
        onTap: () => onChanged(!checked),
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.xxs,
          AppSpacing.xxs,
          AppSpacing.xs,
          AppSpacing.xxs,
        ),
        child: Row(
          children: [
            Checkbox(value: checked, onChanged: (v) => onChanged(v ?? false)),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyLarge!
                    .copyWith(color: checked ? p.textSecondary : p.textPrimary),
              ),
            ),
            if (onOpen != null)
              IconButton(
                onPressed: onOpen,
                icon: Icon(AppIcons.chevron, color: p.textSecondary),
              ),
          ],
        ),
      ),
    );
  }
}
