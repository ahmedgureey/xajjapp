import 'package:flutter/material.dart';

import '../../core/content/content_repository.dart';
import '../../core/state/app_scope.dart';
import '../../core/theme/design_tokens.dart';
import 'state_views.dart';

/// Builds once the bundled religious content is loaded (offline, from the
/// asset bundle). Shows [loading] until then, and an error with Retry if
/// loading failed (Phase 19, BUG-008: it used to stay on [loading]).
class ContentBuilder extends StatefulWidget {
  const ContentBuilder({super.key, required this.builder, this.loading});

  final Widget Function(BuildContext context, ContentSnapshot content) builder;
  final Widget? loading;

  @override
  State<ContentBuilder> createState() => _ContentBuilderState();
}

class _ContentBuilderState extends State<ContentBuilder> {
  @override
  Widget build(BuildContext context) {
    final ContentRepository repo = AppScope.of(context).content;
    return FutureBuilder<ContentSnapshot>(
      future: repo.load(),
      initialData: repo.loaded,
      builder: (context, snap) {
        final ContentSnapshot? content = snap.data;
        if (content != null) return widget.builder(context, content);
        if (snap.hasError) {
          return Center(
            child: ErrorState(
              key: const ValueKey('content-error'),
              onRetry: () => setState(() {}),
            ),
          );
        }
        // Static (not animated): local files load in a few milliseconds.
        return widget.loading ?? const SizedBox(height: AppSpacing.xxl);
      },
    );
  }
}

/// Label and notice above draft (not yet reviewed) guide content.
class DraftContentNotice extends StatelessWidget {
  const DraftContentNotice({super.key});

  @override
  Widget build(BuildContext context) {
    // Hidden at the owner's request (after Phase 20). The widget is kept
    // so it can be shown again; the publication policy still hides
    // unapproved content in production builds.
    return const SizedBox.shrink();
  }
}
