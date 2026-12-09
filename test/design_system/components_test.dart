import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/constants/app_locales.dart';
import 'package:xajjapp/core/theme/design_tokens.dart';
import 'package:xajjapp/l10n/l10n.dart';
import 'package:xajjapp/shared/widgets/widgets.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Locale locale = AppLocales.somali,
  ThemeData? theme,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      supportedLocales: AppLocales.all,
      localizationsDelegates: appLocalizationsDelegates,
      theme: theme ?? AppTheme.light(),
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.screen),
          child: child,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('buttons are at least 56 dp high and call onPressed', (
    tester,
  ) async {
    int taps = 0;
    await _pump(tester, AppButton(label: 'Xiga', onPressed: () => taps++));

    expect(
      tester.getSize(find.byType(FilledButton)).height,
      greaterThanOrEqualTo(AppSizes.buttonHeight),
    );
    await tester.tap(find.text('Xiga'));
    expect(taps, 1);
  });

  testWidgets('counter buttons call back and announce the value', (
    tester,
  ) async {
    int count = 3;
    await _pump(
      tester,
      StatefulBuilder(
        builder: (context, setState) => CounterPanel(
          count: count,
          total: 7,
          onIncrement: () => setState(() => count++),
          onDecrement: () => setState(() => count--),
          onReset: () => setState(() => count = 0),
        ),
      ),
    );

    await tester.tap(find.bySemanticsLabel('Ku dar hal wareeg'));
    await tester.pump();
    expect(find.text('4 / 7'), findsOneWidget);
    expect(
      find.bySemanticsLabel('4 ka mid ah 7. 3 wareeg ayaa haray'),
      findsOneWidget,
    );
    expect(
      tester.getSize(find.byType(CounterButton).first).width,
      greaterThanOrEqualTo(AppSizes.counterButton),
    );
  });

  testWidgets('a step tile exposes its number and status to screen readers', (
    tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await _pump(
      tester,
      StepTile(
        number: 2,
        title: 'Sample',
        status: StepStatus.done,
        onTap: () {},
      ),
    );

    final SemanticsNode node = tester.getSemantics(find.byType(StepTile));
    expect(node.label, contains('Tallaabada 2'));
    expect(node.value, 'La dhammeeyay');
    handle.dispose();
  });

  testWidgets('unapproved evidence shows no draft label (hidden)', (
    tester,
  ) async {
    await _pump(
      tester,
      const EvidenceCard(
        arabic: 'نص',
        translation: 'Sample',
        source: '(placeholder)',
        approved: false,
      ),
    );
    // The draft label is hidden at the owner's request (after Phase 20).
    expect(find.text('QABYO — LAMA HUBIN'), findsNothing);
  });

  testWidgets('approved evidence has no draft label', (tester) async {
    await _pump(
      tester,
      const EvidenceCard(
        arabic: 'نص',
        translation: 'Sample',
        source: '(placeholder)',
        approved: true,
      ),
    );
    expect(find.text('QABYO — LAMA HUBIN'), findsNothing);
  });

  testWidgets('Arabic text stays RTL inside a Somali (LTR) screen', (
    tester,
  ) async {
    await _pump(tester, const ArabicText('نص'));
    expect(
      Directionality.of(tester.element(find.text('نص'))),
      TextDirection.rtl,
    );
  });

  testWidgets('illustrations are never mirrored in the Arabic UI', (
    tester,
  ) async {
    await _pump(
      tester,
      const IllustrationContainer(
        semanticLabel: 'diagram',
        approved: true,
        child: Text('arrow'),
      ),
      locale: AppLocales.arabic,
    );
    expect(
      Directionality.of(tester.element(find.text('arrow'))),
      TextDirection.ltr,
    );
  });

  testWidgets('comparison cards differ by icon and title, not only colour', (
    tester,
  ) async {
    await _pump(
      tester,
      const Column(
        children: [
          ComparisonCard(
            kind: ComparisonKind.correct,
            caption: 'a',
            illustration: SizedBox(),
          ),
          ComparisonCard(
            kind: ComparisonKind.wrong,
            caption: 'b',
            illustration: SizedBox(),
          ),
        ],
      ),
    );
    expect(find.text('Habka saxda ah'), findsOneWidget);
    expect(find.text('Habka khaldan'), findsOneWidget);
    expect(find.byIcon(AppIcons.correct), findsOneWidget);
    expect(find.byIcon(AppIcons.wrong), findsOneWidget);
  });

  testWidgets('confirm dialog returns true on confirm', (tester) async {
    bool? result;
    await _pump(
      tester,
      Builder(
        builder: (context) => AppButton(
          label: 'open',
          onPressed: () async => result = await showAppConfirmDialog(
            context,
            title: 'T',
            message: 'M',
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Haa'));
    await tester.pumpAndSettle();
    expect(result, isTrue);
  });

  testWidgets('search field shows a clear button once text is entered', (
    tester,
  ) async {
    await _pump(tester, const AppSearchField());
    expect(find.byTooltip('Tirtir'), findsNothing);
    await tester.enterText(find.byType(TextField), 'dawaaf');
    await tester.pump();
    expect(find.byTooltip('Tirtir'), findsOneWidget);
  });

  for (final ThemeData theme in [AppTheme.light(), AppTheme.dark()]) {
    final String mode = theme.brightness.name;
    testWidgets('accessibility guidelines pass for core components ($mode)', (
      tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await _pump(
        tester,
        theme: theme,
        Column(
          children: [
            AppButton(label: 'Xiga', onPressed: () {}),
            AppButton.secondary(label: 'Ka bood', onPressed: () {}),
            AppButton.neutral(label: 'Dib u bilow', onPressed: () {}),
            AppListCard(title: 'Option', onTap: () {}),
            StepTile(number: 1, title: 'Step', onTap: () {}),
            CounterPanel(
              count: 1,
              total: 7,
              onIncrement: () {},
              onDecrement: () {},
              onReset: () {},
            ),
            ChecklistTile(label: 'Item', checked: false, onChanged: (_) {}),
          ],
        ),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  }
}
