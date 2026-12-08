import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/l10n/generated/app_localizations_ar.dart';
import 'package:xajjapp/l10n/generated/app_localizations_en.dart';
import 'package:xajjapp/l10n/generated/app_localizations_so.dart';

void main() {
  test('Somali plurals, numbers and select', () {
    final AppLocalizationsSo so = AppLocalizationsSo();
    expect(so.stepCount(0), 'Tallaabo ma jirto');
    expect(so.stepCount(1), '1 tallaabo');
    expect(so.stepCount(14), '14 tallaabo');
    expect(so.roundsLeft(1), 'Hal wareeg ayaa haray');
    expect(so.progressLabel(3, 14, 21), 'Horumarka: 3 / 14 (21%)');
    expect(so.hajjTypeTitle('qiran'), 'Xajka Qiraan');
    expect(so.hajjTypeTitle('unknown'), 'Xajka');
  });

  test('English plurals', () {
    final AppLocalizationsEn en = AppLocalizationsEn();
    expect(en.stepCount(1), '1 step');
    expect(en.stepCount(2), '2 steps');
    expect(en.roundsLeft(0), 'No rounds left');
    expect(en.hajjTypeTitle('tamattu'), "Tamattu' Hajj");
  });

  test('Arabic plurals use the dual, few and many forms', () {
    final AppLocalizationsAr ar = AppLocalizationsAr();
    expect(ar.stepCount(1), 'خطوة واحدة');
    expect(ar.stepCount(2), 'خطوتان');
    expect(ar.stepCount(3), '3 خطوات'); // few: 3–10
    expect(ar.stepCount(11), '11 خطوة'); // many: 11–99
    expect(ar.roundsLeft(2), 'بقي شوطان');
    expect(ar.roundsLeft(5), 'بقيت 5 أشواط');
    expect(ar.percentValue(21), '21٪');
    expect(ar.hajjTypeTitle('ifrad'), 'حج الإفراد');
  });
}
