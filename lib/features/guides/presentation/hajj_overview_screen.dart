import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import 'guide_links.dart';

/// S08 One Hajj type: overview and step structure. The steps are not
/// listed until scholars approve them, so this screen shows the sections
/// with a clear "pending review" state instead of invented steps.
class HajjOverviewScreen extends StatelessWidget {
  const HajjOverviewScreen({super.key, required this.type});

  final String type;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return AppScrollPage(
      screenId: 'S08',
      title: l10n.hajjTypeTitle(type),
      overline: l10n.hajjTypeArabic(type),
      children: [
        const PendingNotice.content(),
        SectionHeader(title: l10n.sectionOverview),
        const PendingSection(),
        SectionHeader(title: l10n.sectionSteps),
        const PendingSection(),
        const GuideMoreLinks(ritual: 'hajj'),
      ],
    );
  }
}
