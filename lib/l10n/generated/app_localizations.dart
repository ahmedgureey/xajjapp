import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_so.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('so'),
  ];

  /// Full app name.
  ///
  /// In so, this message translates to:
  /// **'Hagaha Xajka iyo Cumrada'**
  String get appTitle;

  /// Shown on Phase 02 placeholder screens.
  ///
  /// In so, this message translates to:
  /// **'Shaashad ku meel gaar ah ({screenId}). Naqshadda kama dambaysta ah waxay iman doontaa weji dambe.'**
  String placeholderNotice(String screenId);

  /// Settings screen title.
  ///
  /// In so, this message translates to:
  /// **'Dejinta'**
  String get settingsTitle;

  /// Settings: language section.
  ///
  /// In so, this message translates to:
  /// **'Luqadda'**
  String get settingsLanguage;

  /// Settings: light/dark theme section.
  ///
  /// In so, this message translates to:
  /// **'Muuqaalka'**
  String get settingsTheme;

  /// Theme option: follow the phone setting.
  ///
  /// In so, this message translates to:
  /// **'Sida taleefanka'**
  String get themeSystem;

  /// Theme option: light.
  ///
  /// In so, this message translates to:
  /// **'Iftiin'**
  String get themeLight;

  /// Theme option: dark.
  ///
  /// In so, this message translates to:
  /// **'Mugdi'**
  String get themeDark;

  /// About screen: bundled content version.
  ///
  /// In so, this message translates to:
  /// **'Nooca nuxurka: {version}'**
  String aboutContentVersion(String version);

  /// Unknown route.
  ///
  /// In so, this message translates to:
  /// **'Boggan lama helin.'**
  String get pageNotFound;

  /// Bottom navigation: Home.
  ///
  /// In so, this message translates to:
  /// **'Hoyga'**
  String get navHome;

  /// Bottom navigation: Search.
  ///
  /// In so, this message translates to:
  /// **'Raadi'**
  String get navSearch;

  /// Bottom navigation: Bookmarks.
  ///
  /// In so, this message translates to:
  /// **'Kaydi'**
  String get navBookmarks;

  /// Bottom navigation: Settings.
  ///
  /// In so, this message translates to:
  /// **'Dejin'**
  String get navSettings;

  /// Back button tooltip.
  ///
  /// In so, this message translates to:
  /// **'Dib u noqo'**
  String get back;

  /// Progress header.
  ///
  /// In so, this message translates to:
  /// **'Horumarka: {done} / {total} ({percent}%)'**
  String progressLabel(int done, int total, int percent);

  /// Semantic label for a step number.
  ///
  /// In so, this message translates to:
  /// **'Tallaabada {number}'**
  String stepNumber(int number);

  /// Step status: completed.
  ///
  /// In so, this message translates to:
  /// **'La dhammeeyay'**
  String get stepDone;

  /// Step status: not completed.
  ///
  /// In so, this message translates to:
  /// **'Lama dhammayn'**
  String get stepNotDone;

  /// Instruction card title.
  ///
  /// In so, this message translates to:
  /// **'Sida loo sameeyo'**
  String get howToDoIt;

  /// Evidence card title.
  ///
  /// In so, this message translates to:
  /// **'Daliilka'**
  String get evidenceTitle;

  /// Comparison card: correct.
  ///
  /// In so, this message translates to:
  /// **'Habka saxda ah'**
  String get correctWay;

  /// Comparison card: wrong.
  ///
  /// In so, this message translates to:
  /// **'Habka khaldan'**
  String get wrongWay;

  /// Label on unreviewed placeholder content.
  ///
  /// In so, this message translates to:
  /// **'QABYO — LAMA HUBIN'**
  String get draftNotReviewed;

  /// Audio: play.
  ///
  /// In so, this message translates to:
  /// **'Daar'**
  String get audioPlay;

  /// Audio: pause.
  ///
  /// In so, this message translates to:
  /// **'Jooji'**
  String get audioPause;

  /// Audio: previous.
  ///
  /// In so, this message translates to:
  /// **'Kii hore'**
  String get audioPrevious;

  /// Audio: next.
  ///
  /// In so, this message translates to:
  /// **'Kan xiga'**
  String get audioNext;

  /// Audio: playback speed.
  ///
  /// In so, this message translates to:
  /// **'Xawaaraha {speed}'**
  String audioSpeed(String speed);

  /// Counter: increase.
  ///
  /// In so, this message translates to:
  /// **'Ku dar hal wareeg'**
  String get counterIncrease;

  /// Counter: decrease.
  ///
  /// In so, this message translates to:
  /// **'Ka jar hal wareeg'**
  String get counterDecrease;

  /// Counter: reset.
  ///
  /// In so, this message translates to:
  /// **'Dib u bilow'**
  String get counterReset;

  /// Counter semantic value.
  ///
  /// In so, this message translates to:
  /// **'{count} ka mid ah {total}'**
  String counterValue(int count, int total);

  /// Search field hint.
  ///
  /// In so, this message translates to:
  /// **'Raadi…'**
  String get searchHint;

  /// Search field clear button.
  ///
  /// In so, this message translates to:
  /// **'Tirtir'**
  String get clearSearch;

  /// Dialog: cancel.
  ///
  /// In so, this message translates to:
  /// **'Ka noqo'**
  String get dialogCancel;

  /// Dialog: confirm.
  ///
  /// In so, this message translates to:
  /// **'Haa'**
  String get dialogConfirm;

  /// Error state title.
  ///
  /// In so, this message translates to:
  /// **'Wax baa khaldamay'**
  String get errorTitle;

  /// Error state action.
  ///
  /// In so, this message translates to:
  /// **'Isku day mar kale'**
  String get retry;

  /// Empty state title.
  ///
  /// In so, this message translates to:
  /// **'Wax lama helin'**
  String get emptyTitle;

  /// Page dots semantic label.
  ///
  /// In so, this message translates to:
  /// **'Bogga {current} ee {total}'**
  String pageIndicator(int current, int total);

  /// Dev-only showcase title.
  ///
  /// In so, this message translates to:
  /// **'Nidaamka naqshadda (dev)'**
  String get designSystemTitle;

  /// Screen title: Home (S04).
  ///
  /// In so, this message translates to:
  /// **'Hoyga'**
  String get screenHome;

  /// Screen title: Guides hub (S05).
  ///
  /// In so, this message translates to:
  /// **'Hagaha'**
  String get screenGuides;

  /// Screen title: Umrah overview (S06).
  ///
  /// In so, this message translates to:
  /// **'Cumrada'**
  String get screenUmrah;

  /// Screen title: Hajj (S07 entry).
  ///
  /// In so, this message translates to:
  /// **'Xajka'**
  String get screenHajj;

  /// Screen title: Hajj types (S07).
  ///
  /// In so, this message translates to:
  /// **'Noocyada Xajka'**
  String get screenHajjTypes;

  /// Name of a Hajj type. Terminology pending religious and language review.
  ///
  /// In so, this message translates to:
  /// **'{type, select, tamattu{Xajka Tamattuc} qiran{Xajka Qiraan} ifrad{Xajka Ifraad} other{Xajka}}'**
  String hajjTypeTitle(String type);

  /// Screen title: Duas (S15).
  ///
  /// In so, this message translates to:
  /// **'Ducooyinka'**
  String get screenDuas;

  /// Screen title: Tools hub (S18).
  ///
  /// In so, this message translates to:
  /// **'Qalabka'**
  String get screenTools;

  /// Screen title: Tawaf counter (S19).
  ///
  /// In so, this message translates to:
  /// **'Tiriyaha Dawaafka'**
  String get screenTawafCounter;

  /// Screen title: Sa'i counter (S20).
  ///
  /// In so, this message translates to:
  /// **'Tiriyaha Saciga'**
  String get screenSaiCounter;

  /// Screen title: Travel checklist (S21).
  ///
  /// In so, this message translates to:
  /// **'Liiska diyaargarowga'**
  String get screenChecklist;

  /// Screen title: My progress (S22).
  ///
  /// In so, this message translates to:
  /// **'Horumarkayga'**
  String get screenProgress;

  /// Screen title: Search (S26).
  ///
  /// In so, this message translates to:
  /// **'Raadi'**
  String get screenSearch;

  /// Screen title: Saved items (S27b).
  ///
  /// In so, this message translates to:
  /// **'Waxa aan kaydiyey'**
  String get screenBookmarks;

  /// Screen title: Choose language (S02).
  ///
  /// In so, this message translates to:
  /// **'Dooro luqadda'**
  String get screenLanguage;

  /// Screen title: About (S30).
  ///
  /// In so, this message translates to:
  /// **'Ku saabsan'**
  String get screenAbout;

  /// Placeholder title for a step screen; id is a temporary content id.
  ///
  /// In so, this message translates to:
  /// **'Tallaabo: {id}'**
  String screenStep(String id);

  /// Placeholder title for a dua screen; id is a temporary content id.
  ///
  /// In so, this message translates to:
  /// **'Duco: {id}'**
  String screenDua(String id);

  /// Placeholder title for a reference screen.
  ///
  /// In so, this message translates to:
  /// **'Tixraac: {id}'**
  String screenReference(String id);

  /// Placeholder title for a topic screen.
  ///
  /// In so, this message translates to:
  /// **'Mawduuc: {id}'**
  String screenTopic(String id);

  /// Placeholder title for a guided session screen.
  ///
  /// In so, this message translates to:
  /// **'Hagid tallaabo-tallaabo: {id}'**
  String screenGuidedSession(String id);

  /// Placeholder link to the onboarding language screen.
  ///
  /// In so, this message translates to:
  /// **'Bilowga: luqadda'**
  String get linkOnboardingLanguage;

  /// Placeholder link to a sample step.
  ///
  /// In so, this message translates to:
  /// **'Tallaabo (tusaale)'**
  String get sampleStep;

  /// Placeholder link to a sample dua.
  ///
  /// In so, this message translates to:
  /// **'Duco (tusaale)'**
  String get sampleDua;

  /// Placeholder link to a sample reference.
  ///
  /// In so, this message translates to:
  /// **'Tixraac (tusaale)'**
  String get sampleReference;

  /// Placeholder link to a sample topic.
  ///
  /// In so, this message translates to:
  /// **'Mawduuc (tusaale)'**
  String get sampleTopic;

  /// Placeholder link to a sample guided session.
  ///
  /// In so, this message translates to:
  /// **'Hagid (tusaale)'**
  String get sampleGuidedSession;

  /// About screen: content channel (dev, staging or prod).
  ///
  /// In so, this message translates to:
  /// **'Kanaalka nuxurka: {channel}'**
  String aboutContentChannel(String channel);

  /// Name of the Somali language in the current UI language.
  ///
  /// In so, this message translates to:
  /// **'Soomaali'**
  String get languageSomali;

  /// Name of the English language in the current UI language.
  ///
  /// In so, this message translates to:
  /// **'Ingiriisi'**
  String get languageEnglish;

  /// Name of the Arabic language in the current UI language.
  ///
  /// In so, this message translates to:
  /// **'Carabi'**
  String get languageArabic;

  /// Short help text above the language list.
  ///
  /// In so, this message translates to:
  /// **'Dooro luqadda aad rabto. Isla markiiba way is beddeshaa.'**
  String get languageSelectorHint;

  /// A percentage value.
  ///
  /// In so, this message translates to:
  /// **'{percent}%'**
  String percentValue(int percent);

  /// Screen reader label for a progress ring.
  ///
  /// In so, this message translates to:
  /// **'{label}: {percent}%, {done} ka mid ah {total}'**
  String progressRingSemantics(String label, int percent, int done, int total);

  /// Number of steps.
  ///
  /// In so, this message translates to:
  /// **'{count, plural, =0{Tallaabo ma jirto} =1{1 tallaabo} other{{count} tallaabo}}'**
  String stepCount(int count);

  /// Counter: rounds still to do (read by screen readers).
  ///
  /// In so, this message translates to:
  /// **'{count, plural, =0{Wareeg kale ma harin} =1{Hal wareeg ayaa haray} other{{count} wareeg ayaa haray}}'**
  String roundsLeft(int count);

  /// Home banner under "My progress".
  ///
  /// In so, this message translates to:
  /// **'Eeg tallaabooyinka aad dhammaysay'**
  String get homeProgressHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'so'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'so':
      return AppLocalizationsSo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
