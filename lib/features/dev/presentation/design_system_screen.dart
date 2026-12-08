import 'package:flutter/material.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';

/// DEVELOPMENT ONLY — component showcase (Phase 03).
///
/// Not registered in release builds (see `createAppRouter`). Every text
/// here is labelled sample/placeholder content. Nothing on this screen is
/// approved religious content: Arabic samples are neutral sentences, and
/// illustrations are empty placeholders.
class DesignSystemScreen extends StatefulWidget {
  const DesignSystemScreen({super.key});

  @override
  State<DesignSystemScreen> createState() => _DesignSystemScreenState();
}

enum _ThemeChoice { light, dark, both }

class _DesignSystemScreenState extends State<DesignSystemScreen> {
  _ThemeChoice _theme = _ThemeChoice.both;
  bool _rtl = false;

  @override
  Widget build(BuildContext context) {
    final Widget galleries = Directionality(
      textDirection: _rtl ? TextDirection.rtl : TextDirection.ltr,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_theme != _ThemeChoice.dark)
            _ThemedGallery(theme: AppTheme.light(), label: 'Light mode'),
          if (_theme != _ThemeChoice.light)
            _ThemedGallery(theme: AppTheme.dark(), label: 'Dark mode'),
        ],
      ),
    );

    return Scaffold(
      appBar: AppTopBar(title: context.l10n.designSystemTitle),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.screen,
              0,
              AppSpacing.screen,
              AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const InfoNote(
                  text: 'Development preview. All content is sample text. Nothing here is approved religious content.',
                ),
                const SizedBox(height: AppSpacing.md),
                AppSegmentedControl(
                  key: const ValueKey('ds-theme'),
                  labels: const ['Light', 'Dark', 'Both'],
                  selectedIndex: _theme.index,
                  onChanged: (i) =>
                      setState(() => _theme = _ThemeChoice.values[i]),
                ),
                const SizedBox(height: AppSpacing.sm),
                AppSegmentedControl(
                  key: const ValueKey('ds-direction'),
                  labels: const ['LTR', 'RTL'],
                  selectedIndex: _rtl ? 1 : 0,
                  onChanged: (i) => setState(() => _rtl = i == 1),
                ),
              ],
            ),
          ),
          galleries,
        ],
      ),
    );
  }
}

class _ThemedGallery extends StatelessWidget {
  const _ThemedGallery({required this.theme, required this.label});

  final ThemeData theme;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: theme,
      child: Builder(
        builder: (context) => ColoredBox(
          color: context.palette.background,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.screen,
              AppSpacing.md,
              AppSpacing.screen,
              AppSpacing.xxl,
            ),
            child: DefaultTextStyle.merge(
              style: TextStyle(color: context.palette.textPrimary),
              child: _Gallery(label: label),
            ),
          ),
        ),
      ),
    );
  }
}

class _Gallery extends StatefulWidget {
  const _Gallery({required this.label});

  final String label;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  int _count = 4;
  int _counterTab = 0;
  bool _playing = false;
  Duration _position = const Duration(seconds: 20);
  double _speed = 1.0;
  final List<bool> _checked = [true, true, false];

  static const String _sampleArabic = 'نص عربي تجريبي لعرض الخط فقط';

  Widget _gap([double h = AppSpacing.sm]) => SizedBox(height: h);

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.label, style: t.headlineSmall),
        _gap(AppSpacing.xs),

        const SectionHeader(title: 'Colours'),
        _Swatches(palette: p),

        const SectionHeader(title: 'Typography'),
        Text('Display 32 · Hagaha Xajka', style: t.displaySmall),
        Text('Headline 28 · Nooca Xajka', style: t.headlineMedium),
        Text('Headline 24 · Screen title', style: t.headlineSmall),
        Text('Title 22 · Card title', style: t.titleLarge),
        Text('Title 19 · List item', style: t.titleMedium),
        Text(
          'Body 18 · Body text for reading, at least 18 sp.',
          style: t.bodyLarge,
        ),
        Text('Body 16 · Supporting text', style: t.bodyMedium),
        Text('Caption 14 · Smallest allowed text', style: t.bodySmall),
        Text('عربي واجهة · IBM Plex Sans Arabic', style: t.titleMedium),
        _gap(AppSpacing.xs),
        const ArabicText(_sampleArabic),
        Text(
          'Amiri 28 · neutral sample sentence (not religious text)',
          style: t.bodySmall,
          textAlign: TextAlign.center,
        ),

        const SectionHeader(title: 'Buttons'),
        AppButton(label: 'Primary · Xiga', onPressed: () {}),
        _gap(),
        AppButton.secondary(label: 'Secondary · Ka bood', onPressed: () {}),
        _gap(),
        AppButton.neutral(
          label: 'Neutral · Dib u bilow',
          icon: AppIcons.reset,
          onPressed: () {},
        ),
        _gap(),
        const AppButton(label: 'Disabled', onPressed: null),
        _gap(),
        Row(
          children: [
            Expanded(
              child: AppButton.secondary(label: 'Ka bood', onPressed: () {}),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: AppButton(label: 'Xiga', onPressed: () {}),
            ),
          ],
        ),

        const SectionHeader(title: 'Hajj & Umrah tiles'),
        Row(
          children: [
            Expanded(
              child: RitualTile(label: 'Xaj', onTap: () {}),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: RitualTile(
                label: 'Cumro',
                tone: RitualTileTone.gold,
                onTap: () {},
              ),
            ),
          ],
        ),
        _gap(),
        Row(
          children: [
            Expanded(
              child: ShortcutTile(
                icon: AppIcons.learn,
                label: 'Barasho',
                onTap: () {},
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: ShortcutTile(
                icon: AppIcons.duas,
                label: 'Ducooyin',
                onTap: () {},
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: ShortcutTile(
                icon: AppIcons.checklist,
                label: 'Liis-diyaargarow',
                onTap: () {},
              ),
            ),
          ],
        ),

        const SectionHeader(title: 'Cards'),
        AppListCard(
          leading: const KaabaIcon(size: 44),
          title: 'Sample option title',
          subtitle: '(عنوان تجريبي)',
          description: 'Sample description text.',
          onTap: () {},
        ),
        _gap(),
        AppListCard(
          leading: const Icon(AppIcons.language, size: AppSizes.iconLg),
          title: 'Soomaali',
          subtitle: 'Somali',
          selected: true,
          onTap: () {},
        ),
        _gap(),
        AppListCard(
          leading: const IconBadge(icon: AppIcons.learn),
          title: 'Sample mode',
          description: 'Sample explanation of a mode.',
          onTap: () {},
        ),
        _gap(),
        AppListCard(
          leading: Icon(AppIcons.location, color: p.goldText),
          title: 'Sample place',
          subtitle: '(sample region)',
          onTap: () {},
        ),

        const SectionHeader(title: 'Steps & progress'),
        const ProgressHeader(done: 2, total: 5),
        _gap(),
        StepTile(
          number: 1,
          title: 'Sample step one',
          status: StepStatus.done,
          onTap: () {},
        ),
        _gap(AppSpacing.xs),
        StepTile(
          number: 2,
          title: 'Sample step two',
          status: StepStatus.done,
          onTap: () {},
        ),
        _gap(AppSpacing.xs),
        StepTile(
          number: 3,
          title: 'Sample step three with a longer title that wraps',
          onTap: () {},
        ),
        _gap(),
        const Wrap(
          alignment: WrapAlignment.spaceEvenly,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            ProgressRing(label: 'Xaj', done: 3, total: 14),
            ProgressRing(
              label: 'Cumro',
              done: 2,
              total: 5,
              tone: ProgressTone.gold,
            ),
          ],
        ),
        _gap(),
        const Center(child: PageDots(count: 3, current: 1)),

        const SectionHeader(title: 'Instruction card'),
        const InstructionCard(
          items: [
            'Sample instruction one.',
            'Sample instruction two.',
            'Sample instruction three.',
          ],
        ),

        const SectionHeader(title: 'Evidence card (placeholder)'),
        const EvidenceCard(
          arabic: _sampleArabic,
          translation: 'Sample translation placeholder.',
          source: '(Reference placeholder)',
          approved: false,
        ),

        const SectionHeader(title: 'Arabic text & translation (placeholder)'),
        const ArabicTextCard(
          arabic: _sampleArabic,
          transliteration: 'Sample transliteration',
          translation: 'Sample translation placeholder.',
          approved: false,
        ),

        const SectionHeader(title: 'Illustrations (placeholder)'),
        const IllustrationContainer(
          semanticLabel: 'Empty illustration placeholder',
          approved: false,
          caption: 'Placeholder — final illustrations come in Phase 12 and need review.',
          placeholderText: 'Illustration placeholder',
        ),
        _gap(),
        const ComparisonCard(
          kind: ComparisonKind.correct,
          caption: 'Sample caption for the correct example.',
          illustration: IllustrationContainer(
            semanticLabel: 'Placeholder',
            approved: false,
            aspectRatio: 16 / 9,
          ),
        ),
        _gap(),
        const ComparisonCard(
          kind: ComparisonKind.wrong,
          caption: 'Sample caption for the wrong example.',
          illustration: IllustrationContainer(
            semanticLabel: 'Placeholder',
            approved: false,
            aspectRatio: 16 / 9,
          ),
        ),

        const SectionHeader(title: 'Audio player'),
        AppSurface(
          child: AudioPlayerControls(
            position: _position,
            duration: const Duration(minutes: 2, seconds: 46),
            isPlaying: _playing,
            speed: _speed,
            onPlayPause: () => setState(() => _playing = !_playing),
            onSeek: (d) => setState(() => _position = d),
            onSpeedTap: () =>
                setState(() => _speed = _speed == 1.0 ? 0.75 : 1.0),
            onPrevious: () {},
            onNext: () {},
          ),
        ),

        const SectionHeader(title: 'Counter'),
        AppSegmentedControl(
          labels: const ['Tawaf', "Sa'i"],
          selectedIndex: _counterTab,
          onChanged: (i) => setState(() => _counterTab = i),
        ),
        _gap(),
        CounterPanel(
          count: _count,
          total: 7,
          onIncrement: _count < 7 ? () => setState(() => _count++) : null,
          onDecrement: _count > 0 ? () => setState(() => _count--) : null,
          onReset: () => setState(() => _count = 0),
        ),
        _gap(),
        const InfoNote(text: 'Sample hint text.'),

        const SectionHeader(title: 'Checklist'),
        for (int i = 0; i < _checked.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: ChecklistTile(
              label: 'Sample checklist item ${i + 1}',
              checked: _checked[i],
              onChanged: (v) => setState(() => _checked[i] = v),
            ),
          ),

        const SectionHeader(title: 'Search field'),
        const AppSearchField(),

        const SectionHeader(title: 'Dialogs & bottom sheets'),
        AppButton.secondary(
          label: 'Open confirm dialog',
          onPressed: () => showAppConfirmDialog(
            context,
            title: 'Sample title',
            message: 'Sample confirmation message.',
          ),
        ),
        _gap(),
        AppButton.secondary(
          label: 'Open bottom sheet',
          onPressed: () => showAppBottomSheet<void>(
            context,
            title: 'Sample sheet',
            child: Text('Sample bottom sheet content.', style: t.bodyLarge),
          ),
        ),

        const SectionHeader(title: 'Empty & error states'),
        AppSurface(
          child: EmptyState(
            message: 'Sample empty message.',
            actionLabel: 'Sample action',
            onAction: () {},
          ),
        ),
        _gap(),
        AppSurface(
          child: ErrorState(message: 'Sample error message.', onRetry: () {}),
        ),

        const SectionHeader(title: 'Bottom navigation'),
        ClipRRect(
          borderRadius: AppRadius.lgAll,
          child: AppBottomNav(
            selectedIndex: 0,
            onSelected: (_) {},
            items: const [
              AppNavItem(
                icon: AppIcons.home,
                selectedIcon: AppIcons.homeSelected,
                label: 'Hoyga',
              ),
              AppNavItem(
                icon: AppIcons.search,
                selectedIcon: AppIcons.search,
                label: 'Raadi',
              ),
              AppNavItem(
                icon: AppIcons.bookmark,
                selectedIcon: AppIcons.bookmarkSelected,
                label: 'Kaydi',
              ),
              AppNavItem(
                icon: AppIcons.settings,
                selectedIcon: AppIcons.settingsSelected,
                label: 'Dejin',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Swatches extends StatelessWidget {
  const _Swatches({required this.palette});

  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    final Map<String, Color> colors = {
      'primary': palette.primary,
      'gold': palette.gold,
      'goldContainer': palette.goldContainer,
      'background': palette.background,
      'surface': palette.surface,
      'surfaceMuted': palette.surfaceMuted,
      'textPrimary': palette.textPrimary,
      'textSecondary': palette.textSecondary,
      'success': palette.success,
      'error': palette.error,
      'evidence': palette.evidenceBackground,
      'border': palette.border,
    };
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final MapEntry<String, Color> e in colors.entries)
          SizedBox(
            width: 104,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: e.value,
                    borderRadius: AppRadius.smAll,
                    border: Border.all(color: palette.border),
                  ),
                ),
                Text(e.key, style: Theme.of(context).textTheme.bodySmall),
                Text(
                  '#${(e.value.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
