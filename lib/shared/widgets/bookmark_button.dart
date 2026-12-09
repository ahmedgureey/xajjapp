import 'package:flutter/material.dart';

import '../../core/state/app_scope.dart';
import '../../core/state/bookmarks_controller.dart';
import '../../core/theme/design_tokens.dart';
import '../../l10n/l10n.dart';
import 'state_views.dart';

/// The one bookmark toggle used everywhere (Phase 15): outlined when not
/// saved, filled gold when saved, with a short confirmation. It listens to
/// [BookmarksController], so every screen shows the same state at once.
class BookmarkButton extends StatelessWidget {
  const BookmarkButton({
    super.key,
    required this.bookmarkKey,
    this.addLabel,
    this.removeLabel,
    this.showNote = true,
  });

  /// Stable content key, for example `step:umrah_tawaf`.
  final String bookmarkKey;
  final String? addLabel;
  final String? removeLabel;

  /// Show "Saved" / "Removed" in a snack bar.
  final bool showNote;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final BookmarksController? bookmarks = AppScope.maybeOf(context)?.bookmarks;
    if (bookmarks == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: bookmarks,
      builder: (context, _) {
        final bool saved = bookmarks.contains(bookmarkKey);
        return IconButton(
          tooltip: saved
              ? (removeLabel ?? l10n.bookmarkRemove)
              : (addLabel ?? l10n.bookmarkAdd),
          isSelected: saved,
          onPressed: () async {
            await bookmarks.toggle(bookmarkKey);
            if (!showNote || !context.mounted) return;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    saved ? l10n.bookmarkRemovedNote : l10n.bookmarkSavedNote,
                  ),
                ),
              );
          },
          icon: Icon(
            saved ? AppIcons.bookmarkSelected : AppIcons.bookmark,
            color: saved ? context.palette.goldText : null,
          ),
        );
      },
    );
  }
}

/// Shown when a link or a saved item points to content this build cannot
/// show (removed, changed, or not approved). Offers to remove the saved
/// item, if there is one.
class ContentUnavailable extends StatelessWidget {
  const ContentUnavailable({super.key, required this.bookmarkKey});

  final String bookmarkKey;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final BookmarksController bookmarks = AppScope.of(context).bookmarks;
    return ListenableBuilder(
      listenable: bookmarks,
      builder: (context, _) => EmptyState(
        key: const ValueKey('content-unavailable'),
        icon: AppIcons.info,
        title: l10n.contentUnavailableTitle,
        message: l10n.contentUnavailableBody,
        actionLabel: bookmarks.contains(bookmarkKey)
            ? l10n.bookmarkRemove
            : null,
        onAction: bookmarks.contains(bookmarkKey)
            ? () => bookmarks.remove(bookmarkKey)
            : null,
      ),
    );
  }
}
