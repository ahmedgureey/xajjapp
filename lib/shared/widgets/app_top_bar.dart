import 'package:flutter/material.dart';

import '../../core/theme/design_tokens.dart';
import '../../l10n/l10n.dart';

/// App bar from the reference: back chevron, bold centred title, optional
/// small overline above the title ("Tallaabada 05" / "Dawaafka").
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({
    super.key,
    required this.title,
    this.overline,
    this.actions,
    this.showBack,
  });

  final String title;
  final String? overline;
  final List<Widget>? actions;

  /// Defaults to "show if the route can pop".
  final bool? showBack;

  @override
  Size get preferredSize => Size.fromHeight(
    overline == null ? kToolbarHeight + 8 : kToolbarHeight + 28,
  );

  @override
  Widget build(BuildContext context) {
    final TextTheme t = Theme.of(context).textTheme;
    final bool canPop = showBack ?? (ModalRoute.of(context)?.canPop ?? false);
    return AppBar(
      toolbarHeight: preferredSize.height,
      automaticallyImplyLeading: false,
      leading: canPop
          ? IconButton(
              icon: const Icon(AppIcons.back),
              tooltip: context.l10n.back,
              onPressed: () => Navigator.of(context).maybePop(),
            )
          : null,
      title: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (overline != null)
            Text(
              overline!,
              style: t.bodyMedium!.copyWith(color: context.palette.textPrimary),
            ),
          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
      actions: actions,
    );
  }
}

/// Section title inside a screen, with an optional action ("Dhammaan").
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        top: AppSpacing.lg,
        bottom: AppSpacing.xs,
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: Theme.of(context).textTheme.titleLarge),
            ),
          ),
          if (actionLabel != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}
