import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/constants/app_locales.dart';
import 'package:xajjapp/core/content/content_repository.dart';
import 'package:xajjapp/core/content/content_types.dart';
import 'package:xajjapp/core/theme/design_tokens.dart';
import 'package:xajjapp/l10n/l10n.dart';
import 'package:xajjapp/shared/widgets/widgets.dart';

import 'content_fixture.dart';
import 'content_policy_test.dart' show snapshot;

Future<void> _pump(
  WidgetTester tester,
  ContentSnapshot s,
  String id, {
  Locale locale = AppLocales.somali,
  bool withRuling = false,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      supportedLocales: AppLocales.all,
      localizationsDelegates: appLocalizationsDelegates,
      theme: AppTheme.light(),
      home: Scaffold(
        body: SingleChildScrollView(
          child: EvidenceView(
            evidence: s.bundle.evidence[id]!,
            content: s,
            ruling: withRuling ? s.rulingForStep('umrah_s1') : null,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('approved hadith: Arabic, translation, reference, grading', (
    tester,
  ) async {
    await _pump(tester, snapshot(fixtureFiles()), 'h:muslim:1');
    expect(find.text('FIXTURE ARABIC H'), findsOneWidget);
    expect(find.text('FIXTURE SO TRANSLATION H'), findsOneWidget);
    expect(find.text('FIXTURE SO REF H'), findsOneWidget);
    expect(find.text('Xadiis'), findsOneWidget);
    expect(find.text('Darajada: Saxiix'), findsOneWidget);
    expect(find.byType(ReviewStatusLabel), findsNothing);
  });

  testWidgets('draft record carries the review label', (tester) async {
    final Map<String, Object?> f = fixtureFiles();
    quranRecord(f)['review'] = draft();
    await _pump(tester, snapshot(f), 'q:2:1');
    expect(find.byType(ReviewStatusLabel), findsOneWidget);
    expect(find.text("Qur'aan"), findsOneWidget);
  });

  testWidgets('English falls back to Somali with a notice', (tester) async {
    final Map<String, Object?> f = fixtureFiles();
    obj(quranRecord(f)['translations']).remove('en');
    await _pump(tester, snapshot(f), 'q:2:1', locale: AppLocales.english);
    expect(find.text('FIXTURE SO TRANSLATION Q'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('evidence-translation-fallback')),
      findsOneWidget,
    );
  });

  testWidgets('no translation: only the Arabic, no note, no invented text', (
    tester,
  ) async {
    final Map<String, Object?> f = fixtureFiles();
    quranRecord(f)['translations'] = <String, Object?>{};
    await _pump(tester, snapshot(f), 'q:2:1');
    expect(find.text('FIXTURE ARABIC Q'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('evidence-translation-pending')),
      findsNothing,
    );
    expect(find.text('Turjumaadda macnaha weli lama ansixin.'), findsNothing);
    expect(find.byKey(const ValueKey('evidence-translation')), findsNothing);
  });

  testWidgets('Arabic UI shows the original without a translation', (
    tester,
  ) async {
    await _pump(
      tester,
      snapshot(fixtureFiles()),
      'q:2:1',
      locale: AppLocales.arabic,
    );
    expect(find.text('FIXTURE ARABIC Q'), findsOneWidget);
    expect(find.byKey(const ValueKey('evidence-translation')), findsNothing);
    expect(find.text('FIXTURE AR REF Q'), findsOneWidget);
  });

  testWidgets('reference is built from the fields when not written', (
    tester,
  ) async {
    final Map<String, Object?> f = fixtureFiles();
    quranRecord(f)['reference'] = {'ar': 'FIXTURE AR REF Q'};
    await _pump(tester, snapshot(f), 'q:2:1', locale: AppLocales.english);
    expect(find.text('Quran, surah 2, verse 1'), findsOneWidget);
  });

  testWidgets('scholarly differences expand to list every position', (
    tester,
  ) async {
    await _pump(
      tester,
      snapshot(fixtureFiles()),
      'h:muslim:1',
      withRuling: true,
    );
    final Finder section = find.byKey(const ValueKey('evidence-differences'));
    expect(section, findsOneWidget);
    expect(find.textContaining('FIXTURE SO CAT wajib'), findsNothing);
    await tester.tap(find.text('Kala duwanaanshaha culimada'));
    await tester.pumpAndSettle();
    expect(
      find.text('FIXTURE SO SCHOOL hanafi: FIXTURE SO CAT wajib'),
      findsOneWidget,
    );
    expect(find.textContaining('FIXTURE SO CAT rukn'), findsOneWidget);
  });

  testWidgets('explanation is a separate expandable section', (tester) async {
    final Map<String, Object?> f = fixtureFiles();
    hadithRecord(f)['explanation'] = {
      'text': tri('EXPLANATION'),
      'sourceIds': ['src_fiqh'],
      'review': draft(),
    };
    final ContentSnapshot s = snapshot(f);
    await _pump(tester, s, 'h:muslim:1');
    expect(find.text('FIXTURE SO EXPLANATION'), findsNothing);
    await tester.tap(find.text('Sharaxaad'));
    await tester.pumpAndSettle();
    expect(find.text('FIXTURE SO EXPLANATION'), findsOneWidget);
    // The explanation is a draft: it carries its own label.
    expect(find.byType(ReviewStatusLabel), findsOneWidget);

    final ContentSnapshot prod = snapshot(f, PublicationChannel.prod);
    expect(prod.explanation(prod.bundle.evidence['h:muslim:1']!), isNull);
  });

  testWidgets('a long hadith starts collapsed and opens in full', (
    tester,
  ) async {
    final Map<String, Object?> f = fixtureFiles();
    final String long = List<String>.filled(200, 'كلمة').join(' ');
    obj(hadithRecord(f)['arabic'])['text'] = long;
    await _pump(tester, snapshot(f), 'h:muslim:1');
    Text arabic() => tester.widget<Text>(
      find.descendant(
        of: find.byKey(const ValueKey('evidence-arabic-long')),
        matching: find.byType(Text),
      ),
    );
    expect(arabic().data, long); // never cut, only limited in height
    expect(arabic().maxLines, isNotNull);
    expect(find.text('Akhri xadiiska oo dhan'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('evidence-arabic-toggle')));
    await tester.pumpAndSettle();
    expect(arabic().maxLines, isNull);
    expect(find.text('Soo koob'), findsOneWidget);
  });
}
