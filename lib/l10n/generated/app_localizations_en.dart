// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Hajj and Umrah Guide';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsTheme => 'Appearance';

  @override
  String get themeSystem => 'Same as phone';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String aboutContentVersion(String version) {
    return 'Content version: $version';
  }

  @override
  String get pageNotFound => 'Page not found.';

  @override
  String get navHome => 'Home';

  @override
  String get navSearch => 'Search';

  @override
  String get navBookmarks => 'Saved';

  @override
  String get navSettings => 'Settings';

  @override
  String get back => 'Back';

  @override
  String progressLabel(int done, int total, int percent) {
    return 'Progress: $done / $total ($percent%)';
  }

  @override
  String stepNumber(int number) {
    return 'Step $number';
  }

  @override
  String get stepDone => 'Completed';

  @override
  String get stepNotDone => 'Not completed';

  @override
  String get howToDoIt => 'How to do it';

  @override
  String get evidenceTitle => 'Evidence';

  @override
  String get correctWay => 'Correct way';

  @override
  String get wrongWay => 'Wrong way';

  @override
  String get draftNotReviewed => 'DRAFT — NOT REVIEWED';

  @override
  String get audioPlay => 'Play';

  @override
  String get audioPause => 'Pause';

  @override
  String get audioPrevious => 'Previous';

  @override
  String get audioNext => 'Next';

  @override
  String audioSpeed(String speed) {
    return 'Speed $speed';
  }

  @override
  String get counterIncrease => 'Add one round';

  @override
  String get counterDecrease => 'Remove one round';

  @override
  String get counterReset => 'Start over';

  @override
  String counterValue(int count, int total) {
    return '$count of $total';
  }

  @override
  String get searchHint => 'Search…';

  @override
  String get clearSearch => 'Clear';

  @override
  String get dialogCancel => 'Cancel';

  @override
  String get dialogConfirm => 'Yes';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get retry => 'Try again';

  @override
  String get emptyTitle => 'Nothing here yet';

  @override
  String pageIndicator(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get designSystemTitle => 'Design system (dev)';

  @override
  String get screenHome => 'Home';

  @override
  String get screenGuides => 'Guides';

  @override
  String get screenUmrah => 'Umrah';

  @override
  String get screenHajj => 'Hajj';

  @override
  String get screenHajjTypes => 'Hajj types';

  @override
  String hajjTypeTitle(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'tamattu': 'Tamattu\' Hajj',
      'qiran': 'Qiran Hajj',
      'ifrad': 'Ifrad Hajj',
      'other': 'Hajj',
    });
    return '$_temp0';
  }

  @override
  String get screenDuas => 'Duas & Adhkar';

  @override
  String get screenTools => 'Tools';

  @override
  String get screenTawafCounter => 'Tawaf counter';

  @override
  String get screenSaiCounter => 'Sa\'i counter';

  @override
  String get screenChecklist => 'Checklist';

  @override
  String get screenProgress => 'My progress';

  @override
  String get screenSearch => 'Search';

  @override
  String get screenBookmarks => 'Saved';

  @override
  String get screenLanguage => 'Choose language';

  @override
  String get screenAbout => 'About';

  @override
  String screenStep(String id) {
    return 'Step: $id';
  }

  @override
  String screenDua(String id) {
    return 'Dua: $id';
  }

  @override
  String screenReference(String id) {
    return 'Reference: $id';
  }

  @override
  String screenTopic(String id) {
    return 'Topic: $id';
  }

  @override
  String screenGuidedSession(String id) {
    return 'Guided session: $id';
  }

  @override
  String get linkOnboardingLanguage => 'Onboarding: language';

  @override
  String get sampleStep => 'Step (sample)';

  @override
  String get sampleDua => 'Dua (sample)';

  @override
  String get sampleReference => 'Reference (sample)';

  @override
  String get sampleTopic => 'Topic (sample)';

  @override
  String get sampleGuidedSession => 'Guided session (sample)';

  @override
  String aboutContentChannel(String channel) {
    return 'Content channel: $channel';
  }

  @override
  String get languageSomali => 'Somali';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'Arabic';

  @override
  String get languageSelectorHint =>
      'Choose your language. It changes right away.';

  @override
  String percentValue(int percent) {
    return '$percent%';
  }

  @override
  String progressRingSemantics(String label, int percent, int done, int total) {
    return '$label: $percent%, $done of $total';
  }

  @override
  String stepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps',
      one: '1 step',
      zero: 'No steps',
    );
    return '$_temp0';
  }

  @override
  String roundsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rounds left',
      one: '1 round left',
      zero: 'No rounds left',
    );
    return '$_temp0';
  }

  @override
  String get homeProgressHint => 'See the steps you have completed';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get pendingFeatureTitle => 'This section is not ready yet';

  @override
  String get pendingFeatureBody =>
      'It will be added in a later update. What you see here for now is layout only.';

  @override
  String get contentPendingTitle => 'Content awaiting review';

  @override
  String get contentPendingBody =>
      'Instructions and evidence will be added after scholars review them. No religious instructions are shown here.';

  @override
  String get placeholderSampleLabel => 'SAMPLE — NOT APPROVED CONTENT';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get homeCardHajj => 'Hajj';

  @override
  String get homeCardUmrah => 'Umrah';

  @override
  String get homeCardHajjHint => 'Types and steps';

  @override
  String get homeCardUmrahHint => 'Steps of Umrah';

  @override
  String get homeContinueTitle => 'Continue learning';

  @override
  String ritualName(String ritual) {
    String _temp0 = intl.Intl.selectLogic(ritual, {
      'umrah': 'Umrah',
      'hajj': 'Hajj',
      'hajj_tamattu': 'Hajj Tamattu',
      'hajj_qiran': 'Hajj Qiran',
      'hajj_ifrad': 'Hajj Ifrad',
      'other': 'Guide',
    });
    return '$_temp0';
  }

  @override
  String stepsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps done',
      one: '1 step done',
      zero: 'No steps done',
    );
    return '$_temp0';
  }

  @override
  String get homeModesTitle => 'Choose a mode';

  @override
  String get modeLearning => 'Learning mode';

  @override
  String get modeLearningHint => 'Read the steps and their evidence to learn';

  @override
  String get modeGuided => 'Guided mode';

  @override
  String get modeGuidedHint =>
      'Step-by-step guidance while you perform the rites';

  @override
  String get homeQuickTitle => 'Quick access';

  @override
  String get hajjGuideTitle => 'Hajj guide';

  @override
  String get umrahGuideTitle => 'Umrah guide';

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
  String get sectionOverview => 'Overview';

  @override
  String get sectionSteps => 'Steps';

  @override
  String get sectionMore => 'More guidance';

  @override
  String get guidanceMenWomen => 'Guidance for men and women';

  @override
  String get commonMistakes => 'Common mistakes';

  @override
  String get specialCircumstances => 'Special circumstances';

  @override
  String evidenceFor(String ritual) {
    String _temp0 = intl.Intl.selectLogic(ritual, {
      'umrah': 'Evidence for Umrah',
      'hajj': 'Evidence for Hajj',
      'other': 'Evidence',
    });
    return '$_temp0';
  }

  @override
  String get audienceMen => 'Men';

  @override
  String get audienceWomen => 'Women';

  @override
  String stepTitle(String step) {
    String _temp0 = intl.Intl.selectLogic(step, {
      'umrah_prep': 'Preparing for Umrah',
      'umrah_miqat': 'Miqat',
      'umrah_ihram': 'Ihram',
      'umrah_talbiyah': 'Talbiyah',
      'umrah_arrival': 'Arriving at al-Masjid al-Haram',
      'umrah_tawaf': 'Tawaf',
      'umrah_sai': 'Sa\'i',
      'umrah_hair': 'Shaving or shortening the hair',
      'other': 'Step',
    });
    return '$_temp0';
  }

  @override
  String stepOfTotal(int number, int total) {
    return 'Step $number of $total';
  }

  @override
  String get previousStep => 'Previous step';

  @override
  String get nextStep => 'Next step';

  @override
  String get illustrationPending => 'Illustration awaiting review';

  @override
  String illustrationPlaceholderLabel(String title) {
    return 'Illustration placeholder: $title';
  }

  @override
  String get evidencePendingBody =>
      'The evidence (a verse or hadith) will be added once its source and text are verified.';

  @override
  String get guidedModeIntro =>
      'Follow your Hajj or Umrah one step at a time, without the internet. You mark each step yourself when you have done it.';

  @override
  String get guidedChooseRitual => 'What are you performing?';

  @override
  String get duaCategoriesSection => 'Categories';

  @override
  String duaCategory(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'travel': 'Travel',
      'miqat_ihram': 'Miqat and ihram',
      'talbiyah': 'Talbiyah',
      'mosque': 'Entering the mosque',
      'tawaf': 'Tawaf',
      'safa_marwah': 'Safa and Marwah',
      'arafah': 'Arafah',
      'muzdalifah': 'Muzdalifah',
      'mina_jamarat': 'Mina and the Jamarat',
      'general': 'General supplications',
      'morning_evening': 'Morning and evening adhkar',
      'return_travel': 'Returning from travel',
      'other': 'Duas',
      'other': 'Duas',
    });
    return '$_temp0';
  }

  @override
  String duaSampleTitle(int number) {
    return 'Sample dua $number';
  }

  @override
  String get arabicTextLabel => 'Arabic text';

  @override
  String get duaArabicPending =>
      'The Arabic text will be added after verification.';

  @override
  String get translationLabel => 'Translation';

  @override
  String get translationPending => 'Translation pending.';

  @override
  String get referenceLabel => 'Reference';

  @override
  String get referencePending => 'Reference pending.';

  @override
  String get audioPendingNote => 'Audio will be added in a later update.';

  @override
  String get bookmarkComingSoon => 'Bookmarking is coming soon';

  @override
  String searchFilter(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'all': 'All',
      'hajj': 'Hajj',
      'umrah': 'Umrah',
      'duas': 'Duas',
      'evidence': 'Evidence',
      'rulings': 'Rulings',
      'special': 'Special circumstances',
      'other': 'All',
    });
    return '$_temp0';
  }

  @override
  String get searchStartTitle => 'What are you looking for?';

  @override
  String get searchStartBody =>
      'Search steps, duas, evidence, rulings and special circumstances. You can type in Somali, English or Arabic.';

  @override
  String get searchNoResultsTitle => 'No results';

  @override
  String searchNoResultsBody(String query) {
    return 'Nothing matches “$query”. Try another word, spelling or filter.';
  }

  @override
  String searchResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
      zero: 'No results',
    );
    return '$_temp0';
  }

  @override
  String get searchSuggestions => 'Suggested searches';

  @override
  String bookmarkFilter(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'all': 'All',
      'hajj': 'Hajj',
      'umrah': 'Umrah',
      'duas': 'Duas',
      'evidence': 'Evidence',
      'rulings': 'Rulings',
      'special': 'Special circumstances',
      'other': 'All',
    });
    return '$_temp0';
  }

  @override
  String get bookmarksEmptyTitle => 'Nothing saved yet';

  @override
  String get bookmarksEmptyBody =>
      'Steps, duas, evidence and rulings you save will appear here. Tap the bookmark button on a page to save it.';

  @override
  String get settingsTextSize => 'Text size';

  @override
  String get settingsAudio => 'Audio';

  @override
  String get settingsInfo => 'Information';

  @override
  String get screenPrivacy => 'Privacy';

  @override
  String get screenGuidedMode => 'Guided mode';

  @override
  String get privacyOfflineTitle => 'Works fully offline';

  @override
  String get privacyOfflineBody =>
      'All content is inside the app. The app does not need the internet.';

  @override
  String get privacyNoAccountTitle => 'No account';

  @override
  String get privacyNoAccountBody => 'There is no sign-up or sign-in.';

  @override
  String get privacyNoTrackingTitle => 'No tracking';

  @override
  String get privacyNoTrackingBody =>
      'The app does not collect or send any data about you and uses no analytics.';

  @override
  String get privacyLocalTitle => 'Your data is kept on your phone';

  @override
  String get privacyLocalBody =>
      'Language, theme and progress are stored on this device. The app sends them nowhere. If your phone\'s own backup (Google or iCloud) is on, the phone may include them in that backup. Uninstalling the app removes them from this device.';

  @override
  String get sectionPending =>
      'This section will be added after scholarly review.';

  @override
  String get evidenceTypeQuran => 'Quran';

  @override
  String get evidenceTypeHadith => 'Hadith';

  @override
  String get evidenceExcerpt => 'Part of the verse';

  @override
  String get evidenceTranslationPending =>
      'The translation of the meaning is not approved yet.';

  @override
  String get translationFallback =>
      'No approved translation in this language yet. The Somali translation is shown.';

  @override
  String quranReference(String surah, String ayah) {
    return 'Quran, surah $surah, verse $ayah';
  }

  @override
  String hadithReference(String collection, String number, String scheme) {
    return '$collection, no. $number ($scheme)';
  }

  @override
  String hadithGrade(String grade) {
    String _temp0 = intl.Intl.selectLogic(grade, {
      'sahih': 'Sahih (authentic)',
      'hasan': 'Hasan (good)',
      'daif': 'Da’if (weak)',
      'mawdu': 'Mawdu’ (fabricated)',
      'other': 'Not graded',
    });
    return '$_temp0';
  }

  @override
  String gradingLine(String grade) {
    return 'Grading: $grade';
  }

  @override
  String gradingLineBy(String grade, String scholar) {
    return 'Grading: $grade — $scholar';
  }

  @override
  String get scholarlyDifferences => 'Scholarly differences';

  @override
  String rulingPositionLine(String schools, String category) {
    return '$schools: $category';
  }

  @override
  String get explanationTitle => 'Explanation';

  @override
  String evidenceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count evidence texts',
      one: '1 evidence text',
    );
    return '$_temp0';
  }

  @override
  String get hajjCompareTitle => 'Compare the Hajj types';

  @override
  String get hajjCompareHint => 'Intention, ihram, tawaf, sa’i and hady';

  @override
  String comparisonRow(String row) {
    String _temp0 = intl.Intl.selectLogic(row, {
      'intention': 'Intention',
      'ihram': 'Ihram',
      'umrah': 'Umrah',
      'tawaf': 'Tawaf',
      'sai': 'Sa’i',
      'hady': 'Hady',
      'sequence': 'Order of the rites',
      'other': 'Other',
    });
    return '$_temp0';
  }

  @override
  String hajjTypeShort(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'tamattu': 'Umrah before Hajj',
      'qiran': 'Hajj and Umrah in one ihram',
      'ifrad': 'Hajj only',
      'other': 'Hajj',
    });
    return '$_temp0';
  }

  @override
  String get chooseHajjType => 'Choose your Hajj type';

  @override
  String openGuideOf(String name) {
    return 'Open guide: $name';
  }

  @override
  String get rulingPendingReview => 'The ruling awaits scholarly review.';

  @override
  String get sectionMeaning => 'Meaning';

  @override
  String get sectionIntention => 'Intention';

  @override
  String get sectionTimeline => 'Hajj timeline';

  @override
  String get stepWhatToDo => 'What to do';

  @override
  String get sectionDuas => 'Duas and Adhkar';

  @override
  String get duasPendingBody =>
      'Duas for this step will be added once their wording and source are verified.';

  @override
  String get sectionClassification => 'Ruling';

  @override
  String get sectionWarnings => 'Important warnings';

  @override
  String get sectionOrderNote => 'Order and timing';

  @override
  String get draftContentNotice =>
      'These instructions are a draft not yet checked by scholars. Confirm with a scholar before relying on them.';

  @override
  String stepDayLocation(String day, String location) {
    return '$day · $location';
  }

  @override
  String get finishUmrah => 'Finish Umrah';

  @override
  String get umrahCompleteTitle => 'Your Umrah is complete';

  @override
  String get umrahCompleteBody =>
      'You have gone through all the steps of Umrah in this guide.';

  @override
  String get umrahCompleteSteps => 'Steps you completed';

  @override
  String get umrahCompleteDoubt =>
      'If you are unsure about a step, missed one, or made a mistake, ask a qualified scholar. Guidance on mistakes and special circumstances is linked here.';

  @override
  String get backToGuides => 'Back to guides';

  @override
  String get illustrationEnlarge => 'Tap to enlarge the illustration';

  @override
  String get illustrationCorrect => 'Correct';

  @override
  String get illustrationIncorrect => 'Incorrect';

  @override
  String get illustrationDraftNote =>
      'This illustration is a draft; it has not yet been checked by scholars and experts.';

  @override
  String get sectionIllustrations => 'Educational illustrations';

  @override
  String get guidanceMen => 'Guidance for men';

  @override
  String get guidanceWomen => 'Guidance for women';

  @override
  String get ihramProhibitions => 'Ihram prohibitions';

  @override
  String get fidyaDamHady => 'Fidya, dam and hady';

  @override
  String get guidanceIntro =>
      'This guidance is a draft not yet reviewed by scholars. Where the schools differ, each view is shown.';

  @override
  String get sectionPracticalGuidance => 'Practical guidance';

  @override
  String get sectionRelatedSteps => 'Related steps';

  @override
  String get askScholarNote =>
      'This is general guidance. For your own case, ask a scholar qualified in Hajj.';

  @override
  String get tagAskScholar => 'Ask a scholar';

  @override
  String get tagGeneralGuidance => 'General guidance';

  @override
  String guidanceDetail(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'applies_to': 'Who it applies to',
      'conditions': 'Conditions',
      'exceptions': 'Exceptions',
      'consequence': 'Consequence and compensation',
      'deliberate': 'If done deliberately',
      'forgetful': 'If done forgetfully',
      'ignorance': 'If done out of ignorance',
      'necessity': 'In case of necessity',
      'differences': 'Scholarly differences',
      'other': 'Details',
    });
    return '$_temp0';
  }

  @override
  String mistakeCategory(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'miqat': 'Miqat',
      'ihram': 'Ihram',
      'talbiyah': 'Talbiyah',
      'tawaf': 'Tawaf',
      'sai': 'Sa’i',
      'arafah': 'Arafah',
      'muzdalifah': 'Muzdalifah',
      'mina': 'Mina',
      'jamarat': 'Jamarat',
      'hair': 'Hair',
      'other': 'Other',
    });
    return '$_temp0';
  }

  @override
  String riteName(String rite) {
    String _temp0 = intl.Intl.selectLogic(rite, {
      'umrah': 'Umrah',
      'tamattu': 'Tamattu’',
      'qiran': 'Qiran',
      'ifrad': 'Ifrad',
      'other': 'Hajj',
    });
    return '$_temp0';
  }

  @override
  String mistakeAppliesTo(String rites) {
    return 'Applies to: $rites';
  }

  @override
  String get mistakeWhy => 'Why';

  @override
  String get mistakesIntro =>
      'A recognised scholarly opinion is not counted as a mistake just because another opinion differs.';

  @override
  String get topicUnavailable => 'This topic is not available.';

  @override
  String topicEvidenceHeader(int count) {
    return 'Evidence ($count)';
  }

  @override
  String duaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count duas',
      one: '1 dua',
      zero: 'No duas yet',
    );
    return '$_temp0';
  }

  @override
  String duaKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'ritual': 'Linked to this rite by its evidence',
      'general': 'General supplication, any time',
      'other': 'Supplication',
    });
    return '$_temp0';
  }

  @override
  String get duaGeneralNote =>
      'This is a general authentic supplication. It is not a required part of any rite.';

  @override
  String get duaContextLabel => 'When it is said';

  @override
  String get duaCopy => 'Copy Arabic text';

  @override
  String get duaCopied => 'Arabic text copied';

  @override
  String get bookmarkAdd => 'Save';

  @override
  String get bookmarkRemove => 'Remove from saved';

  @override
  String get bookmarkSavedNote => 'Saved';

  @override
  String get bookmarkRemovedNote => 'Removed from saved';

  @override
  String get duaRelatedSteps => 'Related Hajj and Umrah steps';

  @override
  String get duaPrevious => 'Previous dua';

  @override
  String get duaNext => 'Next dua';

  @override
  String get audioNotAvailable =>
      'No recording yet. A recording is added only after a licensed reciter’s audio has been checked against this text.';

  @override
  String get audioError => 'This recording could not be played.';

  @override
  String get audioRestart => 'Restart';

  @override
  String get audioRepeat => 'Repeat';

  @override
  String audioReciter(String name) {
    return 'Reciter: $name';
  }

  @override
  String get audioLoading => 'Loading recording…';

  @override
  String get bookmarksFilterEmpty => 'Nothing saved in this filter yet.';

  @override
  String get guidedActiveTitle => 'Your guide';

  @override
  String get guidedContinue => 'Continue guide';

  @override
  String get guidedResume => 'Resume guide';

  @override
  String get guidedPausedNote => 'Paused';

  @override
  String get guidedFinishedNote => 'Finished';

  @override
  String guidedProgress(int done, int total) {
    return '$done of $total steps marked as completed';
  }

  @override
  String guidedStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps',
      one: '1 step',
    );
    return '$_temp0';
  }

  @override
  String get guidedReset => 'Reset guide';

  @override
  String get guidedResetTitle => 'Reset this guide?';

  @override
  String guidedResetBody(String ritual) {
    return 'The steps you marked for $ritual will be removed. This cannot be undone.';
  }

  @override
  String get guidedResetConfirm => 'Reset';

  @override
  String get guidedChangeTitle => 'Change the ritual?';

  @override
  String guidedChangeBody(String current, String next) {
    return 'Your $current guide will be paused and kept. You can return to it at any time. Start $next?';
  }

  @override
  String get guidedChangeConfirm => 'Switch';

  @override
  String guidedReviewIntro(String ritual) {
    return 'These are the steps of $ritual, in order. You can open any step, go back, and mark steps yourself. Some steps may be done in another order or at another time; the step says when.';
  }

  @override
  String get guidedStart => 'Start guide';

  @override
  String get guidedMarkComplete => 'Mark as completed';

  @override
  String get guidedCompleted => 'Completed';

  @override
  String get guidedUndoHint => 'Tap again to undo';

  @override
  String get guidedSteps => 'All steps';

  @override
  String get guidedMenu => 'Guide options';

  @override
  String get guidedPause => 'Pause guide';

  @override
  String get guidedExit => 'Exit guide';

  @override
  String get guidedDetails => 'Full explanation';

  @override
  String get guidedEvidence => 'Evidence and ruling';

  @override
  String get guidedOpenLearning => 'Read in learning mode';

  @override
  String get guidedFinish => 'Finish guide';

  @override
  String get guidedCompleteTitle => 'End of the guide';

  @override
  String guidedCompleteBody(String ritual) {
    return 'You have reached the end of the $ritual guide. The app only records the steps you marked. It cannot tell whether your Hajj or Umrah is valid or accepted. If you are unsure about any step, ask a qualified scholar.';
  }

  @override
  String get guidedNotMarked => 'Steps not marked as completed';

  @override
  String get guidedAllMarked => 'All steps are marked as completed.';

  @override
  String get guidedBackHome => 'Back to Home';

  @override
  String get guidedMarkingNote =>
      'Marking steps helps you keep track. It does not confirm that your rites are valid.';

  @override
  String get guidedInGuide => 'Continue in guided mode';

  @override
  String get guidedNoContent =>
      'This guide is not available in this version yet.';

  @override
  String get learningContinue => 'Continue reading';

  @override
  String get learningNoCompletion =>
      'Reading a step does not mark it as completed. Use guided mode while performing the rites.';

  @override
  String get guidedPrevShort => 'Back';

  @override
  String get guidedNextShort => 'Next';

  @override
  String guidedTypeSummary(String summary, int count) {
    return '$summary · $count steps';
  }

  @override
  String get counterPractice => 'Practice — not saved';

  @override
  String get counterPracticeOpen => 'Practise with the counter';

  @override
  String get counterPracticeNote =>
      'This is practice. The count is not saved and does not affect your real counts or your guide.';

  @override
  String get counterChange => 'Change';

  @override
  String get counterChooseTitle => 'Choose what to count';

  @override
  String get counterChooseIntro =>
      'Each count belongs to its own step and never changes another.';

  @override
  String get counterChooseEmpty =>
      'No steps with a counter are available in this version yet. You can use practice.';

  @override
  String get counterNotStarted => 'Not started';

  @override
  String get counterCompleteShort => 'Complete';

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
    return 'This count is unfinished ($count / $total). Continue from here, or start over.';
  }

  @override
  String get counterResetTitle => 'Start the count again?';

  @override
  String counterResetBody(int count, int total) {
    return 'The current count ($count / $total) will go back to 0.';
  }

  @override
  String get counterUndo => 'Undo';

  @override
  String get counterTawafInstruction =>
      'Tap + only after you finish a full circuit: from the Black Stone until you reach it again.';

  @override
  String get counterTawafStartEnd =>
      'Each circuit starts and ends at the Black Stone.';

  @override
  String get counterTawafDirection =>
      'The Kaaba stays on your left (anticlockwise).';

  @override
  String saiPlace(String place) {
    String _temp0 = intl.Intl.selectLogic(place, {
      'safa': 'Safa',
      'marwah': 'Marwah',
      'other': '-',
    });
    return '$_temp0';
  }

  @override
  String counterSaiInstruction(String place) {
    return 'Tap + when you reach $place.';
  }

  @override
  String counterSaiPassage(int number, String from, String to) {
    return 'Passage $number: $from → $to';
  }

  @override
  String counterSaiAt(String place) {
    return 'You are now at $place';
  }

  @override
  String get counterSaiOneWay =>
      'Each passage is one way: Safa → Marwah is one passage, Marwah → Safa is another.';

  @override
  String get counterSaiStart => 'Sa\'i starts at Safa.';

  @override
  String passagesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passages left',
      one: '1 passage left',
      zero: 'No passages left',
    );
    return '$_temp0';
  }

  @override
  String get counterIncreaseSai => 'Add one passage';

  @override
  String get counterDecreaseSai => 'Remove one passage';

  @override
  String get counterTawafDone => 'All seven circuits are counted.';

  @override
  String get counterSaiDone =>
      'All seven passages are counted. You finished at Marwah.';

  @override
  String get counterNoValidity =>
      'The counter only helps you count. It does not confirm that the rite is valid or accepted.';

  @override
  String get counterIgnoredTap =>
      'A quick second tap was ignored so nothing is counted twice.';

  @override
  String get counterUnsure => 'Unsure of the count?';

  @override
  String get counterBackToGuide => 'Back to the guide';

  @override
  String get counterStepMarked =>
      'This step is marked as completed in your guide.';

  @override
  String get counterMarkHint =>
      'Reaching 7 does not mark the step. You decide.';

  @override
  String get counterFeedback => 'Tap feedback';

  @override
  String get counterVibrate => 'Vibration';

  @override
  String get counterSound => 'Sound';

  @override
  String get counterSoundHint => 'Off by default.';

  @override
  String get counterOpen => 'Open the counter';

  @override
  String get screenSaiCounterShort => 'Sa\'i';

  @override
  String get screenTawafCounterShort => 'Tawaf';

  @override
  String get progressEmpty =>
      'You are not following a guide yet. Start one in Guided Mode and your progress will appear here.';

  @override
  String get progressStartGuide => 'Open Guided Mode';

  @override
  String get progressCurrentTitle => 'Current guide';

  @override
  String get progressStatusActive => 'In progress';

  @override
  String get progressStatusPaused => 'Paused';

  @override
  String get progressStatusFinished => 'Finished';

  @override
  String progressStepsLine(int done, int total) {
    return '$done of $total steps marked';
  }

  @override
  String get progressCompletedLabel => 'Marked';

  @override
  String get progressRemainingLabel => 'Remaining';

  @override
  String progressCurrentStep(String step) {
    return 'Current step: $step';
  }

  @override
  String get progressManageSteps => 'Mark steps';

  @override
  String get progressReset => 'Reset progress';

  @override
  String get progressResetTitle => 'Delete this progress?';

  @override
  String progressResetBody(String ritual) {
    return 'This $ritual session and the steps you marked will be deleted. Tawaf and Sa\'i counts and other history are kept. This cannot be undone.';
  }

  @override
  String get progressResetConfirm => 'Delete';

  @override
  String get progressNoValidity =>
      'Progress only shows what you marked in this app. Even 100% does not prove that your Hajj or Umrah is valid or accepted.';

  @override
  String get progressOtherOpen => 'Other open guides';

  @override
  String get progressCountersTitle => 'Tawaf and Sa\'i counts';

  @override
  String get progressCountersNote =>
      'Each count is separate. 7/7 does not mark the step.';

  @override
  String get progressLearningTitle => 'Learning';

  @override
  String get progressLearningNote =>
      'Learning is reading and study only. It never counts as performing the rites.';

  @override
  String get progressLearningEmpty => 'You have not opened any lessons yet.';

  @override
  String progressLearningCounts(int studied, int total, int viewed) {
    return '$studied / $total studied · $viewed viewed';
  }

  @override
  String progressLastStudied(String step) {
    return 'Last: $step';
  }

  @override
  String get progressHistoryTitle => 'Finished rituals';

  @override
  String get progressHistoryEmpty => 'No finished guides yet.';

  @override
  String progressFinishedOn(String date) {
    return 'Finished $date';
  }

  @override
  String progressCountersKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count counts kept',
      one: '1 count kept',
    );
    return '$_temp0';
  }

  @override
  String get progressDelete => 'Delete';

  @override
  String get progressDeleteTitle => 'Delete this history entry?';

  @override
  String progressDeleteBody(String ritual) {
    return 'The finished $ritual session and what was marked in it will be deleted. This cannot be undone.';
  }

  @override
  String get progressReadOnly =>
      'This data was saved by a newer version of the app. It is shown, but changes are not saved so it is not lost.';

  @override
  String get progressStepsTitle => 'Mark steps';

  @override
  String get progressStepsIntro =>
      'Mark a step when you finish it, or unmark it. Sunnah or conditional steps can be left out if you are not doing them.';

  @override
  String get progressNeedOptional =>
      'Sunnah or permissible (draft) · not required';

  @override
  String get progressNeedConditional =>
      'Conditional · counted only if it applies to you';

  @override
  String get progressExcluded => 'Not doing';

  @override
  String get progressExclude => 'Not doing this';

  @override
  String get progressInclude => 'Include again';

  @override
  String get progressCurrentMarker => 'You are here';

  @override
  String get learningMarkStudied => 'Mark as studied';

  @override
  String get learningStudied => 'Studied · undo';

  @override
  String get checklistLoadError =>
      'The checklist could not be opened. Please restart the app.';

  @override
  String checklistDoneLine(int done, int total) {
    return '$done of $total ready';
  }

  @override
  String checklistRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items left',
      one: '1 item left',
      zero: 'Nothing left',
    );
    return '$_temp0';
  }

  @override
  String get checklistOfficialNote =>
      'Travel, visa and vaccination requirements change. Verify the current official requirements before you travel. This list is not a set of permanent rules.';

  @override
  String get checklistPracticalNote =>
      'This list is practical advice, not religious obligations. For the rules of Ihram and the rites, see the guide.';

  @override
  String get checklistIhramLink => 'What is not allowed in Ihram';

  @override
  String get checklistFilterAll => 'All';

  @override
  String get checklistHideDone => 'Hide completed items';

  @override
  String get checklistCategoryDone => 'Nothing to show in this category.';

  @override
  String get checklistItemDone => 'Done';

  @override
  String get checklistKindOfficial => 'Check official requirements';

  @override
  String get checklistKindIhram => 'Related to Ihram · see the guide';

  @override
  String get checklistKindCustom => 'Added by you';

  @override
  String get checklistItemActions => 'Edit or delete';

  @override
  String get checklistAdd => 'Add an item';

  @override
  String get checklistEdit => 'Edit';

  @override
  String get checklistEditTitle => 'Edit item';

  @override
  String get checklistDelete => 'Delete';

  @override
  String get checklistDeleteTitle => 'Delete this item?';

  @override
  String checklistDeleteBody(String item) {
    return '“$item” will be removed from the list.';
  }

  @override
  String get checklistItemLabel => 'Item';

  @override
  String get checklistCategoryLabel => 'Category';

  @override
  String get checklistSave => 'Save';

  @override
  String get checklistReset => 'Reset the checklist';

  @override
  String get checklistResetTitle => 'Reset the checklist?';

  @override
  String get checklistResetBody =>
      'Every tick will be cleared. Items you added stay.';

  @override
  String get checklistResetConfirm => 'Reset';

  @override
  String get progressRingLabel => 'Progress';

  @override
  String get checklistRingLabel => 'Ready';

  @override
  String get searchSuggestionTerms =>
      'Tawaf, Sa\'i, Ihram, Arafah, Talbiyah, Menstruation, Miqat, Farewell Tawaf';

  @override
  String get searchRecent => 'Recent searches';

  @override
  String get searchClearHistory => 'Clear history';

  @override
  String get searchClearHistoryTitle => 'Clear search history?';

  @override
  String get searchClearHistoryBody =>
      'Your recent searches will be removed from this device.';

  @override
  String get searchClearHistoryConfirm => 'Clear';

  @override
  String searchRemoveRecent(String query) {
    return 'Remove “$query”';
  }

  @override
  String searchKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'guide': 'Guide',
      'step': 'Step',
      'ruling': 'Ruling',
      'dua': 'Dua',
      'evidence': 'Evidence',
      'topic': 'Topic',
      'mistake': 'Common mistake',
      'page': 'Page',
      'other': 'Page',
    });
    return '$_temp0';
  }

  @override
  String get searchMatchInText =>
      'Found in the text of the verse, hadith or dua';

  @override
  String searchResultLabel(String kind, String title) {
    return '$kind: $title';
  }

  @override
  String bookmarksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saved items',
      one: '1 saved item',
      zero: 'Nothing saved',
    );
    return '$_temp0';
  }

  @override
  String get bookmarksSearchHint => 'Search saved items…';

  @override
  String bookmarksSort(String sort) {
    String _temp0 = intl.Intl.selectLogic(sort, {
      'recent': 'Recently saved',
      'title': 'Title',
      'other': 'Recently saved',
    });
    return '$_temp0';
  }

  @override
  String get bookmarksSortLabel => 'Sort by';

  @override
  String get bookmarksClearAll => 'Clear all';

  @override
  String get bookmarksClearTitle => 'Remove all saved items?';

  @override
  String bookmarksClearBody(int count) {
    return '$count items will be removed from Saved. The content itself is not affected.';
  }

  @override
  String bookmarksUnavailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count saved items are not available: they were changed or are not approved for this version.',
      one: '1 saved item is not available: it was changed or is not approved for this version.',
    );
    return '$_temp0';
  }

  @override
  String get bookmarksRemoveUnavailable => 'Remove';

  @override
  String get bookmarksNoMatch => 'No saved item matches.';

  @override
  String get contentUnavailableTitle => 'This content is not available';

  @override
  String get contentUnavailableBody =>
      'It may have been changed or is not approved for this version. If you saved it, you can remove it from Saved.';

  @override
  String get mistakeDetailTitle => 'Common mistake';

  @override
  String get relatedStepsTitle => 'Related steps';

  @override
  String get rulingBookmarkLabel => 'Save this ruling';

  @override
  String get rulingBookmarkRemove => 'Remove this ruling from Saved';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsThemeTitle => 'Theme';

  @override
  String textSizeOption(String size) {
    String _temp0 = intl.Intl.selectLogic(size, {
      'small': 'Small',
      'normal': 'Default',
      'large': 'Large',
      'extraLarge': 'Extra large',
      'other': 'Default',
    });
    return '$_temp0';
  }

  @override
  String get textSizeHint =>
      'Your phone\'s text size is kept; this is added to it.';

  @override
  String get textSizePreviewTitle => 'Preview';

  @override
  String get textSizePreviewBody => 'This text shows the size you chose.';

  @override
  String get textSizePreviewArabic => 'هَذَا نَصٌّ عَرَبِيٌّ لِلتَّجْرِبَةِ';

  @override
  String get audioDefaultSpeed => 'Playback speed';

  @override
  String audioSpeedValue(String speed) {
    return '$speed×';
  }

  @override
  String get audioRepeatSetting => 'Repeat playback';

  @override
  String get audioRepeatHint => 'A dua repeats until you stop it.';

  @override
  String get audioVolumeSetting => 'Volume';

  @override
  String get audioVolumeHint => 'Relative to your phone\'s volume.';

  @override
  String audioVolumeValue(int percent) {
    return '$percent%';
  }

  @override
  String get audioNeverAutoplay =>
      'Audio never starts by itself. Tap Play to listen.';

  @override
  String get counterSoundSetting => 'Counter sound';

  @override
  String get counterSoundSettingHint =>
      'A short click on each count. Off by default.';

  @override
  String get counterVibrateSetting => 'Counter vibration';

  @override
  String get counterVibrateSettingHint => 'A short vibration on each count.';

  @override
  String get settingsAccessibility => 'Accessibility';

  @override
  String get a11yLargeText => 'Larger text';

  @override
  String get a11yLargeTextHint => 'Makes all text in the app larger.';

  @override
  String get a11yHighContrast => 'High contrast';

  @override
  String get a11yHighContrastHint => 'Stronger text, borders and buttons.';

  @override
  String get a11yReduceMotion => 'Reduce motion';

  @override
  String get a11yReduceMotionHint =>
      'Turns off page transitions and other non-essential motion.';

  @override
  String get a11ySystemMotionOn =>
      'Your phone asks for reduced motion, and the app follows it.';

  @override
  String get a11yReadable => 'Enhanced readability';

  @override
  String get a11yReadableHint => 'More space between lines and darker text.';

  @override
  String get settingsData => 'Data management';

  @override
  String get dataContentKept =>
      'These actions remove only your own data. The religious content in the app is never removed.';

  @override
  String dataAction(String action) {
    String _temp0 = intl.Intl.selectLogic(action, {
      'search': 'Clear search history',
      'bookmarks': 'Clear bookmarks',
      'checklist': 'Reset travel checklist',
      'learning': 'Reset learning progress',
      'ritual': 'Reset ritual progress',
      'preferences': 'Restore default settings',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String dataActionBody(String action) {
    String _temp0 = intl.Intl.selectLogic(action, {
      'search': 'Your recent searches will be removed from this device.',
      'bookmarks': 'Everything you saved will be removed from the list. The content itself is not affected.',
      'checklist': 'All ticks on the travel checklist will be cleared. Items you added stay.',
      'learning':
          'The steps you read or studied in Learning Mode will be cleared.',
      'ritual': 'Step-by-step guide sessions (open and finished) and the Tawaf and Sa\'i counters will be deleted.',
      'preferences': 'Appearance, text size, accessibility, audio and counter feedback go back to their defaults. Your language, saved items and progress stay.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get dataCannotUndo => 'This cannot be undone.';

  @override
  String dataConfirm(String action) {
    String _temp0 = intl.Intl.selectLogic(action, {
      'preferences': 'Restore',
      'other': 'Clear',
    });
    return '$_temp0';
  }

  @override
  String get dataDone => 'Done.';

  @override
  String get settingsAboutSection => 'About';

  @override
  String aboutAppVersion(String version) {
    return 'App version: $version';
  }

  @override
  String get aboutAppBody =>
      'An offline, step-by-step guide to Hajj and Umrah, with duas, evidence and rulings, in Somali, English and Arabic.';

  @override
  String get aboutSources => 'Religious sources';

  @override
  String get aboutVerification => 'Content verification';

  @override
  String get aboutAcknowledgments => 'Audio, illustrations and fonts';

  @override
  String get aboutLicenses => 'Open-source licences';

  @override
  String get sourcesIntro =>
      'These are the sources the app\'s content refers to, as recorded in the app\'s data. Each shows its review status.';

  @override
  String get sourcesEmpty =>
      'No sources can be shown. Sources are not yet approved and are hidden in this build.';

  @override
  String get verifyStatusTitle => 'Current status';

  @override
  String get verifyStatusBody =>
      'The religious content in this app is still a draft. It has not been checked or approved by a qualified scholarly board. Every record that is not approved is marked “Draft — not verified” and is not shown in the public release until it is approved.';

  @override
  String verifyApprovedCount(int approved, int total) {
    return 'Approved: $approved of $total';
  }

  @override
  String verifyReviewerCount(int count) {
    return 'Reviewers recorded: $count';
  }

  @override
  String get verifyProcessTitle => 'How content is approved';

  @override
  String get verifyProcessBody =>
      'Each record needs review and approval by qualified reviewers, recorded in the app\'s data. The app never approves content itself and never claims an approval that has not happened.';

  @override
  String get ackIllustrationsTitle => 'Educational illustrations';

  @override
  String ackIllustrationsCount(int count) {
    return '$count illustrations';
  }

  @override
  String get ackAudioTitle => 'Dua recordings';

  @override
  String get ackAudioNone =>
      'No dua recordings are included yet. When recordings are added, the reciter and licence will be listed here.';

  @override
  String ackAudioCount(int count) {
    return '$count recordings';
  }

  @override
  String get ackFontsTitle => 'Fonts';

  @override
  String get ackFontsBody =>
      'IBM Plex Sans Arabic and Amiri, under the SIL Open Font License 1.1.';

  @override
  String get privacyIntro =>
      'This policy explains how the app handles data. It describes how the app is actually built.';

  @override
  String get privacyNoAdsTitle => 'No advertising';

  @override
  String get privacyNoAdsBody =>
      'The app shows no ads and shares no data with advertisers.';

  @override
  String get privacyNoLocationTitle => 'No location tracking';

  @override
  String get privacyNoLocationBody =>
      'The app does not use GPS or ask for your location.';

  @override
  String get privacyStoredTitle => 'What is stored on this device';

  @override
  String get privacyStoredBody =>
      'Your language and settings, saved items, recent searches, travel checklist, learning and guide progress, and Tawaf and Sa\'i counters. The app itself never sends this data anywhere; your phone\'s backup, if you turned it on, may copy it.';

  @override
  String get privacyDeleteTitle => 'How to delete your data';

  @override
  String get privacyDeleteBody =>
      'Settings → Data management, or uninstall the app.';

  @override
  String get privacyChangesTitle => 'Changes';

  @override
  String get privacyChangesBody =>
      'If the app ever starts using the internet or new data, this policy will be updated first.';

  @override
  String get settingsOn => 'On';

  @override
  String get settingsOff => 'Off';

  @override
  String get placesTitle => 'Places to Visit';

  @override
  String get placesCityMakkah => 'Makkah';

  @override
  String get placesCityMadinah => 'Madinah';

  @override
  String placesCityCount(String count) {
    return '$count places';
  }

  @override
  String get placesCitiesSection => 'Cities';

  @override
  String get placesToolsSection => 'Maps and tools';

  @override
  String get placesCategoriesTitle => 'Categories';

  @override
  String get placesAll => 'All Places';

  @override
  String get placesCatMosque => 'Mosques';

  @override
  String get placesCatHistorical => 'Historical Places';

  @override
  String get placesCatRitual => 'Hajj Ritual Locations';

  @override
  String get placesCatMiqat => 'Miqat Locations';

  @override
  String get placesCatCemetery => 'Cemeteries';

  @override
  String get placesCatServices => 'Essential Services';

  @override
  String get placesNearby => 'Nearby Places';

  @override
  String get placesSaved => 'Saved Places';

  @override
  String get placesVisited => 'Visited Places';

  @override
  String get placesPlan => 'My list to visit';

  @override
  String get placesSearchHint => 'Search a place';

  @override
  String get placesSearchTitle => 'Search places';

  @override
  String get placesNoResults => 'No places found.';

  @override
  String get placesListView => 'List';

  @override
  String get placesMapView => 'Map';

  @override
  String get placesViewDetails => 'Details';

  @override
  String get placesDirections => 'Directions';

  @override
  String get placesSave => 'Save';

  @override
  String get placesUnsave => 'Saved';

  @override
  String get placesViewOnMap => 'View on map';

  @override
  String get placesShare => 'Copy location';

  @override
  String get placesShareCopied => 'Location copied. You can paste it to share.';

  @override
  String get placesAddPlan => 'Add to my list';

  @override
  String get placesRemovePlan => 'Remove from my list';

  @override
  String get placesMarkVisited => 'Mark as visited';

  @override
  String get placesUnmarkVisited => 'Visited ✓';

  @override
  String get placesVisitNote =>
      'Visiting does not affect your Hajj or Umrah progress.';

  @override
  String get placesEmptySaved => 'No saved places yet.';

  @override
  String get placesEmptyVisited => 'No places marked as visited yet.';

  @override
  String get placesSectionLocation => 'Location';

  @override
  String get placesSectionHistory => 'History';

  @override
  String get placesSectionSignificance => 'Significance';

  @override
  String get placesSectionGuidance => 'Guidance';

  @override
  String get placesSectionReferences => 'References';

  @override
  String get placesSectionAccess => 'Accessibility';

  @override
  String get placesSectionPhoto => 'Photo';

  @override
  String get placesGuidanceSunnah => 'What the Sunnah establishes';

  @override
  String get placesGuidanceEtiquette => 'Etiquette';

  @override
  String get placesGuidanceMistake => 'Mistakes and misconceptions';

  @override
  String get placesGuidanceSafety => 'Safety';

  @override
  String get placesNoSpecialWorship =>
      'No authentic evidence establishes a special virtue or act of worship for visiting this place.';

  @override
  String get placesNotRequired => 'Visiting is not required for Hajj or Umrah.';

  @override
  String get placesClassRitual => 'Hajj or Umrah ritual location';

  @override
  String get placesClassSunnah => 'Visit established in the Sunnah';

  @override
  String get placesClassHistorical => 'Historical place, no prescribed worship';

  @override
  String get placesClassService => 'Service location';

  @override
  String placesCoordinates(String coords) {
    return 'Coordinates: $coords';
  }

  @override
  String get placesCoordSource => 'Location source: OpenStreetMap (ODbL)';

  @override
  String placesPhotoCredit(String author, String license) {
    return 'Photo: $author · $license · Wikimedia Commons';
  }

  @override
  String get placesNoPhoto => 'No licensed photo available';

  @override
  String placesDistance(String distance) {
    return '$distance · straight line';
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
      'Distances are straight lines, not walking routes. The real path can be longer.';

  @override
  String placesReferenceQuran(String ref) {
    return 'Quran $ref';
  }

  @override
  String placesReferenceHadith(String collection, String number) {
    return '$collection, no. $number (to be verified)';
  }

  @override
  String placesCollectionName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'bukhari': 'Sahih al-Bukhari',
      'muslim': 'Sahih Muslim',
      'tirmidhi': 'Sunan al-Tirmidhi',
      'abu_dawud': 'Sunan Abi Dawud',
      'ibn_majah': 'Sunan Ibn Majah',
      'other': '$name',
    });
    return '$_temp0';
  }

  @override
  String placesBookName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'ibn_saad': 'Ibn Saad, al-Tabaqat al-Kubra (to be verified)',
      'ibn_hisham': 'Ibn Hisham, al-Sirah al-Nabawiyyah (to be verified)',
      'other': '$name',
    });
    return '$_temp0';
  }

  @override
  String placesLastVerified(String date) {
    return 'Location data: $date';
  }

  @override
  String get mapTitle => 'Offline maps';

  @override
  String mapAreaName(String area) {
    String _temp0 = intl.Intl.selectLogic(area, {
      'makkah': 'Makkah',
      'mina': 'Mina',
      'muzdalifah': 'Muzdalifah',
      'arafat': 'Arafat',
      'madinah': 'Madinah',
      'other': '$area',
    });
    return '$_temp0';
  }

  @override
  String get mapZoomIn => 'Zoom in';

  @override
  String get mapZoomOut => 'Zoom out';

  @override
  String get mapMyLocation => 'Centre on my location';

  @override
  String mapAttribution(String date) {
    return '© OpenStreetMap contributors (ODbL) · data $date';
  }

  @override
  String get mapOfflineWarning =>
      'The map does not show temporary closures, Hajj crowd-control arrangements or restricted areas. Follow official instructions.';

  @override
  String get mapOutsideArea => 'Your location is outside this map.';

  @override
  String get mapShowServices => 'Services';

  @override
  String serviceType(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'hospital': 'Hospital',
      'clinic': 'Clinic',
      'pharmacy': 'Pharmacy',
      'wudu': 'Wudu area',
      'restroom': 'Restroom',
      'zamzam': 'Zamzam water',
      'bus': 'Bus stop',
      'transport': 'Transport station',
      'emergency': 'Emergency services',
      'other': 'Service',
    });
    return '$_temp0';
  }

  @override
  String get servicesAll => 'All services';

  @override
  String servicesLastVerified(String date) {
    return 'OpenStreetMap data of $date. Not checked on site; we do not claim that a facility is open now.';
  }

  @override
  String get servicesNearestFirst => 'Nearest first';

  @override
  String servicesUnnamed(String type) {
    return '$type (unnamed)';
  }

  @override
  String servicesGender(String gender) {
    String _temp0 = intl.Intl.selectLogic(gender, {
      'men': 'Men',
      'women': 'Women',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String servicesShowing(String shown, String total) {
    return '$shown of $total';
  }

  @override
  String get servicesShowMore => 'Show more';

  @override
  String get locationTitle => 'Location and GPS';

  @override
  String get locationStatusOff => 'The phone\'s location (GPS) is off.';

  @override
  String get locationStatusDenied => 'Location permission is not granted.';

  @override
  String get locationStatusDeniedForever =>
      'Location permission is blocked; change it in the phone settings.';

  @override
  String get locationStatusWaiting => 'Waiting for a GPS signal…';

  @override
  String locationStatusReady(String accuracy) {
    return 'Location found (accurate to ±$accuracy m).';
  }

  @override
  String get locationStatusUnsupported =>
      'This device cannot provide a location.';

  @override
  String get locationStatusStale =>
      'The last location is old; waiting for a new one.';

  @override
  String get locationAccuracyLow =>
      'Accuracy is low; distances are approximate.';

  @override
  String get locationAllow => 'Allow location';

  @override
  String get locationOpenSettings => 'Open settings';

  @override
  String get locationTurnOn => 'Turn on GPS';

  @override
  String get locationPrivacy =>
      'Your location is used on the phone only; it is never sent anywhere or stored.';

  @override
  String get locationBrowseWithout =>
      'You can still browse all places and maps without your location.';

  @override
  String get locationOffline => 'GPS does not need the internet.';

  @override
  String get directionsTitle => 'Direction and distance';

  @override
  String directionsBearing(String degrees, String point) {
    return '$degrees° from north · $point';
  }

  @override
  String compassPoint(String point) {
    String _temp0 = intl.Intl.selectLogic(point, {
      'n': 'North',
      'ne': 'North-east',
      'e': 'East',
      'se': 'South-east',
      's': 'South',
      'sw': 'South-west',
      'w': 'West',
      'nw': 'North-west',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get directionsArrowNote =>
      'The arrow shows the direction from true north, not from where the phone points.';

  @override
  String get directionsNoRoute =>
      'No verified walking route is available. This is not a route: it is the direction and straight-line distance.';

  @override
  String directionsTo(String name) {
    return 'To: $name';
  }

  @override
  String get directionsFrom => 'From: your current location';

  @override
  String get directionsNear => 'You are close to the place.';

  @override
  String get directionsNeedLocation =>
      'Your location is needed to show the direction.';

  @override
  String get hotelTitle => 'Find My Hotel';

  @override
  String get hotelSaveTitle => 'Save hotel location';

  @override
  String get hotelNone => 'No hotel saved yet.';

  @override
  String get hotelAdd => 'Save my hotel';

  @override
  String get hotelEdit => 'Edit';

  @override
  String get hotelName => 'Hotel name';

  @override
  String get hotelNote => 'Note (room, floor, gate)';

  @override
  String get hotelUseGps => 'Use my current location';

  @override
  String get hotelLat => 'Latitude';

  @override
  String get hotelLng => 'Longitude';

  @override
  String get hotelInvalidCoords => 'Enter valid coordinates.';

  @override
  String get hotelNameRequired => 'Enter the hotel name.';

  @override
  String get hotelRemove => 'Remove hotel';

  @override
  String get hotelRemoveConfirm => 'Remove the saved hotel?';

  @override
  String hotelGpsUsed(String accuracy) {
    return 'GPS location used (±$accuracy m).';
  }

  @override
  String get hotelLocalOnly =>
      'Hotel details are stored on this phone only and never sent anywhere.';

  @override
  String get hotelSaved => 'Hotel saved.';
}
