import 'package:flutter/material.dart';

import '../../../core/config/app_config.dart';
import '../../../core/data/asset_paths.dart';
import '../../../core/state/app_scope.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/placeholder_screen.dart';

/// S30 placeholder (Phase 02). Reads the bundled manifest to prove that
/// offline asset loading works. Final UI in Phase 09.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Future<Map<String, Object?>> manifest = AppScope.of(context)
        .jsonLoader
        .loadObject(AssetPaths.manifest);
    return PlaceholderScreen(
      screenId: 'S30',
      title: 'About',
      children: [
        FutureBuilder<Map<String, Object?>>(
          future: manifest,
          builder: (context, snapshot) {
            final Object? version = snapshot.data?['contentVersion'];
            final String text = snapshot.hasError
                ? snapshot.error.toString()
                : context.l10n.aboutContentVersion(
                    version is String ? version : '…',
                  );
            return ListTile(
              title: Text(text),
              subtitle: Text('channel: ${AppConfig.contentChannel.name}'),
            );
          },
        ),
      ],
    );
  }
}
