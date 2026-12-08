import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart' show CupertinoLocalizations;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/constants/app_locales.dart';
import 'package:xajjapp/l10n/l10n.dart';

void main() {
  for (final Locale locale in AppLocales.all) {
    testWidgets(
      'Material, Cupertino and app strings load for ${locale.languageCode}',
      (tester) async {
        late BuildContext captured;
        await tester.pumpWidget(
          MaterialApp(
            locale: locale,
            supportedLocales: AppLocales.all,
            localizationsDelegates: appLocalizationsDelegates,
            home: Builder(
              builder: (context) {
                captured = context;
                return const SizedBox();
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(MaterialLocalizations.of(captured).okButtonLabel, isNotEmpty);
        expect(CupertinoLocalizations.of(captured), isNotNull);
        expect(AppLocalizations.of(captured).appTitle, isNotEmpty);
        expect(
          Directionality.of(captured),
          locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  test('every ARB file has every key of the Somali template', () {
    Set<String> keys(String code) {
      final Map<String, Object?> arb = (jsonDecode(
        File('lib/l10n/app_$code.arb').readAsStringSync(),
      ) as Map).cast<String, Object?>();
      return arb.keys.where((k) => !k.startsWith('@')).toSet();
    }

    final Set<String> template = keys('so');
    for (final String code in ['en', 'ar']) {
      expect(keys(code), template, reason: 'app_$code.arb');
    }
  });
}
