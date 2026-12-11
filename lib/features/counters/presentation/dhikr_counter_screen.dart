import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/content/content_models.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';

/// S19d Dhikr counter (owner's request): a free tasbih counter.
///
/// * The dhikr come from the `tasbih` category of `adhkar.json`. Their
///   Arabic is cut by script from imported hadith; this screen never
///   supplies religious wording of its own. No translation is shown.
/// * A tap anywhere on the big area adds one. There is no target and no
///   limit.
/// * "Start again" beside the number sets this dhikr back to 0.
/// * Below: previous / next, the dots, and "Choose a dhikr" with the full
///   list. Each dhikr keeps its own count while the screen is open.
class DhikrCounterScreen extends StatelessWidget {
  const DhikrCounterScreen({super.key});

  /// The `adhkar.json` category this screen counts.
  static const String category = 'tasbih';

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return Scaffold(
      key: const ValueKey('screen-S19d'),
      appBar: AppTopBar(title: l10n.screenDhikrCounter),
      body: ContentBuilder(
        builder: (context, content) {
          final List<Dua> items = [
            for (final Dua d in content.duasIn(category))
              if (d.arabic != null) d,
          ];
          if (items.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(AppSpacing.screen),
              child: PendingNotice.content(),
            );
          }
          return _DhikrCounter(items: items);
        },
      ),
    );
  }
}

class _DhikrCounter extends StatefulWidget {
  const _DhikrCounter({required this.items});

  final List<Dua> items;

  @override
  State<_DhikrCounter> createState() => _DhikrCounterState();
}

class _DhikrCounterState extends State<_DhikrCounter> {
  int _index = 0;
  final Map<String, int> _counts = {};

  Dua get _current => widget.items[_index];
  int get _count => _counts[_current.id] ?? 0;

  void _add() {
    HapticFeedback.selectionClick();
    setState(() => _counts[_current.id] = _count + 1);
  }

  void _restart() => setState(() => _counts[_current.id] = 0);

  void _go(int i) => setState(() => _index = i % widget.items.length);

  Future<void> _choose() async {
    final int? picked = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) =>
          _DhikrList(items: widget.items, selected: _index, counts: _counts),
    );
    if (picked != null) _go(picked);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    final String locale = Localizations.localeOf(context).languageCode;
    final Dua d = _current;
    final String? title = d.title.pick(locale);
    final int n = widget.items.length;

    return SafeArea(
      top: false,
      child: Column(
        children: [
          // The big tap area: dhikr, number, "Start again".
          Expanded(
            child: Semantics(
              button: true,
              label: l10n.dhikrTapToCount,
              value: '$_count',
              child: InkWell(
                key: const ValueKey('dhikr-tap'),
                onTap: _add,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.screen),
                  child: Column(
                    children: [
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          '${_index + 1} / $n',
                          key: const ValueKey('dhikr-position'),
                          style: t.titleSmall!.copyWith(color: p.goldText),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      ArabicText(
                        d.arabic!,
                        key: const ValueKey('dhikr-arabic'),
                        size: 30,
                        color: p.goldText,
                      ),
                      if (title != null && locale != 'ar') ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          title,
                          key: const ValueKey('dhikr-title'),
                          textAlign: TextAlign.center,
                          style: t.titleMedium!.copyWith(
                            color: p.primaryText,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.lg),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '$_count',
                          key: const ValueKey('dhikr-count'),
                          style: t.displayLarge!.copyWith(
                            fontSize: 96,
                            fontWeight: FontWeight.w800,
                            color: p.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        l10n.dhikrTapToCount,
                        style: t.labelLarge!.copyWith(color: p.textSecondary),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      OutlinedButton.icon(
                        key: const ValueKey('dhikr-restart'),
                        onPressed: _count == 0 ? null : _restart,
                        icon: const Icon(Icons.refresh),
                        label: Text(l10n.dhikrStartAgain),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Below: choose the dhikr.
          DecoratedBox(
            decoration: BoxDecoration(
              color: p.surface,
              border: Border(top: BorderSide(color: p.border)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.sm,
                AppSpacing.screen,
                AppSpacing.md,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      IconButton.outlined(
                        key: const ValueKey('dhikr-previous'),
                        tooltip: l10n.dhikrPrevious,
                        onPressed: () => _go(_index - 1 + n),
                        icon: const Icon(Icons.chevron_left),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            ArabicText(
                              d.arabic!,
                              size: 18,
                              color: p.goldText,
                              maxLines: 1,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            _Dots(count: n, index: _index),
                          ],
                        ),
                      ),
                      IconButton.outlined(
                        key: const ValueKey('dhikr-next'),
                        tooltip: l10n.dhikrNext,
                        onPressed: () => _go(_index + 1),
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppButton.secondary(
                    key: const ValueKey('dhikr-choose'),
                    label: l10n.dhikrChoose,
                    icon: Icons.list,
                    onPressed: _choose,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Small position dots; the current one is a wide green pill.
class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return ExcludeSemantics(
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 4,
        runSpacing: 4,
        children: [
          for (int i = 0; i < count; i++)
            Container(
              width: i == index ? 18 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: i == index ? p.primary : p.border,
                borderRadius: AppRadius.pillAll,
              ),
            ),
        ],
      ),
    );
  }
}

/// The full list of dhikr in a sheet; a tap picks one.
class _DhikrList extends StatelessWidget {
  const _DhikrList({
    required this.items,
    required this.selected,
    required this.counts,
  });

  final List<Dua> items;
  final int selected;
  final Map<String, int> counts;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final String locale = Localizations.localeOf(context).languageCode;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (context, controller) => ListView.separated(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          0,
          AppSpacing.screen,
          AppSpacing.xl,
        ),
        itemCount: items.length,
        separatorBuilder: (_, _) => const ListGap(),
        itemBuilder: (context, i) {
          final Dua d = items[i];
          final String? title = locale == 'ar' ? null : d.title.pick(locale);
          final int c = counts[d.id] ?? 0;
          return AppSurface(
            key: ValueKey('dhikr-option-${d.id}'),
            radius: AppRadius.lgAll,
            padding: EdgeInsets.zero,
            child: InkWell(
              borderRadius: AppRadius.lgAll,
              onTap: () => Navigator.of(context).pop(i),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    Icon(
                      i == selected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: i == selected ? p.primary : p.textSecondary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ArabicText(d.arabic!, size: 22),
                          if (title != null)
                            Text(
                              title,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ),
                    if (c > 0) ...[
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        '$c',
                        style: Theme.of(context).textTheme.titleMedium!
                            .copyWith(color: p.primaryText),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
