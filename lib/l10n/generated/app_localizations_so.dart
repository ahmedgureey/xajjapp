// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Somali (`so`).
class AppLocalizationsSo extends AppLocalizations {
  AppLocalizationsSo([String locale = 'so']) : super(locale);

  @override
  String get appTitle => 'Hagaha Xajka iyo Cumrada';

  @override
  String get settingsTitle => 'Dejinta';

  @override
  String get settingsLanguage => 'Luqadda';

  @override
  String get settingsTheme => 'Muuqaalka';

  @override
  String get themeSystem => 'Sida taleefanka';

  @override
  String get themeLight => 'Iftiin';

  @override
  String get themeDark => 'Mugdi';

  @override
  String aboutContentVersion(String version) {
    return 'Nooca nuxurka: $version';
  }

  @override
  String get pageNotFound => 'Boggan lama helin.';

  @override
  String get navHome => 'Hoyga';

  @override
  String get navSearch => 'Raadi';

  @override
  String get navBookmarks => 'Kaydi';

  @override
  String get navSettings => 'Dejin';

  @override
  String get back => 'Dib u noqo';

  @override
  String progressLabel(int done, int total, int percent) {
    return 'Horumarka: $done / $total ($percent%)';
  }

  @override
  String stepNumber(int number) {
    return 'Tallaabada $number';
  }

  @override
  String get stepDone => 'La dhammeeyay';

  @override
  String get stepNotDone => 'Lama dhammayn';

  @override
  String get howToDoIt => 'Sida loo sameeyo';

  @override
  String get evidenceTitle => 'Daliilka';

  @override
  String get correctWay => 'Habka saxda ah';

  @override
  String get wrongWay => 'Habka khaldan';

  @override
  String get draftNotReviewed => 'QABYO — LAMA HUBIN';

  @override
  String get audioPlay => 'Daar';

  @override
  String get audioPause => 'Jooji';

  @override
  String get audioPrevious => 'Kii hore';

  @override
  String get audioNext => 'Kan xiga';

  @override
  String audioSpeed(String speed) {
    return 'Xawaaraha $speed';
  }

  @override
  String get counterIncrease => 'Ku dar hal wareeg';

  @override
  String get counterDecrease => 'Ka jar hal wareeg';

  @override
  String get counterReset => 'Dib u bilow';

  @override
  String counterValue(int count, int total) {
    return '$count ka mid ah $total';
  }

  @override
  String get searchHint => 'Raadi…';

  @override
  String get clearSearch => 'Tirtir';

  @override
  String get dialogCancel => 'Ka noqo';

  @override
  String get dialogConfirm => 'Haa';

  @override
  String get errorTitle => 'Wax baa khaldamay';

  @override
  String get retry => 'Isku day mar kale';

  @override
  String get emptyTitle => 'Wax lama helin';

  @override
  String pageIndicator(int current, int total) {
    return 'Bogga $current ee $total';
  }

  @override
  String get designSystemTitle => 'Nidaamka naqshadda (dev)';

  @override
  String get screenHome => 'Hoyga';

  @override
  String get screenGuides => 'Hagaha';

  @override
  String get screenUmrah => 'Cumrada';

  @override
  String get screenHajj => 'Xajka';

  @override
  String get screenHajjTypes => 'Noocyada Xajka';

  @override
  String hajjTypeTitle(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'tamattu': 'Xajka Tamattuc',
      'qiran': 'Xajka Qiraan',
      'ifrad': 'Xajka Ifraad',
      'other': 'Xajka',
    });
    return '$_temp0';
  }

  @override
  String get screenDuas => 'Ducooyinka & Adkaarta';

  @override
  String get screenTools => 'Qalabka';

  @override
  String get screenTawafCounter => 'Tiriyaha Dawaafka';

  @override
  String get screenSaiCounter => 'Tiriyaha Saciga';

  @override
  String get screenChecklist => 'Liiska diyaargarowga';

  @override
  String get screenProgress => 'Horumarkayga';

  @override
  String get screenSearch => 'Raadi';

  @override
  String get screenBookmarks => 'Waxa aan kaydiyey';

  @override
  String get screenLanguage => 'Dooro luqadda';

  @override
  String get screenAbout => 'Ku saabsan';

  @override
  String screenStep(String id) {
    return 'Tallaabo: $id';
  }

  @override
  String screenDua(String id) {
    return 'Duco: $id';
  }

  @override
  String screenReference(String id) {
    return 'Tixraac: $id';
  }

  @override
  String screenTopic(String id) {
    return 'Mawduuc: $id';
  }

  @override
  String screenGuidedSession(String id) {
    return 'Hagid tallaabo-tallaabo: $id';
  }

  @override
  String get linkOnboardingLanguage => 'Bilowga: luqadda';

  @override
  String get sampleStep => 'Tallaabo (tusaale)';

  @override
  String get sampleDua => 'Duco (tusaale)';

  @override
  String get sampleReference => 'Tixraac (tusaale)';

  @override
  String get sampleTopic => 'Mawduuc (tusaale)';

  @override
  String get sampleGuidedSession => 'Hagid (tusaale)';

  @override
  String aboutContentChannel(String channel) {
    return 'Kanaalka nuxurka: $channel';
  }

  @override
  String get languageSomali => 'Soomaali';

  @override
  String get languageEnglish => 'Ingiriisi';

  @override
  String get languageArabic => 'Carabi';

  @override
  String get languageSelectorHint =>
      'Dooro luqadda aad rabto. Isla markiiba way is beddeshaa.';

  @override
  String percentValue(int percent) {
    return '$percent%';
  }

  @override
  String progressRingSemantics(String label, int percent, int done, int total) {
    return '$label: $percent%, $done ka mid ah $total';
  }

  @override
  String stepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tallaabo',
      one: '1 tallaabo',
      zero: 'Tallaabo ma jirto',
    );
    return '$_temp0';
  }

  @override
  String roundsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wareeg ayaa haray',
      one: 'Hal wareeg ayaa haray',
      zero: 'Wareeg kale ma harin',
    );
    return '$_temp0';
  }

  @override
  String get homeProgressHint => 'Eeg tallaabooyinka aad dhammaysay';

  @override
  String get comingSoon => 'Dhawaan';

  @override
  String get pendingFeatureTitle => 'Qaybtan weli diyaar ma aha';

  @override
  String get pendingFeatureBody =>
      'Waxaa lagu dari doonaa cusboonaysiin dambe. Waxa hadda halkan ka muuqda waa naqshad keliya.';

  @override
  String get contentPendingTitle => 'Nuxurka waa la sugayaa';

  @override
  String get contentPendingBody =>
      'Tilmaamaha iyo daliilada waxaa lagu dari doonaa kaddib marka ay culimadu hubiyaan. Halkan lagama soo bandhigin tilmaam diini ah.';

  @override
  String get placeholderSampleLabel => 'TUSAALE — MA AHA NUXUR LA ANSIXIYAY';

  @override
  String get onboardingContinue => 'Sii wad';

  @override
  String get homeCardHajj => 'Xaj';

  @override
  String get homeCardUmrah => 'Cumro';

  @override
  String get homeCardHajjHint => 'Noocyada iyo tallaabooyinka';

  @override
  String get homeCardUmrahHint => 'Tallaabooyinka Cumrada';

  @override
  String get homeContinueTitle => 'Sii wad barashada';

  @override
  String ritualName(String ritual) {
    String _temp0 = intl.Intl.selectLogic(ritual, {
      'umrah': 'Cumrada',
      'hajj': 'Xajka',
      'hajj_tamattu': 'Xajka Tamattuc',
      'hajj_qiran': 'Xajka Qiraan',
      'hajj_ifrad': 'Xajka Ifraad',
      'other': 'Hagaha',
    });
    return '$_temp0';
  }

  @override
  String stepsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tallaabo ayaa la dhammeeyay',
      one: '1 tallaabo ayaa la dhammeeyay',
      zero: 'Tallaabo lama dhammayn',
    );
    return '$_temp0';
  }

  @override
  String get homeModesTitle => 'Dooro habka';

  @override
  String get modeLearning => 'Habka barashada';

  @override
  String get modeLearningHint =>
      'Akhri tallaabooyinka iyo daliilada si aad u barato';

  @override
  String get modeGuided => 'Habka gudashada';

  @override
  String get modeGuidedHint =>
      'Tallaabo-tallaabo ayaa laguu hagayaa inta aad gudanayso';

  @override
  String get homeQuickTitle => 'Gelitaan degdeg ah';

  @override
  String get hajjGuideTitle => 'Hagaha Xajka';

  @override
  String get umrahGuideTitle => 'Hagaha Cumrada';

  @override
  String hajjTypeArabic(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'tamattu': 'التمتّع',
      'qiran': 'القِران',
      'ifrad': 'الإفراد',
      'other': 'الحج',
    });
    return '$_temp0';
  }

  @override
  String get sectionOverview => 'Guudmar';

  @override
  String get sectionSteps => 'Tallaabooyinka';

  @override
  String get sectionMore => 'Hagitaan dheeraad ah';

  @override
  String get guidanceMenWomen => 'Tilmaamaha ragga iyo dumarka';

  @override
  String get commonMistakes => 'Khaladaadka caadiga ah';

  @override
  String get specialCircumstances => 'Xaaladaha gaarka ah';

  @override
  String evidenceFor(String ritual) {
    String _temp0 = intl.Intl.selectLogic(ritual, {
      'umrah': 'Daliilada Cumrada',
      'hajj': 'Daliilada Xajka',
      'other': 'Daliilada',
    });
    return '$_temp0';
  }

  @override
  String get audienceMen => 'Ragga';

  @override
  String get audienceWomen => 'Dumarka';

  @override
  String stepTitle(String step) {
    String _temp0 = intl.Intl.selectLogic(step, {
      'umrah_prep': 'Diyaargarowga Cumrada',
      'umrah_miqat': 'Miiqaatka',
      'umrah_ihram': 'Ihraamka',
      'umrah_talbiyah': 'Talbiyada',
      'umrah_arrival': 'Imaanshaha Masjidka Xaramka',
      'umrah_tawaf': 'Dawaafka',
      'umrah_sai': 'Saciga',
      'umrah_hair': 'Xiirashada ama gaabinta timaha',
      'other': 'Tallaabo',
    });
    return '$_temp0';
  }

  @override
  String stepOfTotal(int number, int total) {
    return 'Tallaabada $number ee $total';
  }

  @override
  String get previousStep => 'Tallaabadii hore';

  @override
  String get nextStep => 'Tallaabada xigta';

  @override
  String get illustrationPending => 'Sawirka waxbarashada waa la sugayaa';

  @override
  String illustrationPlaceholderLabel(String title) {
    return 'Meesha sawirka: $title';
  }

  @override
  String get evidencePendingBody =>
      'Daliilka (aayad ama xadiis) waxaa lagu dari doonaa marka la hubiyo isha iyo qoraalka.';

  @override
  String get guidedModeIntro =>
      'Raac Xajkaaga ama Cumradaada tallaabo tallaabo, internet la’aan. Adiga ayaa calaamadeeya tallaabo kasta markaad dhammeyso.';

  @override
  String get guidedChooseRitual => 'Maxaad gudanaysaa?';

  @override
  String get duaCategoriesSection => 'Qaybaha';

  @override
  String duaCategory(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'travel': 'Safarka',
      'miqat_ihram': 'Miiqaatka iyo ixraamka',
      'talbiyah': 'Talbiyada',
      'mosque': 'Gelitaanka masjidka',
      'tawaf': 'Dawaafka',
      'safa_marwah': 'Safa iyo Marwa',
      'arafah': 'Carafo',
      'muzdalifah': 'Muzdalifa',
      'mina_jamarat': 'Minaa iyo Jamaraadka',
      'general': 'Ducooyin guud',
      'morning_evening': 'Adkaarta subaxa iyo fiidka',
      'return_travel': 'Ka soo noqoshada safarka',
      'other': 'Ducooyin',
      'other': 'Ducooyin',
    });
    return '$_temp0';
  }

  @override
  String duaSampleTitle(int number) {
    return 'Tusaale duco $number';
  }

  @override
  String get arabicTextLabel => 'Qoraalka Carabiga';

  @override
  String get duaArabicPending =>
      'Qoraalka Carabiga waxaa lagu dari doonaa kaddib hubinta.';

  @override
  String get translationLabel => 'Turjumaadda';

  @override
  String get translationPending => 'Turjumaadda waa la sugayaa.';

  @override
  String get referenceLabel => 'Tixraaca';

  @override
  String get referencePending => 'Tixraaca waa la sugayaa.';

  @override
  String get audioPendingNote =>
      'Codka waxaa lagu dari doonaa cusboonaysiin dambe.';

  @override
  String get bookmarkComingSoon => 'Kaydintu dhawaan ayay iman doontaa';

  @override
  String searchFilter(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'all': 'Dhammaan',
      'hajj': 'Xaj',
      'umrah': 'Cumro',
      'duas': 'Ducooyin',
      'evidence': 'Daliillo',
      'rulings': 'Axkaam',
      'special': 'Xaaladaha gaarka ah',
      'other': 'Dhammaan',
    });
    return '$_temp0';
  }

  @override
  String get searchStartTitle => 'Maxaad raadinaysaa?';

  @override
  String get searchStartBody =>
      'Raadi tallaabooyinka, ducooyinka, daliilada, axkaamta iyo xaaladaha gaarka ah. Waxaad u qori kartaa Af-Soomaali, Ingiriisi ama Carabi.';

  @override
  String get searchNoResultsTitle => 'Natiijo lama helin';

  @override
  String searchNoResultsBody(String query) {
    return 'Wax u dhigma “$query” lama helin. Isku day eray kale, higaad kale ama shaandhayn kale.';
  }

  @override
  String searchResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count natiijo',
      one: '1 natiijo',
      zero: 'Natiijo ma jirto',
    );
    return '$_temp0';
  }

  @override
  String get searchSuggestions => 'Erayo la soo jeediyay';

  @override
  String bookmarkFilter(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'all': 'Dhammaan',
      'hajj': 'Xaj',
      'umrah': 'Cumro',
      'duas': 'Ducooyin',
      'evidence': 'Daliillo',
      'rulings': 'Axkaam',
      'special': 'Xaaladaha gaarka ah',
      'other': 'Dhammaan',
    });
    return '$_temp0';
  }

  @override
  String get bookmarksEmptyTitle => 'Weli wax ma kaydin';

  @override
  String get bookmarksEmptyBody =>
      'Tallaabooyinka, ducooyinka, daliilada iyo axkaamta aad kaydiso halkan ayay ka muuqan doonaan. Riix calaamadda kaydinta ee bogga si aad u kaydiso.';

  @override
  String get settingsTextSize => 'Cabbirka qoraalka';

  @override
  String get settingsAudio => 'Codka';

  @override
  String get settingsInfo => 'Macluumaad';

  @override
  String get screenPrivacy => 'Asturnaanta';

  @override
  String get screenGuidedMode => 'Habka gudashada';

  @override
  String get privacyOfflineTitle => 'Internet la’aan ayuu ku shaqeeyaa';

  @override
  String get privacyOfflineBody =>
      'Nuxurka oo dhan wuxuu ku jiraa app-ka. App-ku internet uma baahna.';

  @override
  String get privacyNoAccountTitle => 'Akoon looma baahna';

  @override
  String get privacyNoAccountBody => 'Ma jiro is-diiwaangelin ama gelitaan.';

  @override
  String get privacyNoTrackingTitle => 'Raadraac ma jiro';

  @override
  String get privacyNoTrackingBody =>
      'App-ku ma ururiyo, mana diro xog adiga kugu saabsan, mana isticmaalo falanqayn.';

  @override
  String get privacyLocalTitle =>
      'Xogtaadu taleefankaaga ayay ku kaydsan tahay';

  @override
  String get privacyLocalBody =>
      'Luqadda, muuqaalka iyo horumarkaagu waxay ku kaydsan yihiin qalabkan. App-ku meelna uma diro. Haddii kaydka taleefanka (Google ama iCloud) uu shidan yahay, taleefanku wuu ku dari karaa kaydkaas. Marka app-ka la saaro, qalabkan waa laga tirtiraa.';

  @override
  String get sectionPending =>
      'Qaybtan waxaa lagu dari doonaa kaddib dib-u-eegista culimada.';

  @override
  String get evidenceTypeQuran => 'Qur’aan';

  @override
  String get evidenceTypeHadith => 'Xadiis';

  @override
  String get evidenceExcerpt => 'Qayb ka mid ah aayadda';

  @override
  String get evidenceTranslationPending =>
      'Turjumaadda macnaha weli lama ansixin.';

  @override
  String get translationFallback =>
      'Turjumaad luqaddan lagu ansixiyey ma jirto; waxaa la tusay turjumaadda Soomaaliga.';

  @override
  String quranReference(String surah, String ayah) {
    return 'Qur’aanka, suuradda $surah, aayadda $ayah';
  }

  @override
  String hadithReference(String collection, String number, String scheme) {
    return '$collection, lambarka $number ($scheme)';
  }

  @override
  String hadithGrade(String grade) {
    String _temp0 = intl.Intl.selectLogic(grade, {
      'sahih': 'Saxiix',
      'hasan': 'Xasan',
      'daif': 'Daciif',
      'mawdu': 'Mawduuc (been-abuur)',
      'other': 'Lama qiimayn',
    });
    return '$_temp0';
  }

  @override
  String gradingLine(String grade) {
    return 'Darajada: $grade';
  }

  @override
  String gradingLineBy(String grade, String scholar) {
    return 'Darajada: $grade — $scholar';
  }

  @override
  String get scholarlyDifferences => 'Kala duwanaanshaha culimada';

  @override
  String rulingPositionLine(String schools, String category) {
    return '$schools: $category';
  }

  @override
  String get explanationTitle => 'Sharaxaad';

  @override
  String evidenceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count daliil',
      one: '1 daliil',
    );
    return '$_temp0';
  }

  @override
  String get hajjCompareTitle => 'Isbarbardhigga noocyada Xajka';

  @override
  String get hajjCompareHint =>
      'Niyadda, ixraamka, dawaafka, sacyiga iyo hadyiga';

  @override
  String comparisonRow(String row) {
    String _temp0 = intl.Intl.selectLogic(row, {
      'intention': 'Niyadda',
      'ihram': 'Ixraamka',
      'umrah': 'Cumrada',
      'tawaf': 'Dawaafka',
      'sai': 'Sacyiga',
      'hady': 'Hadyiga',
      'sequence': 'Tartiibka tallaabooyinka',
      'other': 'Kale',
    });
    return '$_temp0';
  }

  @override
  String hajjTypeShort(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'tamattu': 'Cumro ka hor Xaj',
      'qiran': 'Xaj iyo Cumro hal ixraam',
      'ifrad': 'Xaj oo keliya',
      'other': 'Xaj',
    });
    return '$_temp0';
  }

  @override
  String get chooseHajjType => 'Dooro nooca Xajkaaga';

  @override
  String openGuideOf(String name) {
    return 'Fur hagaha: $name';
  }

  @override
  String get rulingPendingReview =>
      'Xukunka waxaa sugaya dib-u-eegista culimada.';

  @override
  String get sectionMeaning => 'Macnaha';

  @override
  String get sectionIntention => 'Niyadda';

  @override
  String get sectionTimeline => 'Jadwalka Xajka';

  @override
  String get stepWhatToDo => 'Waxa aad samaynayso';

  @override
  String get sectionDuas => 'Ducooyinka iyo Adkaarta';

  @override
  String get duasPendingBody =>
      'Ducooyinka tallaabadan waxaa lagu dari doonaa kaddib marka la hubiyo qoraalkooda iyo isha.';

  @override
  String get sectionClassification => 'Xukunka';

  @override
  String get sectionWarnings => 'Digniino muhiim ah';

  @override
  String get sectionOrderNote => 'Tartiibka iyo waqtiga';

  @override
  String get draftContentNotice =>
      'Tilmaamahan waa qabyo aan culimadu weli hubin. Ka hubso culimada ka hor intaadan ku tiirsanaan.';

  @override
  String stepDayLocation(String day, String location) {
    return '$day · $location';
  }

  @override
  String get finishUmrah => 'Dhammee Cumrada';

  @override
  String get umrahCompleteTitle => 'Cumradaadu way dhammaatay';

  @override
  String get umrahCompleteBody =>
      'Waxaad dhex martay dhammaan tallaabooyinka Cumrada ee hagahan.';

  @override
  String get umrahCompleteSteps => 'Tallaabooyinka aad dhammaysay';

  @override
  String get umrahCompleteDoubt =>
      'Haddii aad ka shakido tallaabo, mid aad ka tagtay, ama khalad ku dhacay, weydii culimo u qalma. Hagaha khaladaadka iyo xaaladaha gaarka ah ayaa halkan ku jira.';

  @override
  String get backToGuides => 'Ku noqo hagayaasha';

  @override
  String get illustrationEnlarge => 'Taabo si aad u weynayso sawirka';

  @override
  String get illustrationCorrect => 'Sax';

  @override
  String get illustrationIncorrect => 'Khalad';

  @override
  String get illustrationDraftNote =>
      'Sawirkan waa qabyo; culimo iyo khubaro weli ma hubin.';

  @override
  String get sectionIllustrations => 'Sawirro waxbarasho';

  @override
  String get guidanceMen => 'Tilmaamaha ragga';

  @override
  String get guidanceWomen => 'Tilmaamaha dumarka';

  @override
  String get ihramProhibitions => 'Mamnuucaadka ixraamka';

  @override
  String get fidyaDamHady => 'Fidyo, dam iyo hady';

  @override
  String get guidanceIntro =>
      'Tilmaamahan waa qabyo aan weli culimo dib u eegin. Meesha uu madhab ku kala duwan yahay, aragti kasta waa la muujiyay.';

  @override
  String get sectionPracticalGuidance => 'Tilmaam ficil ah';

  @override
  String get sectionRelatedSteps => 'Tallaabooyinka la xiriira';

  @override
  String get askScholarNote =>
      'Kani waa tilmaam guud. Xaaladdaada gaarka ah culimo khibrad u leh Xajka waydii.';

  @override
  String get tagAskScholar => 'Culimo waydii';

  @override
  String get tagGeneralGuidance => 'Tilmaam guud';

  @override
  String guidanceDetail(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'applies_to': 'Cidda ay khusayso',
      'conditions': 'Shuruudaha',
      'exceptions': 'Ka-reebitaannada',
      'consequence': 'Cawaaqibka iyo magdhawga',
      'deliberate': 'Haddii ula kac loo sameeyo',
      'forgetful': 'Haddii illow lagu sameeyo',
      'ignorance': 'Haddii jahli lagu sameeyo',
      'necessity': 'Marka daruuro jirto',
      'differences': 'Kala duwanaanshaha culimada',
      'other': 'Faahfaahin',
    });
    return '$_temp0';
  }

  @override
  String mistakeCategory(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'miqat': 'Miiqaatka',
      'ihram': 'Ixraamka',
      'talbiyah': 'Talbiyada',
      'tawaf': 'Dawaafka',
      'sai': 'Saciga',
      'arafah': 'Carafo',
      'muzdalifah': 'Muzdalifa',
      'mina': 'Minaa',
      'jamarat': 'Jamaraadka',
      'hair': 'Timaha',
      'other': 'Kale',
    });
    return '$_temp0';
  }

  @override
  String riteName(String rite) {
    String _temp0 = intl.Intl.selectLogic(rite, {
      'umrah': 'Cumro',
      'tamattu': 'Tamattuc',
      'qiran': 'Qiraan',
      'ifrad': 'Ifraad',
      'other': 'Xaj',
    });
    return '$_temp0';
  }

  @override
  String mistakeAppliesTo(String rites) {
    return 'Khuseeya: $rites';
  }

  @override
  String get mistakeWhy => 'Sababta';

  @override
  String get mistakesIntro =>
      'Aragti culimo la aqoonsan yahay khalad looma tirinayo sababtoo ah aragti kale ayaa ka duwan.';

  @override
  String get topicUnavailable => 'Mawduucan lama heli karo.';

  @override
  String topicEvidenceHeader(int count) {
    return 'Caddeynta ($count)';
  }

  @override
  String duaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count duco',
      one: '1 duco',
      zero: 'Weli duco ma jirto',
    );
    return '$_temp0';
  }

  @override
  String duaKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'ritual': 'Caddeyntiisu waxay ku xirtaa cibaadadan',
      'general': 'Duco guud, waqti kasta',
      'other': 'Duco',
    });
    return '$_temp0';
  }

  @override
  String get duaGeneralNote =>
      'Tani waa duco guud oo sax ah. Qayb waajib ah kama aha cibaado kasta.';

  @override
  String get duaContextLabel => 'Goorta la dhaho';

  @override
  String get duaCopy => 'Koobi qoraalka Carabiga';

  @override
  String get duaCopied => 'Qoraalka Carabiga waa la koobiyay';

  @override
  String get bookmarkAdd => 'Kaydi';

  @override
  String get bookmarkRemove => 'Ka saar kaydka';

  @override
  String get bookmarkSavedNote => 'Waa la kaydiyay';

  @override
  String get bookmarkRemovedNote => 'Kaydka waa laga saaray';

  @override
  String get duaRelatedSteps =>
      'Tallaabooyinka Xajka iyo Cumrada ee la xiriira';

  @override
  String get duaPrevious => 'Ducadii hore';

  @override
  String get duaNext => 'Ducada xigta';

  @override
  String get audioNotAvailable =>
      'Weli cod lama hayo. Cod waxaa lagu daraa oo keliya marka cod akhriye ruqsad leh laga hubiyo inuu u dhigmo qoraalkan.';

  @override
  String get audioError => 'Codkan lama shidi karo.';

  @override
  String get audioRestart => 'Ka bilow bilowga';

  @override
  String get audioRepeat => 'Ku celi';

  @override
  String audioReciter(String name) {
    return 'Akhriyaha: $name';
  }

  @override
  String get audioLoading => 'Codka waa la soo rarayaa…';

  @override
  String get bookmarksFilterEmpty =>
      'Weli wax lagu kaydiyay qaybtan ma jiraan.';

  @override
  String get guidedActiveTitle => 'Hagahaaga';

  @override
  String get guidedContinue => 'Sii wad hagaha';

  @override
  String get guidedResume => 'Dib u bilow hagaha';

  @override
  String get guidedPausedNote => 'Waa la hakiyay';

  @override
  String get guidedFinishedNote => 'Waa la dhammeeyay';

  @override
  String guidedProgress(int done, int total) {
    return '$done ka mid ah $total tallaabo ayaa la calaamadeeyay';
  }

  @override
  String guidedStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tallaabo',
      one: '1 tallaabo',
    );
    return '$_temp0';
  }

  @override
  String get guidedReset => 'Dib u deji hagaha';

  @override
  String get guidedResetTitle => 'Hagahan dib ma loo dejiyaa?';

  @override
  String guidedResetBody(String ritual) {
    return 'Tallaabooyinka aad u calaamadeysay $ritual waa la tirtiri doonaa. Dib looma soo celin karo.';
  }

  @override
  String get guidedResetConfirm => 'Dib u deji';

  @override
  String get guidedChangeTitle => 'Cibaadada ma la beddelaa?';

  @override
  String guidedChangeBody(String current, String next) {
    return 'Hagaha $current waa la hakinayaa oo waa la kaydinayaa. Waxaad ku soo noqon kartaa mar kasta. Ma bilaabaysaa $next?';
  }

  @override
  String get guidedChangeConfirm => 'Beddel';

  @override
  String guidedReviewIntro(String ritual) {
    return 'Kuwani waa tallaabooyinka $ritual, sida ay isu xigaan. Waad furi kartaa tallaabo kasta, dib baad u noqon kartaa, adigaana calaamadeeya tallaabooyinka. Tallaabooyinka qaar waxaa la samayn karaa tartiib ama waqti kale; tallaabadu way sheegaysaa.';
  }

  @override
  String get guidedStart => 'Bilow hagaha';

  @override
  String get guidedMarkComplete => 'Calaamadee inay dhammaatay';

  @override
  String get guidedCompleted => 'Waa la dhammeeyay';

  @override
  String get guidedUndoHint => 'Mar kale riix si aad uga noqoto';

  @override
  String get guidedSteps => 'Dhammaan tallaabooyinka';

  @override
  String get guidedMenu => 'Doorashooyinka hagaha';

  @override
  String get guidedPause => 'Haki hagaha';

  @override
  String get guidedExit => 'Ka bax hagaha';

  @override
  String get guidedDetails => 'Sharaxaad buuxda';

  @override
  String get guidedEvidence => 'Caddeynta iyo xukunka';

  @override
  String get guidedOpenLearning => 'Ku akhri habka barashada';

  @override
  String get guidedFinish => 'Dhammee hagaha';

  @override
  String get guidedCompleteTitle => 'Dhammaadka hagaha';

  @override
  String guidedCompleteBody(String ritual) {
    return 'Waxaad gaartay dhammaadka hagaha $ritual. App-ku wuxuu kaliya kaydiyaa tallaabooyinka aad calaamadeysay. Ma sheegi karo in Xajkaaga ama Cumradaadu sax yahay ama la aqbalay. Haddaad shaki ka qabto tallaabo, weydii caalim aqoon leh.';
  }

  @override
  String get guidedNotMarked => 'Tallaabooyin aan la calaamadeyn';

  @override
  String get guidedAllMarked => 'Dhammaan tallaabooyinka waa la calaamadeeyay.';

  @override
  String get guidedBackHome => 'Ku noqo Hoyga';

  @override
  String get guidedMarkingNote =>
      'Calaamadeynta tallaabooyinka waxay kaa caawisaa inaad la socoto. Ma xaqiijiso in cibaadadaadu sax tahay.';

  @override
  String get guidedInGuide => 'Ku sii wad habka gudashada';

  @override
  String get guidedNoContent => 'Hagahan weli lagama heli karo noocan app-ka.';

  @override
  String get learningContinue => 'Sii wad akhriska';

  @override
  String get learningNoCompletion =>
      'Akhrinta tallaabo ma calaamadeyso inay dhammaatay. Isticmaal habka gudashada marka aad gudanayso cibaadada.';

  @override
  String get guidedPrevShort => 'Hore';

  @override
  String get guidedNextShort => 'Xiga';

  @override
  String guidedTypeSummary(String summary, int count) {
    return '$summary · $count tallaabo';
  }

  @override
  String get counterPractice => 'Tababar — lama kaydiyo';

  @override
  String get counterPracticeOpen => 'Ku tababar tiriyaha';

  @override
  String get counterPracticeNote =>
      'Tani waa tababar. Tirintan lama kaydiyo, wax saameyn ahna kuma yeelato tirinta dhabta ah ama hagahaaga.';

  @override
  String get counterChange => 'Beddel';

  @override
  String get counterChooseTitle => 'Dooro waxa aad tirinayso';

  @override
  String get counterChooseIntro =>
      'Tirin kasta waxay ku xiran tahay tallaabadeeda. Mid kale ma beddesho.';

  @override
  String get counterChooseEmpty =>
      'Tallaabooyin tirin leh weli lagama heli karo noocan app-ka. Waxaad isticmaali kartaa tababarka.';

  @override
  String get counterNotStarted => 'Lama bilaabin';

  @override
  String get counterCompleteShort => 'Waa la dhammeeyay';

  @override
  String counterFraction(int count, int total) {
    return '$count / $total';
  }

  @override
  String counterStepLine(String ritual, String step) {
    return '$ritual · $step';
  }

  @override
  String counterResumeNote(int count, int total) {
    return 'Tirintan lama dhammeyn ($count / $total). Halkaas ka sii wad, ama dib u bilow.';
  }

  @override
  String get counterResetTitle => 'Tirinta dib ma loo bilaabaa?';

  @override
  String counterResetBody(int count, int total) {
    return 'Tirinta hadda ($count / $total) waxay ku noqonaysaa 0.';
  }

  @override
  String get counterUndo => 'Dib u celi';

  @override
  String get counterTawafInstruction =>
      'Riix «+» kaliya markaad dhammeyso wareeg buuxa: laga bilaabo Dhagaxa Madow ilaa aad mar kale gaarto.';

  @override
  String get counterTawafStartEnd =>
      'Wareeg kasta wuxuu ka bilaabmaa kuna dhammaadaa Dhagaxa Madow.';

  @override
  String get counterTawafDirection =>
      'Kacbadu waxay kaa xigtaa dhinaca bidix (lid ku ah socodka saacadda).';

  @override
  String saiPlace(String place) {
    String _temp0 = intl.Intl.selectLogic(place, {
      'safa': 'Safa',
      'marwah': 'Marwa',
      'other': '-',
    });
    return '$_temp0';
  }

  @override
  String counterSaiInstruction(String place) {
    return 'Riix «+» markaad gaarto $place.';
  }

  @override
  String counterSaiPassage(int number, String from, String to) {
    return 'Socodka $number: $from → $to';
  }

  @override
  String counterSaiAt(String place) {
    return 'Hadda waxaad joogtaa $place';
  }

  @override
  String get counterSaiOneWay =>
      'Socod kasta waa hal jiho: Safa → Marwa waa hal socod, Marwa → Safa waa socod kale.';

  @override
  String get counterSaiStart => 'Saciga wuxuu ka bilaabmaa Safa.';

  @override
  String passagesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count socod ayaa haray',
      one: 'Hal socod ayaa haray',
      zero: 'Socod kale ma harin',
    );
    return '$_temp0';
  }

  @override
  String get counterIncreaseSai => 'Ku dar hal socod';

  @override
  String get counterDecreaseSai => 'Ka jar hal socod';

  @override
  String get counterTawafDone => 'Toddobada wareeg waa la tiriyay.';

  @override
  String get counterSaiDone =>
      'Toddobada socod waa la tiriyay. Waxaad ku dhammaatay Marwa.';

  @override
  String get counterNoValidity =>
      'Tiriyuhu wuxuu kaa caawiyaa tirinta oo keliya. Ma xaqiijiyo in cibaadadu sax tahay ama la aqbalay.';

  @override
  String get counterIgnoredTap =>
      'Riixis labaad oo degdeg ah waa la iska dhaafay si aan laba jeer loo tirin.';

  @override
  String get counterUnsure => 'Ma ka shakisan tahay tirada?';

  @override
  String get counterBackToGuide => 'Ku noqo hagaha';

  @override
  String get counterStepMarked =>
      'Tallaabadan waxaa lagu calaamadeeyay hagaha inay dhammaatay.';

  @override
  String get counterMarkHint =>
      'Tirinta oo 7 gaartay tallaabada ma calaamadeyso. Adiga ayaa go\'aansanaya.';

  @override
  String get counterFeedback => 'Dareenka riixista';

  @override
  String get counterVibrate => 'Gariir';

  @override
  String get counterSound => 'Cod';

  @override
  String get counterSoundHint => 'Wuu damsan yahay marka hore.';

  @override
  String get counterOpen => 'Fur tiriyaha';

  @override
  String get screenSaiCounterShort => 'Saciga';

  @override
  String get screenTawafCounterShort => 'Dawaafka';

  @override
  String get progressEmpty =>
      'Weli ma jiro hage aad gudanayso. Ka bilow Habka Gudashada, horumarkaaguna halkan ayuu ka muuqan doonaa.';

  @override
  String get progressStartGuide => 'Fur Habka Gudashada';

  @override
  String get progressCurrentTitle => 'Hagaha hadda';

  @override
  String get progressStatusActive => 'Socda';

  @override
  String get progressStatusPaused => 'La hakiyay';

  @override
  String get progressStatusFinished => 'La xiray';

  @override
  String progressStepsLine(int done, int total) {
    return '$done ka mid ah $total tallaabo ayaa la calaamadeeyay';
  }

  @override
  String get progressCompletedLabel => 'La calaamadeeyay';

  @override
  String get progressRemainingLabel => 'Haray';

  @override
  String progressCurrentStep(String step) {
    return 'Tallaabada hadda: $step';
  }

  @override
  String get progressManageSteps => 'Calaamadee tallaabooyinka';

  @override
  String get progressReset => 'Dib u deji horumarka';

  @override
  String get progressResetTitle => 'Horumarka ma la tirtiraa?';

  @override
  String progressResetBody(String ritual) {
    return 'Fadhigan $ritual iyo tallaabooyinkii aad calaamadeysay waa la tirtiri doonaa. Tirinta Dawaafka iyo Saciga iyo taariikhda kale waa la hayaa. Dib looma soo celin karo.';
  }

  @override
  String get progressResetConfirm => 'Tirtir';

  @override
  String get progressNoValidity =>
      'Horumarku wuxuu muujiyaa oo keliya waxa aad app-kan ku calaamadeysay. Xataa 100% ma caddeynayo in Xajkaaga ama Cumradaadu sax yihiin ama la aqbalay.';

  @override
  String get progressOtherOpen => 'Hagayaal kale oo furan';

  @override
  String get progressCountersTitle => 'Tirinta Dawaafka iyo Saciga';

  @override
  String get progressCountersNote =>
      'Tirin kasta waa gooni. 7/7 tallaabada ma calaamadeyso.';

  @override
  String get progressLearningTitle => 'Barashada';

  @override
  String get progressLearningNote =>
      'Barashadu waa akhris iyo daraasad oo keliya. Kuma xisaabsana gudashada cibaadada.';

  @override
  String get progressLearningEmpty => 'Weli wax casharro ah ma aadan furin.';

  @override
  String progressLearningCounts(int studied, int total, int viewed) {
    return '$studied / $total la bartay · $viewed la eegay';
  }

  @override
  String progressLastStudied(String step) {
    return 'Ugu dambeysay: $step';
  }

  @override
  String get progressHistoryTitle => 'Taariikhda cibaadooyinka la xiray';

  @override
  String get progressHistoryEmpty => 'Weli ma jiro hage aad xirtay.';

  @override
  String progressFinishedOn(String date) {
    return 'La xiray $date';
  }

  @override
  String progressCountersKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tirin waa la kaydiyay',
      one: '1 tirin waa la kaydiyay',
    );
    return '$_temp0';
  }

  @override
  String get progressDelete => 'Tirtir';

  @override
  String get progressDeleteTitle => 'Taariikhdan ma la tirtiraa?';

  @override
  String progressDeleteBody(String ritual) {
    return 'Fadhiga $ritual ee la xiray iyo waxa lagu calaamadeeyay waa la tirtiri doonaa. Dib looma soo celin karo.';
  }

  @override
  String get progressReadOnly =>
      'Xogtan waxaa qoray nooc ka cusub oo app-ka ah. Waa la muujinayaa laakiin isbeddelada lama kaydinayo si aan xogtaas loo lumin.';

  @override
  String get progressStepsTitle => 'Calaamadee tallaabooyinka';

  @override
  String get progressStepsIntro =>
      'Calaamadee tallaabo markaad dhammeyso, ama ka saar calaamadda. Tallaabooyinka sunnada ah ama shardiga ah waad ka reebi kartaa haddii aadan sameynayn.';

  @override
  String get progressNeedOptional => 'Sunno ama bannaan (qabyo) · lama khasbo';

  @override
  String get progressNeedConditional =>
      'Shardi · waxaa la xisaabiyaa kaliya haddii ay ku khusayso';

  @override
  String get progressExcluded => 'Ma sameynayo';

  @override
  String get progressExclude => 'Ma sameynayo';

  @override
  String get progressInclude => 'Dib ugu dar';

  @override
  String get progressCurrentMarker => 'Halkan ayaad joogtaa';

  @override
  String get learningMarkStudied => 'Calaamadee inaan bartay';

  @override
  String get learningStudied => 'Waan bartay · ka saar';

  @override
  String get checklistLoadError =>
      'Liiska lama furi karo. Fadlan dib u fur app-ka.';

  @override
  String checklistDoneLine(int done, int total) {
    return '$done ka mid ah $total ayaa diyaar ah';
  }

  @override
  String checklistRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shay ayaa haray',
      one: 'Hal shay ayaa haray',
      zero: 'Wax ma harin',
    );
    return '$_temp0';
  }

  @override
  String get checklistOfficialNote =>
      'Shuruudaha safarka, fiisaha iyo tallaalka way isbeddelaan. Ka hubi meelaha rasmiga ah ee hadda ka hor safarka. Liiskani ma aha shuruudo joogto ah.';

  @override
  String get checklistPracticalNote =>
      'Liiskan waa talooyin wax ku ool ah, maaha waajibaad diimeed. Xukunnada Ixraamka iyo cibaadada waxaad ka eegtaa hagaha.';

  @override
  String get checklistIhramLink => 'Waxyaabaha Ixraamka laga reebay';

  @override
  String get checklistFilterAll => 'Dhammaan';

  @override
  String get checklistHideDone => 'Qari kuwa diyaarka ah';

  @override
  String get checklistCategoryDone => 'Qaybtan wax la muujiyo ma leh.';

  @override
  String get checklistItemDone => 'Diyaar';

  @override
  String get checklistKindOfficial => 'Hubi shuruudaha rasmiga ah';

  @override
  String get checklistKindIhram => 'La xiriira Ixraamka · eeg hagaha';

  @override
  String get checklistKindCustom => 'Adiga ayaa ku daray';

  @override
  String get checklistItemActions => 'Wax ka beddel ama tirtir';

  @override
  String get checklistAdd => 'Ku dar shay';

  @override
  String get checklistEdit => 'Wax ka beddel';

  @override
  String get checklistEditTitle => 'Wax ka beddel shayga';

  @override
  String get checklistDelete => 'Tirtir';

  @override
  String get checklistDeleteTitle => 'Shaygan ma la tirtiraa?';

  @override
  String checklistDeleteBody(String item) {
    return '«$item» waa laga saarayaa liiska.';
  }

  @override
  String get checklistItemLabel => 'Shayga';

  @override
  String get checklistCategoryLabel => 'Qaybta';

  @override
  String get checklistSave => 'Kaydi';

  @override
  String get checklistReset => 'Dib u bilow liiska';

  @override
  String get checklistResetTitle => 'Liiska dib ma loo bilaabaa?';

  @override
  String get checklistResetBody =>
      'Calaamad kasta waa laga saarayaa. Waxyaabaha aad ku dartay way sii jirayaan.';

  @override
  String get checklistResetConfirm => 'Dib u bilow';

  @override
  String get progressRingLabel => 'Horumar';

  @override
  String get checklistRingLabel => 'Diyaar';

  @override
  String get searchSuggestionTerms =>
      'Dawaaf, Saci, Ixraam, Carafo, Talbiyo, Xayd, Miiqaat, Dawaafka Macsalaamaynta';

  @override
  String get searchRecent => 'Raadintii u dambeysay';

  @override
  String get searchClearHistory => 'Tirtir taariikhda';

  @override
  String get searchClearHistoryTitle => 'Taariikhda raadinta ma la tirtiraa?';

  @override
  String get searchClearHistoryBody =>
      'Raadintaada u dambeysay waa laga tirtirayaa qalabkan.';

  @override
  String get searchClearHistoryConfirm => 'Tirtir';

  @override
  String searchRemoveRecent(String query) {
    return 'Ka saar “$query”';
  }

  @override
  String searchKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'guide': 'Hage',
      'step': 'Tallaabo',
      'ruling': 'Xukun',
      'dua': 'Duco',
      'evidence': 'Daliil',
      'topic': 'Mawduuc',
      'mistake': 'Khalad caam ah',
      'page': 'Bog',
      'other': 'Bog',
    });
    return '$_temp0';
  }

  @override
  String get searchMatchInText =>
      'Waxaa laga helay qoraalka aayadda, xadiiska ama ducada';

  @override
  String searchResultLabel(String kind, String title) {
    return '$kind: $title';
  }

  @override
  String bookmarksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shay oo la kaydiyay',
      one: '1 shay oo la kaydiyay',
      zero: 'Wax la kaydiyay ma jiro',
    );
    return '$_temp0';
  }

  @override
  String get bookmarksSearchHint => 'Ka raadi waxa aad kaydisay…';

  @override
  String bookmarksSort(String sort) {
    String _temp0 = intl.Intl.selectLogic(sort, {
      'recent': 'Kuwii u dambeeyay',
      'title': 'Magaca',
      'other': 'Kuwii u dambeeyay',
    });
    return '$_temp0';
  }

  @override
  String get bookmarksSortLabel => 'U kala horeysii';

  @override
  String get bookmarksClearAll => 'Tirtir dhammaan';

  @override
  String get bookmarksClearTitle =>
      'Dhammaan waxa aad kaydisay ma la tirtiraa?';

  @override
  String bookmarksClearBody(int count) {
    return '$count shay ayaa laga saarayaa kaydka. Nuxurka laftiisa waxba kama dhacaan.';
  }

  @override
  String bookmarksUnavailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count shay oo la kaydiyay hadda lama heli karo: waa la beddelay ama looma oggola noocan.',
      one: '1 shay oo la kaydiyay hadda lama heli karo: waa la beddelay ama looma oggola noocan.',
    );
    return '$_temp0';
  }

  @override
  String get bookmarksRemoveUnavailable => 'Ka saar';

  @override
  String get bookmarksNoMatch => 'Wax la kaydiyay oo u dhigma lama helin.';

  @override
  String get contentUnavailableTitle => 'Nuxurkan lama heli karo';

  @override
  String get contentUnavailableBody =>
      'Waxaa laga yaabaa in la beddelay ama aan loo oggolayn noocan. Haddii aad kaydisay, waxaad ka saari kartaa kaydka.';

  @override
  String get mistakeDetailTitle => 'Khalad caam ah';

  @override
  String get relatedStepsTitle => 'Tallaabooyinka la xiriira';

  @override
  String get rulingBookmarkLabel => 'Kaydi xukunkan';

  @override
  String get rulingBookmarkRemove => 'Ka saar xukunkan kaydka';

  @override
  String get settingsAppearance => 'Muuqaalka';

  @override
  String get settingsThemeTitle => 'Midabka';

  @override
  String textSizeOption(String size) {
    String _temp0 = intl.Intl.selectLogic(size, {
      'small': 'Yar',
      'normal': 'Caadi',
      'large': 'Weyn',
      'extraLarge': 'Aad u weyn',
      'other': 'Caadi',
    });
    return '$_temp0';
  }

  @override
  String get textSizeHint =>
      'Cabbirka taleefanka waa la ilaaliyaa; kan waa lagu darayaa.';

  @override
  String get textSizePreviewTitle => 'Tusaale';

  @override
  String get textSizePreviewBody =>
      'Qoraalkan wuxuu muujinayaa cabbirka aad dooratay.';

  @override
  String get textSizePreviewArabic => 'هَذَا نَصٌّ عَرَبِيٌّ لِلتَّجْرِبَةِ';

  @override
  String get audioDefaultSpeed => 'Xawaaraha codka';

  @override
  String audioSpeedValue(String speed) {
    return '$speed×';
  }

  @override
  String get audioRepeatSetting => 'Ku celi codka';

  @override
  String get audioRepeatHint => 'Ducadu way is-celinaysaa ilaa aad joojiso.';

  @override
  String get audioVolumeSetting => 'Heerka codka';

  @override
  String get audioVolumeHint => 'Waxay la socotaa heerka codka taleefanka.';

  @override
  String audioVolumeValue(int percent) {
    return '$percent%';
  }

  @override
  String get audioNeverAutoplay =>
      'Cod marna si toos ah uma bilaabmo. Riix “Dhageyso” si aad u dhageysato.';

  @override
  String get counterSoundSetting => 'Codka tiriyaha';

  @override
  String get counterSoundSettingHint =>
      'Cod gaaban marka la tiriyo. Wuu damsan yahay marka hore.';

  @override
  String get counterVibrateSetting => 'Gariirka tiriyaha';

  @override
  String get counterVibrateSettingHint => 'Gariir yar marka la tiriyo.';

  @override
  String get settingsAccessibility => 'Gaarsiinta';

  @override
  String get a11yLargeText => 'Qoraal weyn';

  @override
  String get a11yLargeTextHint => 'Qoraalka app-ka oo dhan ayaa la weyneeyaa.';

  @override
  String get a11yHighContrast => 'Isbarbardhig sare';

  @override
  String get a11yHighContrastHint =>
      'Qoraalka, xuduudaha iyo badhamada ayaa la xoojiyaa.';

  @override
  String get a11yReduceMotion => 'Dhaqdhaqaaq yar';

  @override
  String get a11yReduceMotionHint =>
      'Bog-u-gudubka iyo dhaqdhaqaaqa aan loo baahnayn waa la joojiyaa.';

  @override
  String get a11ySystemMotionOn =>
      'Taleefankaagu wuxuu codsaday dhaqdhaqaaq yar, waana la raacayaa.';

  @override
  String get a11yReadable => 'Akhris fudud';

  @override
  String get a11yReadableHint =>
      'Meel bannaan oo badan oo u dhexeysa sadarrada iyo qoraal madow.';

  @override
  String get settingsData => 'Maaraynta xogta';

  @override
  String get dataContentKept =>
      'Ficillada halkan waxay tirtiraan xogtaada oo keliya. Nuxurka diinta ee app-ka ku jira weligiis lama tirtiro.';

  @override
  String dataAction(String action) {
    String _temp0 = intl.Intl.selectLogic(action, {
      'search': 'Tirtir taariikhda raadinta',
      'bookmarks': 'Tirtir waxa la kaydiyay',
      'checklist': 'Dib u deji liiska safarka',
      'learning': 'Dib u deji horumarka barashada',
      'ritual': 'Dib u deji horumarka cibaadada',
      'preferences': 'Soo celi dejinta caadiga ah',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String dataActionBody(String action) {
    String _temp0 = intl.Intl.selectLogic(action, {
      'search': 'Raadintii u dambeysay ayaa laga tirtirayaa qalabkan.',
      'bookmarks': 'Dhammaan waxa aad kaydisay ayaa laga saarayaa liiska. Nuxurka laftiisa lama taabanayo.',
      'checklist': 'Calaamadaha liiska safarka ayaa laga qaadayaa. Shayada aad ku dartay way sii jiraan.',
      'learning': 'Tallaabooyinka aad akhriday ama baratay ee Habka Barashada ayaa la tirtirayaa.',
      'ritual': 'Hagayaasha tallaabo-tallaabada ah (kuwa socda iyo kuwa dhammaaday) iyo tiriyeyaasha Dawaafka iyo Saciga ayaa la tirtirayaa.',
      'preferences': 'Muuqaalka, cabbirka qoraalka, gaarsiinta, codka iyo jawaab-celinta tiriyaha ayaa dib loogu celinayaa sidii hore. Luqadda, waxa la kaydiyay iyo horumarkaagu way sii jiraan.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get dataCannotUndo => 'Tan lagama noqon karo.';

  @override
  String dataConfirm(String action) {
    String _temp0 = intl.Intl.selectLogic(action, {
      'preferences': 'Soo celi',
      'other': 'Tirtir',
    });
    return '$_temp0';
  }

  @override
  String get dataDone => 'Waa la sameeyay.';

  @override
  String get settingsAboutSection => 'Ku saabsan';

  @override
  String aboutAppVersion(String version) {
    return 'Nooca app-ka: $version';
  }

  @override
  String get aboutAppBody =>
      'Hage offline ah oo tallaabo-tallaabo u sharaxa Xajka iyo Cumrada, ducooyinka, daliilada iyo axkaamta, Af-Soomaali, Ingiriisi iyo Carabi.';

  @override
  String get aboutSources => 'Ilaha diinta';

  @override
  String get aboutVerification => 'Xaqiijinta nuxurka';

  @override
  String get aboutAcknowledgments => 'Codadka, sawirrada iyo farta';

  @override
  String get aboutLicenses => 'Shatiyada software-ka furan';

  @override
  String get sourcesIntro =>
      'Kuwani waa ilaha uu nuxurka app-ku tixraacayo, sida ay ugu qoran yihiin xogta app-ka. Il kasta xaaladdeeda dib-u-eegista ayaa la tusayaa.';

  @override
  String get sourcesEmpty =>
      'Il la tusi karo ma jirto. Ilaha weli lama ansixin, mana muuqdaan noocan.';

  @override
  String get verifyStatusTitle => 'Xaaladda hadda';

  @override
  String get verifyStatusBody =>
      'Nuxurka diinta ee app-kan weli waa qabyo. Ma uusan hubin, mana ansixin guddi culimo ah oo u qalma. Qoraal kasta oo aan la ansixin waxaa lagu calaamadeeyaa “Qabyo — lama hubin”, nooca dadweynaha loo daabacayana lama tusayo ilaa la ansixiyo.';

  @override
  String verifyApprovedCount(int approved, int total) {
    return 'La ansixiyay: $approved ka mid ah $total';
  }

  @override
  String verifyReviewerCount(int count) {
    return 'Dib-u-eegayaasha la diiwaangeliyay: $count';
  }

  @override
  String get verifyProcessTitle => 'Sida loo ansixiyo';

  @override
  String get verifyProcessBody =>
      'Qoraal kasta wuxuu u baahan yahay dib-u-eegis iyo ansixin ka timaadda dib-u-eegayaal u qalma, kuwaas oo lagu diiwaangeliyo xogta app-ka. App-ku isma ansixiyo, mana sheegto ansixin aan dhicin.';

  @override
  String get ackIllustrationsTitle => 'Sawirrada waxbarashada';

  @override
  String ackIllustrationsCount(int count) {
    return '$count sawir';
  }

  @override
  String get ackAudioTitle => 'Codadka ducooyinka';

  @override
  String get ackAudioNone =>
      'Weli cod duco ah kuma jiro app-ka. Marka cod lagu daro, akhriyaha iyo shatigiisa halkan ayaa lagu qori doonaa.';

  @override
  String ackAudioCount(int count) {
    return '$count cod';
  }

  @override
  String get ackFontsTitle => 'Farta';

  @override
  String get ackFontsBody =>
      'IBM Plex Sans Arabic iyo Amiri, shatiga SIL Open Font License 1.1.';

  @override
  String get privacyIntro =>
      'Siyaasaddan waxay sharraxaysaa sida app-ku u maareeyo xogta. Waxay ku saleysan tahay sida app-ka loo dhisay.';

  @override
  String get privacyNoAdsTitle => 'Xayeysiis ma jiro';

  @override
  String get privacyNoAdsBody =>
      'App-ku ma muujiyo xayeysiis, mana la wadaago xog shirkado xayeysiis.';

  @override
  String get privacyNoLocationTitle => 'Goobta lama raadraaco';

  @override
  String get privacyNoLocationBody =>
      'App-ku ma isticmaalo GPS, mana weydiisto goobtaada.';

  @override
  String get privacyStoredTitle => 'Waxa qalabkan lagu kaydiyo';

  @override
  String get privacyStoredBody =>
      'Luqadda iyo dejintaada, waxa aad kaydisay, raadintii u dambeysay, liiska safarka, horumarka barashada iyo hagaha, iyo tiriyeyaasha Dawaafka iyo Saciga. App-ku xogtan meelna uma diro; kaydka taleefankaaga, haddii aad shiday, wuu koobiyeyn karaa.';

  @override
  String get privacyDeleteTitle => 'Sida xogta loo tirtiro';

  @override
  String get privacyDeleteBody =>
      'Dejinta → Maaraynta xogta, ama ka saar app-ka taleefanka.';

  @override
  String get privacyChangesTitle => 'Isbeddellada';

  @override
  String get privacyChangesBody =>
      'Haddii app-ku bilaabo isticmaal internet ama xog cusub, siyaasaddan waa la cusboonaysiin doonaa kahor.';

  @override
  String get settingsOn => 'Shidan';

  @override
  String get settingsOff => 'Dansan';

  @override
  String get placesTitle => 'Goobaha la booqdo';

  @override
  String get placesCityMakkah => 'Makka';

  @override
  String get placesCityMadinah => 'Madiina';

  @override
  String placesCityCount(String count) {
    return '$count goobood';
  }

  @override
  String get placesCitiesSection => 'Magaalooyinka';

  @override
  String get placesToolsSection => 'Khariidado iyo qalab';

  @override
  String get placesCategoriesTitle => 'Qaybaha';

  @override
  String get placesAll => 'Dhammaan';

  @override
  String get placesCatMosque => 'Masaajid';

  @override
  String get placesCatHistorical => 'Goobo taariikhi ah';

  @override
  String get placesCatRitual => 'Goobaha cibaadada Xajka';

  @override
  String get placesCatMiqat => 'Miiqaadyada';

  @override
  String get placesCatCemetery => 'Qabuuraha';

  @override
  String get placesCatServices => 'Adeegyada muhiimka ah';

  @override
  String get placesNearby => 'Goobaha kuu dhow';

  @override
  String get placesSaved => 'Goobaha la keydiyay';

  @override
  String get placesVisited => 'Goobaha la booqday';

  @override
  String get placesPlan => 'Liiskayga booqashada';

  @override
  String get placesSearchHint => 'Raadi goob';

  @override
  String get placesSearchTitle => 'Raadi goobaha';

  @override
  String get placesNoResults => 'Wax goob ah lama helin.';

  @override
  String get placesListView => 'Liis';

  @override
  String get placesMapView => 'Khariidad';

  @override
  String get placesViewDetails => 'Faahfaahin';

  @override
  String get placesDirections => 'Jihada';

  @override
  String get placesSave => 'Keydi';

  @override
  String get placesUnsave => 'La keydiyay';

  @override
  String get placesViewOnMap => 'Ku eeg khariidadda';

  @override
  String get placesShare => 'Koobiyee goobta';

  @override
  String get placesShareCopied =>
      'Goobta waa la koobiyeeyay. Waad la wadaagi kartaa.';

  @override
  String get placesAddPlan => 'Ku dar liiskayga';

  @override
  String get placesRemovePlan => 'Ka saar liiskayga';

  @override
  String get placesMarkVisited => 'Waan booqday';

  @override
  String get placesUnmarkVisited => 'La booqday ✓';

  @override
  String get placesVisitNote =>
      'Booqashadu saamayn kuma laha horumarka Xajka ama Cumrada.';

  @override
  String get placesEmptySaved => 'Weli goob ma keydin.';

  @override
  String get placesEmptyVisited => 'Weli goob lama calaamadin \"la booqday\".';

  @override
  String get placesSectionLocation => 'Goobta';

  @override
  String get placesSectionHistory => 'Taariikhda';

  @override
  String get placesSectionSignificance => 'Muhiimadda';

  @override
  String get placesSectionGuidance => 'Hagitaan';

  @override
  String get placesSectionReferences => 'Tixraacyo';

  @override
  String get placesSectionAccess => 'Gaaritaanka';

  @override
  String get placesSectionPhoto => 'Sawirka';

  @override
  String get placesGuidanceSunnah => 'Waxa sunnada ku sugan';

  @override
  String get placesGuidanceEtiquette => 'Edebta';

  @override
  String get placesGuidanceMistake => 'Khaladaad iyo fahan qaldan';

  @override
  String get placesGuidanceSafety => 'Badbaadada';

  @override
  String get placesNoSpecialWorship =>
      'Ma jiro caddeyn sugan oo sheegaysa fadli gaar ah ama cibaado gaar ah oo booqashada goobtan leh.';

  @override
  String get placesNotRequired =>
      'Booqashadu shardi uma aha Xajka ama Cumrada.';

  @override
  String get placesClassRitual => 'Goob cibaadada Xajka ama Cumrada';

  @override
  String get placesClassSunnah => 'Booqasho sunnada ku sugan';

  @override
  String get placesClassHistorical =>
      'Goob taariikhi ah, cibaado gaar ah ma leh';

  @override
  String get placesClassService => 'Goob adeeg';

  @override
  String placesCoordinates(String coords) {
    return 'Isku-duwayaasha: $coords';
  }

  @override
  String get placesCoordSource => 'Isha goobta: OpenStreetMap (ODbL)';

  @override
  String placesPhotoCredit(String author, String license) {
    return 'Sawir: $author · $license · Wikimedia Commons';
  }

  @override
  String get placesNoPhoto => 'Sawir shati leh lama helin';

  @override
  String placesDistance(String distance) {
    return '$distance · xariiq toos ah';
  }

  @override
  String placesMeters(String value) {
    return '$value m';
  }

  @override
  String placesKm(String value) {
    return '$value km';
  }

  @override
  String get placesStraightLineNote =>
      'Masaafadu waa xariiq toos ah, ma aha jidka lugta. Jidka dhabta ahi wuu ka dheeraan karaa.';

  @override
  String placesReferenceQuran(String ref) {
    return 'Qur\'aanka $ref';
  }

  @override
  String placesReferenceHadith(String collection, String number) {
    return '$collection, lambar $number (la hubiyo)';
  }

  @override
  String placesCollectionName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'bukhari': 'Saxiix al-Bukhaari',
      'muslim': 'Saxiix Muslim',
      'tirmidhi': 'Sunan at-Tirmidhi',
      'abu_dawud': 'Sunan Abii Daawuud',
      'ibn_majah': 'Sunan Ibn Maajah',
      'other': '$name',
    });
    return '$_temp0';
  }

  @override
  String placesBookName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'ibn_saad': 'Ibn Sacd, at-Tabaqaat al-Kubraa (la hubiyo)',
      'ibn_hisham': 'Ibn Hishaam, as-Siirah an-Nabawiyyah (la hubiyo)',
      'other': '$name',
    });
    return '$_temp0';
  }

  @override
  String placesLastVerified(String date) {
    return 'Xogta goobta: $date';
  }

  @override
  String get mapTitle => 'Khariidadaha offline';

  @override
  String mapAreaName(String area) {
    String _temp0 = intl.Intl.selectLogic(area, {
      'makkah': 'Makka',
      'mina': 'Mina',
      'muzdalifah': 'Muzdalifa',
      'arafat': 'Carafaad',
      'madinah': 'Madiina',
      'other': '$area',
    });
    return '$_temp0';
  }

  @override
  String get mapZoomIn => 'Weyneey';

  @override
  String get mapZoomOut => 'Yaree';

  @override
  String get mapMyLocation => 'Xarumee goobtayda';

  @override
  String mapAttribution(String date) {
    return '© OpenStreetMap contributors (ODbL) · xogta $date';
  }

  @override
  String get mapOfflineWarning =>
      'Khariidaddu ma muujinayso xiritaanka ku-meel-gaarka ah, nidaamka isku-buuqa Xajka iyo meelaha la xiray. Raac tilmaamaha maamulka.';

  @override
  String get mapOutsideArea => 'Goobtaadu waxay ka baxsan tahay khariidaddan.';

  @override
  String get mapShowServices => 'Adeegyada';

  @override
  String serviceType(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'hospital': 'Isbitaal',
      'clinic': 'Rug caafimaad',
      'pharmacy': 'Farmashiye',
      'wudu': 'Meel weysa',
      'restroom': 'Musqul',
      'zamzam': 'Biyaha Zamzam',
      'bus': 'Boosteejo bas',
      'transport': 'Saldhig gaadiid',
      'emergency': 'Gurmad degdeg ah',
      'other': 'Adeeg',
    });
    return '$_temp0';
  }

  @override
  String get servicesAll => 'Dhammaan adeegyada';

  @override
  String servicesLastVerified(String date) {
    return 'Xogta OpenStreetMap ee $date. Goobaha lama hubin; ma sheegayno in adeeg hadda furan yahay.';
  }

  @override
  String get servicesNearestFirst => 'Kuwa ugu dhow ayaa ugu horreeya';

  @override
  String servicesUnnamed(String type) {
    return '$type (magac la\'aan)';
  }

  @override
  String servicesGender(String gender) {
    String _temp0 = intl.Intl.selectLogic(gender, {
      'men': 'Ragga',
      'women': 'Haweenka',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String servicesShowing(String shown, String total) {
    return '$shown ka mid ah $total';
  }

  @override
  String get servicesShowMore => 'Tus kuwo kale';

  @override
  String get locationTitle => 'Goobta iyo GPS';

  @override
  String get locationStatusOff => 'GPS-ka taleefanku waa dansan yahay.';

  @override
  String get locationStatusDenied => 'Ogolaanshaha goobta lama bixin.';

  @override
  String get locationStatusDeniedForever =>
      'Ogolaanshaha goobta waa la xiray; ka beddel dejinta taleefanka.';

  @override
  String get locationStatusWaiting => 'Waxaa la sugayaa calaamadda GPS…';

  @override
  String locationStatusReady(String accuracy) {
    return 'Goobtaada waa la helay (sax ilaa ±$accuracy m).';
  }

  @override
  String get locationStatusUnsupported => 'Qalabkan goob ma bixin karo.';

  @override
  String get locationStatusStale =>
      'Goobta ugu dambeysay waa duug; waxaa la sugayaa mid cusub.';

  @override
  String get locationAccuracyLow =>
      'Saxnaantu waa hoose; masaafaduhu waa qiyaas.';

  @override
  String get locationAllow => 'Oggolow goobta';

  @override
  String get locationOpenSettings => 'Fur dejinta';

  @override
  String get locationTurnOn => 'Shid GPS-ka';

  @override
  String get locationPrivacy =>
      'Goobtaada waxaa loo isticmaalaa taleefanka gudihiisa oo keliya; meelna looma diro, lamana keydiyo.';

  @override
  String get locationBrowseWithout =>
      'Waxaad weli daalacan kartaa dhammaan goobaha iyo khariidadaha adigoon goob bixin.';

  @override
  String get locationOffline => 'GPS-ku internet uma baahna.';

  @override
  String get directionsTitle => 'Jihada iyo masaafada';

  @override
  String directionsBearing(String degrees, String point) {
    return '$degrees° laga bilaabo woqooyiga · $point';
  }

  @override
  String compassPoint(String point) {
    String _temp0 = intl.Intl.selectLogic(point, {
      'n': 'Woqooyi',
      'ne': 'Woqooyi-bari',
      'e': 'Bari',
      'se': 'Koonfur-bari',
      's': 'Koonfur',
      'sw': 'Koonfur-galbeed',
      'w': 'Galbeed',
      'nw': 'Woqooyi-galbeed',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get directionsArrowNote =>
      'Fallaadhu waxay tilmaamaysaa jihada marka laga eego woqooyiga dhabta ah, ma aha jihada taleefanka.';

  @override
  String get directionsNoRoute =>
      'Jid lugeed oo la hubiyay lama hayo. Tani ma aha jid: waa jihada iyo masaafada xariiqda tooska ah.';

  @override
  String directionsTo(String name) {
    return 'Ilaa: $name';
  }

  @override
  String get directionsFrom => 'Ka: goobtaada hadda';

  @override
  String get directionsNear => 'Waxaad u dhowdahay goobta.';

  @override
  String get directionsNeedLocation =>
      'Si jihada loo muujiyo, waxaa loo baahan yahay goobtaada.';

  @override
  String get hotelTitle => 'Hel hoteelkayga';

  @override
  String get hotelSaveTitle => 'Keydi goobta hoteelka';

  @override
  String get hotelNone => 'Weli hoteel ma keydin.';

  @override
  String get hotelAdd => 'Keydi hoteelkayga';

  @override
  String get hotelEdit => 'Wax ka beddel';

  @override
  String get hotelName => 'Magaca hoteelka';

  @override
  String get hotelNote => 'Qoraal (qol, dabaq, albaab)';

  @override
  String get hotelUseGps => 'Isticmaal goobtayda hadda';

  @override
  String get hotelLat => 'Loolka (latitude)';

  @override
  String get hotelLng => 'Dhererka (longitude)';

  @override
  String get hotelInvalidCoords => 'Geli isku-duwayaal sax ah.';

  @override
  String get hotelNameRequired => 'Geli magaca hoteelka.';

  @override
  String get hotelRemove => 'Tirtir hoteelka';

  @override
  String get hotelRemoveConfirm => 'Hoteelka la keydiyay ma la tirtiraa?';

  @override
  String hotelGpsUsed(String accuracy) {
    return 'Goobta GPS ayaa la isticmaalay (±$accuracy m).';
  }

  @override
  String get hotelLocalOnly =>
      'Xogta hoteelka waxay ku keydsan tahay taleefankan oo keliya; meelna looma diro.';

  @override
  String get hotelSaved => 'Hoteelka waa la keydiyay.';
}
