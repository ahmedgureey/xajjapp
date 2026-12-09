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
  /// **'Ducooyinka & Adkaarta'**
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

  /// Badge on a feature that arrives in a later update.
  ///
  /// In so, this message translates to:
  /// **'Dhawaan'**
  String get comingSoon;

  /// Title on a screen whose feature is built in a later phase.
  ///
  /// In so, this message translates to:
  /// **'Qaybtan weli diyaar ma aha'**
  String get pendingFeatureTitle;

  /// Body on a screen whose feature is built in a later phase.
  ///
  /// In so, this message translates to:
  /// **'Waxaa lagu dari doonaa cusboonaysiin dambe. Waxa hadda halkan ka muuqda waa naqshad keliya.'**
  String get pendingFeatureBody;

  /// Title of the notice shown where religious content is not yet approved.
  ///
  /// In so, this message translates to:
  /// **'Nuxurka waa la sugayaa'**
  String get contentPendingTitle;

  /// Body of the notice shown where religious content is not yet approved.
  ///
  /// In so, this message translates to:
  /// **'Tilmaamaha iyo daliilada waxaa lagu dari doonaa kaddib marka ay culimadu hubiyaan. Halkan lagama soo bandhigin tilmaam diini ah.'**
  String get contentPendingBody;

  /// Marker on sample cards that only show the layout.
  ///
  /// In so, this message translates to:
  /// **'TUSAALE — MA AHA NUXUR LA ANSIXIYAY'**
  String get placeholderSampleLabel;

  /// Button that finishes onboarding and opens Home.
  ///
  /// In so, this message translates to:
  /// **'Sii wad'**
  String get onboardingContinue;

  /// Big Home card: Hajj.
  ///
  /// In so, this message translates to:
  /// **'Xaj'**
  String get homeCardHajj;

  /// Big Home card: Umrah.
  ///
  /// In so, this message translates to:
  /// **'Cumro'**
  String get homeCardUmrah;

  /// Subtitle of the Hajj card on Home.
  ///
  /// In so, this message translates to:
  /// **'Noocyada iyo tallaabooyinka'**
  String get homeCardHajjHint;

  /// Subtitle of the Umrah card on Home.
  ///
  /// In so, this message translates to:
  /// **'Tallaabooyinka Cumrada'**
  String get homeCardUmrahHint;

  /// Home card that resumes the last guide.
  ///
  /// In so, this message translates to:
  /// **'Sii wad barashada'**
  String get homeContinueTitle;

  /// Name of a guide, used on the Continue card.
  ///
  /// In so, this message translates to:
  /// **'{ritual, select, umrah{Cumrada} hajj{Xajka} hajj_tamattu{Xajka Tamattuc} hajj_qiran{Xajka Qiraan} hajj_ifrad{Xajka Ifraad} other{Hagaha}}'**
  String ritualName(String ritual);

  /// How many steps of a guide are done.
  ///
  /// In so, this message translates to:
  /// **'{count, plural, =0{Tallaabo lama dhammayn} =1{1 tallaabo ayaa la dhammeeyay} other{{count} tallaabo ayaa la dhammeeyay}}'**
  String stepsDone(int count);

  /// Home section with the two ways to use the guides.
  ///
  /// In so, this message translates to:
  /// **'Dooro habka'**
  String get homeModesTitle;

  /// Learning mode name.
  ///
  /// In so, this message translates to:
  /// **'Habka barashada'**
  String get modeLearning;

  /// Learning mode description.
  ///
  /// In so, this message translates to:
  /// **'Akhri tallaabooyinka iyo daliilada si aad u barato'**
  String get modeLearningHint;

  /// Guided mode name.
  ///
  /// In so, this message translates to:
  /// **'Habka gudashada'**
  String get modeGuided;

  /// Guided mode description.
  ///
  /// In so, this message translates to:
  /// **'Tallaabo-tallaabo ayaa laguu hagayaa inta aad gudanayso'**
  String get modeGuidedHint;

  /// Home section with shortcuts.
  ///
  /// In so, this message translates to:
  /// **'Gelitaan degdeg ah'**
  String get homeQuickTitle;

  /// Hajj screen title.
  ///
  /// In so, this message translates to:
  /// **'Hagaha Xajka'**
  String get hajjGuideTitle;

  /// Umrah screen title.
  ///
  /// In so, this message translates to:
  /// **'Hagaha Cumrada'**
  String get umrahGuideTitle;

  /// Arabic name of a Hajj type. Same in every language.
  ///
  /// In so, this message translates to:
  /// **'{type, select, tamattu{التمتّع} qiran{القِران} ifrad{الإفراد} other{الحج}}'**
  String hajjTypeArabic(String type);

  /// Section: overview.
  ///
  /// In so, this message translates to:
  /// **'Guudmar'**
  String get sectionOverview;

  /// Section: the steps of a rite.
  ///
  /// In so, this message translates to:
  /// **'Tallaabooyinka'**
  String get sectionSteps;

  /// Section: more guidance links.
  ///
  /// In so, this message translates to:
  /// **'Hagitaan dheeraad ah'**
  String get sectionMore;

  /// Guidance for men and women (screen and link).
  ///
  /// In so, this message translates to:
  /// **'Tilmaamaha ragga iyo dumarka'**
  String get guidanceMenWomen;

  /// Common mistakes (screen and link).
  ///
  /// In so, this message translates to:
  /// **'Khaladaadka caadiga ah'**
  String get commonMistakes;

  /// Special circumstances (screen and link).
  ///
  /// In so, this message translates to:
  /// **'Xaaladaha gaarka ah'**
  String get specialCircumstances;

  /// Evidence screen title for a rite.
  ///
  /// In so, this message translates to:
  /// **'{ritual, select, umrah{Daliilada Cumrada} hajj{Daliilada Xajka} other{Daliilada}}'**
  String evidenceFor(String ritual);

  /// Guidance group: men.
  ///
  /// In so, this message translates to:
  /// **'Ragga'**
  String get audienceMen;

  /// Guidance group: women.
  ///
  /// In so, this message translates to:
  /// **'Dumarka'**
  String get audienceWomen;

  /// Title of a known step. Unknown ids use "Tallaabo".
  ///
  /// In so, this message translates to:
  /// **'{step, select, umrah_prep{Diyaargarowga Cumrada} umrah_miqat{Miiqaatka} umrah_ihram{Ihraamka} umrah_talbiyah{Talbiyada} umrah_arrival{Imaanshaha Masjidka Xaramka} umrah_tawaf{Dawaafka} umrah_sai{Saciga} umrah_hair{Xiirashada ama gaabinta timaha} other{Tallaabo}}'**
  String stepTitle(String step);

  /// Overline on a step screen.
  ///
  /// In so, this message translates to:
  /// **'Tallaabada {number} ee {total}'**
  String stepOfTotal(int number, int total);

  /// Button: previous step.
  ///
  /// In so, this message translates to:
  /// **'Tallaabadii hore'**
  String get previousStep;

  /// Button: next step.
  ///
  /// In so, this message translates to:
  /// **'Tallaabada xigta'**
  String get nextStep;

  /// Placeholder text inside an illustration frame.
  ///
  /// In so, this message translates to:
  /// **'Sawirka waxbarashada waa la sugayaa'**
  String get illustrationPending;

  /// Screen-reader label of an empty illustration frame.
  ///
  /// In so, this message translates to:
  /// **'Meesha sawirka: {title}'**
  String illustrationPlaceholderLabel(String title);

  /// Shown where evidence will appear.
  ///
  /// In so, this message translates to:
  /// **'Daliilka (aayad ama xadiis) waxaa lagu dari doonaa marka la hubiyo isha iyo qoraalka.'**
  String get evidencePendingBody;

  /// Intro on the Guided mode screen (describes the app feature).
  ///
  /// In so, this message translates to:
  /// **'Raac Xajkaaga ama Cumradaada tallaabo tallaabo, internet la’aan. Adiga ayaa calaamadeeya tallaabo kasta markaad dhammeyso.'**
  String get guidedModeIntro;

  /// Guided mode: pick what to perform.
  ///
  /// In so, this message translates to:
  /// **'Maxaad gudanaysaa?'**
  String get guidedChooseRitual;

  /// Duas screen: list of categories.
  ///
  /// In so, this message translates to:
  /// **'Qaybaha'**
  String get duaCategoriesSection;

  /// Name of a dua category.
  ///
  /// In so, this message translates to:
  /// **'{category, select, travel{Safarka} miqat_ihram{Miiqaatka iyo ixraamka} talbiyah{Talbiyada} mosque{Gelitaanka masjidka} tawaf{Dawaafka} safa_marwah{Safa iyo Marwa} arafah{Carafo} muzdalifah{Muzdalifa} mina_jamarat{Minaa iyo Jamaraadka} general{Ducooyin guud} morning_evening{Adkaarta subaxa iyo fiidka} return_travel{Ka soo noqoshada safarka} other{Ducooyin} other{Ducooyin}}'**
  String duaCategory(String category);

  /// Title of a sample (layout-only) dua card.
  ///
  /// In so, this message translates to:
  /// **'Tusaale duco {number}'**
  String duaSampleTitle(int number);

  /// Section: Arabic text.
  ///
  /// In so, this message translates to:
  /// **'Qoraalka Carabiga'**
  String get arabicTextLabel;

  /// Shown where the Arabic dua text will appear.
  ///
  /// In so, this message translates to:
  /// **'Qoraalka Carabiga waxaa lagu dari doonaa kaddib hubinta.'**
  String get duaArabicPending;

  /// Section: translation.
  ///
  /// In so, this message translates to:
  /// **'Turjumaadda'**
  String get translationLabel;

  /// Shown where a translation will appear.
  ///
  /// In so, this message translates to:
  /// **'Turjumaadda waa la sugayaa.'**
  String get translationPending;

  /// Section: source reference.
  ///
  /// In so, this message translates to:
  /// **'Tixraaca'**
  String get referenceLabel;

  /// Shown where a source reference will appear.
  ///
  /// In so, this message translates to:
  /// **'Tixraaca waa la sugayaa.'**
  String get referencePending;

  /// Note under disabled audio controls.
  ///
  /// In so, this message translates to:
  /// **'Codka waxaa lagu dari doonaa cusboonaysiin dambe.'**
  String get audioPendingNote;

  /// Tooltip of the disabled bookmark button.
  ///
  /// In so, this message translates to:
  /// **'Kaydintu dhawaan ayay iman doontaa'**
  String get bookmarkComingSoon;

  /// Search filter chip.
  ///
  /// In so, this message translates to:
  /// **'{filter, select, all{Dhammaan} hajj{Xaj} umrah{Cumro} duas{Ducooyin} evidence{Daliillo} rulings{Axkaam} special{Xaaladaha gaarka ah} other{Dhammaan}}'**
  String searchFilter(String filter);

  /// Search screen before typing.
  ///
  /// In so, this message translates to:
  /// **'Maxaad raadinaysaa?'**
  String get searchStartTitle;

  /// Search screen before typing: what can be searched now.
  ///
  /// In so, this message translates to:
  /// **'Raadi tallaabooyinka, ducooyinka, daliilada, axkaamta iyo xaaladaha gaarka ah. Waxaad u qori kartaa Af-Soomaali, Ingiriisi ama Carabi.'**
  String get searchStartBody;

  /// Search: nothing matches.
  ///
  /// In so, this message translates to:
  /// **'Natiijo lama helin'**
  String get searchNoResultsTitle;

  /// Search: nothing matches the query.
  ///
  /// In so, this message translates to:
  /// **'Wax u dhigma “{query}” lama helin. Isku day eray kale, higaad kale ama shaandhayn kale.'**
  String searchNoResultsBody(String query);

  /// Number of search results.
  ///
  /// In so, this message translates to:
  /// **'{count, plural, =0{Natiijo ma jirto} =1{1 natiijo} other{{count} natiijo}}'**
  String searchResultsCount(int count);

  /// Search: main pages listed before typing.
  ///
  /// In so, this message translates to:
  /// **'Erayo la soo jeediyay'**
  String get searchSuggestions;

  /// Bookmarks filter chip.
  ///
  /// In so, this message translates to:
  /// **'{filter, select, all{Dhammaan} hajj{Xaj} umrah{Cumro} duas{Ducooyin} evidence{Daliillo} rulings{Axkaam} special{Xaaladaha gaarka ah} other{Dhammaan}}'**
  String bookmarkFilter(String filter);

  /// Bookmarks: nothing saved.
  ///
  /// In so, this message translates to:
  /// **'Weli wax ma kaydin'**
  String get bookmarksEmptyTitle;

  /// Bookmarks: what will appear here.
  ///
  /// In so, this message translates to:
  /// **'Tallaabooyinka, ducooyinka, daliilada iyo axkaamta aad kaydiso halkan ayay ka muuqan doonaan. Riix calaamadda kaydinta ee bogga si aad u kaydiso.'**
  String get bookmarksEmptyBody;

  /// Settings: text size.
  ///
  /// In so, this message translates to:
  /// **'Cabbirka qoraalka'**
  String get settingsTextSize;

  /// Settings: audio.
  ///
  /// In so, this message translates to:
  /// **'Codka'**
  String get settingsAudio;

  /// Settings section: about and privacy.
  ///
  /// In so, this message translates to:
  /// **'Macluumaad'**
  String get settingsInfo;

  /// Privacy screen title.
  ///
  /// In so, this message translates to:
  /// **'Asturnaanta'**
  String get screenPrivacy;

  /// Guided mode screen title.
  ///
  /// In so, this message translates to:
  /// **'Habka gudashada'**
  String get screenGuidedMode;

  /// Privacy: offline.
  ///
  /// In so, this message translates to:
  /// **'Internet la’aan ayuu ku shaqeeyaa'**
  String get privacyOfflineTitle;

  /// Privacy: offline (detail).
  ///
  /// In so, this message translates to:
  /// **'Nuxurka oo dhan wuxuu ku jiraa app-ka. App-ku internet uma baahna.'**
  String get privacyOfflineBody;

  /// Privacy: no account.
  ///
  /// In so, this message translates to:
  /// **'Akoon looma baahna'**
  String get privacyNoAccountTitle;

  /// Privacy: no account (detail).
  ///
  /// In so, this message translates to:
  /// **'Ma jiro is-diiwaangelin ama gelitaan.'**
  String get privacyNoAccountBody;

  /// Privacy: no tracking.
  ///
  /// In so, this message translates to:
  /// **'Raadraac ma jiro'**
  String get privacyNoTrackingTitle;

  /// Privacy: no tracking (detail).
  ///
  /// In so, this message translates to:
  /// **'App-ku ma ururiyo, mana diro xog adiga kugu saabsan, mana isticmaalo falanqayn.'**
  String get privacyNoTrackingBody;

  /// Privacy: data on the device.
  ///
  /// In so, this message translates to:
  /// **'Xogtaadu taleefankaaga ayay ku kaydsan tahay'**
  String get privacyLocalTitle;

  /// Privacy: data on the device (detail).
  ///
  /// In so, this message translates to:
  /// **'Luqadda, muuqaalka iyo horumarkaagu waxay ku kaydsan yihiin qalabkan. App-ku meelna uma diro. Haddii kaydka taleefanka (Google ama iCloud) uu shidan yahay, taleefanku wuu ku dari karaa kaydkaas. Marka app-ka la saaro, qalabkan waa laga tirtiraa.'**
  String get privacyLocalBody;

  /// Section that is not written yet.
  ///
  /// In so, this message translates to:
  /// **'Qaybtan waxaa lagu dari doonaa kaddib dib-u-eegista culimada.'**
  String get sectionPending;

  /// Chip on an evidence card: Quran.
  ///
  /// In so, this message translates to:
  /// **'Qur’aan'**
  String get evidenceTypeQuran;

  /// Chip on an evidence card: hadith.
  ///
  /// In so, this message translates to:
  /// **'Xadiis'**
  String get evidenceTypeHadith;

  /// Shown when only part of a verse is quoted.
  ///
  /// In so, this message translates to:
  /// **'Qayb ka mid ah aayadda'**
  String get evidenceExcerpt;

  /// Evidence card when no approved translation exists.
  ///
  /// In so, this message translates to:
  /// **'Turjumaadda macnaha weli lama ansixin.'**
  String get evidenceTranslationPending;

  /// Notice when the Somali translation is shown instead of the selected language.
  ///
  /// In so, this message translates to:
  /// **'Turjumaad luqaddan lagu ansixiyey ma jirto; waxaa la tusay turjumaadda Soomaaliga.'**
  String get translationFallback;

  /// Reference line of a Quran record.
  ///
  /// In so, this message translates to:
  /// **'Qur’aanka, suuradda {surah}, aayadda {ayah}'**
  String quranReference(String surah, String ayah);

  /// Reference line of a hadith: collection, number and numbering edition.
  ///
  /// In so, this message translates to:
  /// **'{collection}, lambarka {number} ({scheme})'**
  String hadithReference(String collection, String number, String scheme);

  /// Hadith grading.
  ///
  /// In so, this message translates to:
  /// **'{grade, select, sahih{Saxiix} hasan{Xasan} daif{Daciif} mawdu{Mawduuc (been-abuur)} other{Lama qiimayn}}'**
  String hadithGrade(String grade);

  /// Grading row without a named scholar.
  ///
  /// In so, this message translates to:
  /// **'Darajada: {grade}'**
  String gradingLine(String grade);

  /// Grading row with the grading scholar.
  ///
  /// In so, this message translates to:
  /// **'Darajada: {grade} — {scholar}'**
  String gradingLineBy(String grade, String scholar);

  /// Expandable section listing the positions of the schools.
  ///
  /// In so, this message translates to:
  /// **'Kala duwanaanshaha culimada'**
  String get scholarlyDifferences;

  /// One school position: schools, then the ruling.
  ///
  /// In so, this message translates to:
  /// **'{schools}: {category}'**
  String rulingPositionLine(String schools, String category);

  /// Expandable scholarly explanation of an evidence text.
  ///
  /// In so, this message translates to:
  /// **'Sharaxaad'**
  String get explanationTitle;

  /// Number of evidence texts on a screen.
  ///
  /// In so, this message translates to:
  /// **'{count, plural, =1{1 daliil} other{{count} daliil}}'**
  String evidenceCount(int count);

  /// Hajj comparison screen title and link.
  ///
  /// In so, this message translates to:
  /// **'Isbarbardhigga noocyada Xajka'**
  String get hajjCompareTitle;

  /// Subtitle of the comparison link.
  ///
  /// In so, this message translates to:
  /// **'Niyadda, ixraamka, dawaafka, sacyiga iyo hadyiga'**
  String get hajjCompareHint;

  /// Row of the Hajj comparison.
  ///
  /// In so, this message translates to:
  /// **'{row, select, intention{Niyadda} ihram{Ixraamka} umrah{Cumrada} tawaf{Dawaafka} sai{Sacyiga} hady{Hadyiga} sequence{Tartiibka tallaabooyinka} other{Kale}}'**
  String comparisonRow(String row);

  /// One-line description of a Hajj type.
  ///
  /// In so, this message translates to:
  /// **'{type, select, tamattu{Cumro ka hor Xaj} qiran{Xaj iyo Cumro hal ixraam} ifrad{Xaj oo keliya} other{Xaj}}'**
  String hajjTypeShort(String type);

  /// Section above the buttons that open each Hajj guide.
  ///
  /// In so, this message translates to:
  /// **'Dooro nooca Xajkaaga'**
  String get chooseHajjType;

  /// Button that opens one Hajj type's guide.
  ///
  /// In so, this message translates to:
  /// **'Fur hagaha: {name}'**
  String openGuideOf(String name);

  /// Shown where a religious ruling is not yet reviewed.
  ///
  /// In so, this message translates to:
  /// **'Xukunka waxaa sugaya dib-u-eegista culimada.'**
  String get rulingPendingReview;

  /// Guide section: meaning of the rite.
  ///
  /// In so, this message translates to:
  /// **'Macnaha'**
  String get sectionMeaning;

  /// Guide section: intention.
  ///
  /// In so, this message translates to:
  /// **'Niyadda'**
  String get sectionIntention;

  /// Guide section: the days and steps.
  ///
  /// In so, this message translates to:
  /// **'Jadwalka Xajka'**
  String get sectionTimeline;

  /// Checklist title on a step.
  ///
  /// In so, this message translates to:
  /// **'Waxa aad samaynayso'**
  String get stepWhatToDo;

  /// Step section: duas.
  ///
  /// In so, this message translates to:
  /// **'Ducooyinka iyo Adkaarta'**
  String get sectionDuas;

  /// Step duas section while none is verified.
  ///
  /// In so, this message translates to:
  /// **'Ducooyinka tallaabadan waxaa lagu dari doonaa kaddib marka la hubiyo qoraalkooda iyo isha.'**
  String get duasPendingBody;

  /// Step section: religious classification.
  ///
  /// In so, this message translates to:
  /// **'Xukunka'**
  String get sectionClassification;

  /// Step section: warnings.
  ///
  /// In so, this message translates to:
  /// **'Digniino muhiim ah'**
  String get sectionWarnings;

  /// Step section: permitted variations.
  ///
  /// In so, this message translates to:
  /// **'Tartiibka iyo waqtiga'**
  String get sectionOrderNote;

  /// Notice above draft guide content.
  ///
  /// In so, this message translates to:
  /// **'Tilmaamahan waa qabyo aan culimadu weli hubin. Ka hubso culimada ka hor intaadan ku tiirsanaan.'**
  String get draftContentNotice;

  /// Day and place of a step.
  ///
  /// In so, this message translates to:
  /// **'{day} · {location}'**
  String stepDayLocation(String day, String location);

  /// Button on the last Umrah step.
  ///
  /// In so, this message translates to:
  /// **'Dhammee Cumrada'**
  String get finishUmrah;

  /// Umrah completion screen title.
  ///
  /// In so, this message translates to:
  /// **'Cumradaadu way dhammaatay'**
  String get umrahCompleteTitle;

  /// Umrah completion message.
  ///
  /// In so, this message translates to:
  /// **'Waxaad dhex martay dhammaan tallaabooyinka Cumrada ee hagahan.'**
  String get umrahCompleteBody;

  /// Heading of the completed steps list.
  ///
  /// In so, this message translates to:
  /// **'Tallaabooyinka aad dhammaysay'**
  String get umrahCompleteSteps;

  /// Completion screen note pointing to scholars and guidance.
  ///
  /// In so, this message translates to:
  /// **'Haddii aad ka shakido tallaabo, mid aad ka tagtay, ama khalad ku dhacay, weydii culimo u qalma. Hagaha khaladaadka iyo xaaladaha gaarka ah ayaa halkan ku jira.'**
  String get umrahCompleteDoubt;

  /// Button back to the guides hub.
  ///
  /// In so, this message translates to:
  /// **'Ku noqo hagayaasha'**
  String get backToGuides;

  /// Accessibility hint on an illustration that opens full screen.
  ///
  /// In so, this message translates to:
  /// **'Taabo si aad u weynayso sawirka'**
  String get illustrationEnlarge;

  /// Legend word for the correct panel of a comparison.
  ///
  /// In so, this message translates to:
  /// **'Sax'**
  String get illustrationCorrect;

  /// Legend word for the incorrect panel of a comparison.
  ///
  /// In so, this message translates to:
  /// **'Khalad'**
  String get illustrationIncorrect;

  /// Note in the full-screen viewer while an illustration is not approved.
  ///
  /// In so, this message translates to:
  /// **'Sawirkan waa qabyo; culimo iyo khubaro weli ma hubin.'**
  String get illustrationDraftNote;

  /// Section header for a step's other illustrations.
  ///
  /// In so, this message translates to:
  /// **'Sawirro waxbarasho'**
  String get sectionIllustrations;

  /// Title of the men’s guidance list (S23m).
  ///
  /// In so, this message translates to:
  /// **'Tilmaamaha ragga'**
  String get guidanceMen;

  /// Title of the women’s guidance list (S23w).
  ///
  /// In so, this message translates to:
  /// **'Tilmaamaha dumarka'**
  String get guidanceWomen;

  /// Title of the ihram prohibitions list (S24p).
  ///
  /// In so, this message translates to:
  /// **'Mamnuucaadka ixraamka'**
  String get ihramProhibitions;

  /// Title of the fidya, dam and hady list (S24f).
  ///
  /// In so, this message translates to:
  /// **'Fidyo, dam iyo hady'**
  String get fidyaDamHady;

  /// Intro on every Phase 10 guidance list.
  ///
  /// In so, this message translates to:
  /// **'Tilmaamahan waa qabyo aan weli culimo dib u eegin. Meesha uu madhab ku kala duwan yahay, aragti kasta waa la muujiyay.'**
  String get guidanceIntro;

  /// Section header for a topic’s practical points.
  ///
  /// In so, this message translates to:
  /// **'Tilmaam ficil ah'**
  String get sectionPracticalGuidance;

  /// Section header for links to guide steps.
  ///
  /// In so, this message translates to:
  /// **'Tallaabooyinka la xiriira'**
  String get sectionRelatedSteps;

  /// Note on topics that need individual scholarly advice.
  ///
  /// In so, this message translates to:
  /// **'Kani waa tilmaam guud. Xaaladdaada gaarka ah culimo khibrad u leh Xajka waydii.'**
  String get askScholarNote;

  /// Chip: the topic needs individual scholarly advice.
  ///
  /// In so, this message translates to:
  /// **'Culimo waydii'**
  String get tagAskScholar;

  /// Chip: general guidance.
  ///
  /// In so, this message translates to:
  /// **'Tilmaam guud'**
  String get tagGeneralGuidance;

  /// Label of a labelled detail of a guidance topic.
  ///
  /// In so, this message translates to:
  /// **'{kind, select, applies_to{Cidda ay khusayso} conditions{Shuruudaha} exceptions{Ka-reebitaannada} consequence{Cawaaqibka iyo magdhawga} deliberate{Haddii ula kac loo sameeyo} forgetful{Haddii illow lagu sameeyo} ignorance{Haddii jahli lagu sameeyo} necessity{Marka daruuro jirto} differences{Kala duwanaanshaha culimada} other{Faahfaahin}}'**
  String guidanceDetail(String kind);

  /// Category heading on the common mistakes screen.
  ///
  /// In so, this message translates to:
  /// **'{category, select, miqat{Miiqaatka} ihram{Ixraamka} talbiyah{Talbiyada} tawaf{Dawaafka} sai{Saciga} arafah{Carafo} muzdalifah{Muzdalifa} mina{Minaa} jamarat{Jamaraadka} hair{Timaha} other{Kale}}'**
  String mistakeCategory(String category);

  /// Short name of a rite a mistake applies to.
  ///
  /// In so, this message translates to:
  /// **'{rite, select, umrah{Cumro} tamattu{Tamattuc} qiran{Qiraan} ifrad{Ifraad} other{Xaj}}'**
  String riteName(String rite);

  /// Rites a mistake applies to.
  ///
  /// In so, this message translates to:
  /// **'Khuseeya: {rites}'**
  String mistakeAppliesTo(String rites);

  /// Label before the explanation of a mistake.
  ///
  /// In so, this message translates to:
  /// **'Sababta'**
  String get mistakeWhy;

  /// Intro on the common mistakes screen.
  ///
  /// In so, this message translates to:
  /// **'Aragti culimo la aqoonsan yahay khalad looma tirinayo sababtoo ah aragti kale ayaa ka duwan.'**
  String get mistakesIntro;

  /// Topic detail for an unknown or hidden topic.
  ///
  /// In so, this message translates to:
  /// **'Mawduucan lama heli karo.'**
  String get topicUnavailable;

  /// Expandable evidence header on a topic.
  ///
  /// In so, this message translates to:
  /// **'Caddeynta ({count})'**
  String topicEvidenceHeader(int count);

  /// Number of duas in a category.
  ///
  /// In so, this message translates to:
  /// **'{count, plural, =0{Weli duco ma jirto} =1{1 duco} other{{count} duco}}'**
  String duaCount(int count);

  /// Whether a dua is tied to a rite or general.
  ///
  /// In so, this message translates to:
  /// **'{kind, select, ritual{Caddeyntiisu waxay ku xirtaa cibaadadan} general{Duco guud, waqti kasta} other{Duco}}'**
  String duaKind(String kind);

  /// Phase 11 dua library / audio player.
  ///
  /// In so, this message translates to:
  /// **'Tani waa duco guud oo sax ah. Qayb waajib ah kama aha cibaado kasta.'**
  String get duaGeneralNote;

  /// Phase 11 dua library / audio player.
  ///
  /// In so, this message translates to:
  /// **'Goorta la dhaho'**
  String get duaContextLabel;

  /// Phase 11 dua library / audio player.
  ///
  /// In so, this message translates to:
  /// **'Koobi qoraalka Carabiga'**
  String get duaCopy;

  /// Phase 11 dua library / audio player.
  ///
  /// In so, this message translates to:
  /// **'Qoraalka Carabiga waa la koobiyay'**
  String get duaCopied;

  /// Phase 11 dua library / audio player.
  ///
  /// In so, this message translates to:
  /// **'Kaydi'**
  String get bookmarkAdd;

  /// Phase 11 dua library / audio player.
  ///
  /// In so, this message translates to:
  /// **'Ka saar kaydka'**
  String get bookmarkRemove;

  /// Phase 11 dua library / audio player.
  ///
  /// In so, this message translates to:
  /// **'Waa la kaydiyay'**
  String get bookmarkSavedNote;

  /// Phase 11 dua library / audio player.
  ///
  /// In so, this message translates to:
  /// **'Kaydka waa laga saaray'**
  String get bookmarkRemovedNote;

  /// Phase 11 dua library / audio player.
  ///
  /// In so, this message translates to:
  /// **'Tallaabooyinka Xajka iyo Cumrada ee la xiriira'**
  String get duaRelatedSteps;

  /// Phase 11 dua library / audio player.
  ///
  /// In so, this message translates to:
  /// **'Ducadii hore'**
  String get duaPrevious;

  /// Phase 11 dua library / audio player.
  ///
  /// In so, this message translates to:
  /// **'Ducada xigta'**
  String get duaNext;

  /// Phase 11 dua library / audio player.
  ///
  /// In so, this message translates to:
  /// **'Weli cod lama hayo. Cod waxaa lagu daraa oo keliya marka cod akhriye ruqsad leh laga hubiyo inuu u dhigmo qoraalkan.'**
  String get audioNotAvailable;

  /// Phase 11 dua library / audio player.
  ///
  /// In so, this message translates to:
  /// **'Codkan lama shidi karo.'**
  String get audioError;

  /// Phase 11 dua library / audio player.
  ///
  /// In so, this message translates to:
  /// **'Ka bilow bilowga'**
  String get audioRestart;

  /// Phase 11 dua library / audio player.
  ///
  /// In so, this message translates to:
  /// **'Ku celi'**
  String get audioRepeat;

  /// Name of the reciter of a recording.
  ///
  /// In so, this message translates to:
  /// **'Akhriyaha: {name}'**
  String audioReciter(String name);

  /// Phase 11 dua library / audio player.
  ///
  /// In so, this message translates to:
  /// **'Codka waa la soo rarayaa…'**
  String get audioLoading;

  /// Phase 11 dua library / audio player.
  ///
  /// In so, this message translates to:
  /// **'Weli wax lagu kaydiyay qaybtan ma jiraan.'**
  String get bookmarksFilterEmpty;

  /// Phase 12 learning / guided mode.
  ///
  /// In so, this message translates to:
  /// **'Hagahaaga'**
  String get guidedActiveTitle;

  /// Phase 12 learning / guided mode.
  ///
  /// In so, this message translates to:
  /// **'Sii wad hagaha'**
  String get guidedContinue;

  /// Phase 12 learning / guided mode.
  ///
  /// In so, this message translates to:
  /// **'Dib u bilow hagaha'**
  String get guidedResume;

  /// Phase 12 learning / guided mode.
  ///
  /// In so, this message translates to:
  /// **'Waa la hakiyay'**
  String get guidedPausedNote;

  /// Phase 12 learning / guided mode.
  ///
  /// In so, this message translates to:
  /// **'Waa la dhammeeyay'**
  String get guidedFinishedNote;

  /// Guide progress.
  ///
  /// In so, this message translates to:
  /// **'{done} ka mid ah {total} tallaabo ayaa la calaamadeeyay'**
  String guidedProgress(int done, int total);

  /// Number of steps in a guide.
  ///
  /// In so, this message translates to:
  /// **'{count, plural, =1{1 tallaabo} other{{count} tallaabo}}'**
  String guidedStepCount(int count);

  /// Phase 12 learning / guided mode.
  ///
  /// In so, this message translates to:
  /// **'Dib u deji hagaha'**
  String get guidedReset;

  /// Phase 12 learning / guided mode.
  ///
  /// In so, this message translates to:
  /// **'Hagahan dib ma loo dejiyaa?'**
  String get guidedResetTitle;

  /// Reset confirmation.
  ///
  /// In so, this message translates to:
  /// **'Tallaabooyinka aad u calaamadeysay {ritual} waa la tirtiri doonaa. Dib looma soo celin karo.'**
  String guidedResetBody(String ritual);

  /// Phase 12 learning / guided mode.
  ///
  /// In so, this message translates to:
  /// **'Dib u deji'**
  String get guidedResetConfirm;

  /// Phase 12 learning / guided mode.
  ///
  /// In so, this message translates to:
  /// **'Cibaadada ma la beddelaa?'**
  String get guidedChangeTitle;

  /// Change ritual confirmation.
  ///
  /// In so, this message translates to:
  /// **'Hagaha {current} waa la hakinayaa oo waa la kaydinayaa. Waxaad ku soo noqon kartaa mar kasta. Ma bilaabaysaa {next}?'**
  String guidedChangeBody(String current, String next);

  /// Phase 12 learning / guided mode.
  ///
  /// In so, this message translates to:
  /// **'Beddel'**
  String get guidedChangeConfirm;

  /// Review screen intro.
  ///
  /// In so, this message translates to:
  /// **'Kuwani waa tallaabooyinka {ritual}, sida ay isu xigaan. Waad furi kartaa tallaabo kasta, dib baad u noqon kartaa, adigaana calaamadeeya tallaabooyinka. Tallaabooyinka qaar waxaa la samayn karaa tartiib ama waqti kale; tallaabadu way sheegaysaa.'**
  String guidedReviewIntro(String ritual);

  /// Phase 12 learning / guided mode.
  ///
  /// In so, this message translates to:
  /// **'Bilow hagaha'**
  String get guidedStart;

  /// Phase 12 learning / guided mode.
  ///
  /// In so, this message translates to:
  /// **'Calaamadee inay dhammaatay'**
  String get guidedMarkComplete;

  /// Phase 12 learning / guided mode.
  ///
  /// In so, this message translates to:
  /// **'Waa la dhammeeyay'**
  String get guidedCompleted;

  /// Phase 12 learning / guided mode.
  ///
  /// In so, this message translates to:
  /// **'Mar kale riix si aad uga noqoto'**
  String get guidedUndoHint;

  /// Phase 12 learning / guided mode.
  ///
  /// In so, this message translates to:
  /// **'Dhammaan tallaabooyinka'**
  String get guidedSteps;

  /// Phase 12 learning / guided mode.
  ///
  /// In so, this message translates to:
  /// **'Doorashooyinka hagaha'**
  String get guidedMenu;

  /// Phase 12 learning / guided mode.
  ///
  /// In so, this message translates to:
  /// **'Haki hagaha'**
  String get guidedPause;

  /// Phase 12 learning / guided mode.
  ///
  /// In so, this message translates to:
  /// **'Ka bax hagaha'**
  String get guidedExit;

  /// Phase 12 learning / guided mode.
  ///
  /// In so, this message translates to:
  /// **'Sharaxaad buuxda'**
  String get guidedDetails;

  /// Phase 12 learning / guided mode.
  ///
  /// In so, this message translates to:
  /// **'Caddeynta iyo xukunka'**
  String get guidedEvidence;

  /// Phase 12 learning / guided mode.
  ///
  /// In so, this message translates to:
  /// **'Ku akhri habka barashada'**
  String get guidedOpenLearning;

  /// Phase 12 learning / guided mode.
  ///
  /// In so, this message translates to:
  /// **'Dhammee hagaha'**
  String get guidedFinish;

  /// Phase 12 learning / guided mode.
  ///
  /// In so, this message translates to:
  /// **'Dhammaadka hagaha'**
  String get guidedCompleteTitle;

  /// Completion screen text.
  ///
  /// In so, this message translates to:
  /// **'Waxaad gaartay dhammaadka hagaha {ritual}. App-ku wuxuu kaliya kaydiyaa tallaabooyinka aad calaamadeysay. Ma sheegi karo in Xajkaaga ama Cumradaadu sax yahay ama la aqbalay. Haddaad shaki ka qabto tallaabo, weydii caalim aqoon leh.'**
  String guidedCompleteBody(String ritual);

  /// Phase 12 learning / guided mode.
  ///
  /// In so, this message translates to:
  /// **'Tallaabooyin aan la calaamadeyn'**
  String get guidedNotMarked;

  /// Phase 12 learning / guided mode.
  ///
  /// In so, this message translates to:
  /// **'Dhammaan tallaabooyinka waa la calaamadeeyay.'**
  String get guidedAllMarked;

  /// Phase 12 learning / guided mode.
  ///
  /// In so, this message translates to:
  /// **'Ku noqo Hoyga'**
  String get guidedBackHome;

  /// Phase 12 learning / guided mode.
  ///
  /// In so, this message translates to:
  /// **'Calaamadeynta tallaabooyinka waxay kaa caawisaa inaad la socoto. Ma xaqiijiso in cibaadadaadu sax tahay.'**
  String get guidedMarkingNote;

  /// Phase 12 learning / guided mode.
  ///
  /// In so, this message translates to:
  /// **'Ku sii wad habka gudashada'**
  String get guidedInGuide;

  /// Phase 12 learning / guided mode.
  ///
  /// In so, this message translates to:
  /// **'Hagahan weli lagama heli karo noocan app-ka.'**
  String get guidedNoContent;

  /// Phase 12 learning / guided mode.
  ///
  /// In so, this message translates to:
  /// **'Sii wad akhriska'**
  String get learningContinue;

  /// Phase 12 learning / guided mode.
  ///
  /// In so, this message translates to:
  /// **'Akhrinta tallaabo ma calaamadeyso inay dhammaatay. Isticmaal habka gudashada marka aad gudanayso cibaadada.'**
  String get learningNoCompletion;

  /// Short guided-mode bottom bar label.
  ///
  /// In so, this message translates to:
  /// **'Hore'**
  String get guidedPrevShort;

  /// Short guided-mode bottom bar label.
  ///
  /// In so, this message translates to:
  /// **'Xiga'**
  String get guidedNextShort;

  /// Hajj type line on the guided hub.
  ///
  /// In so, this message translates to:
  /// **'{summary} · {count} tallaabo'**
  String guidedTypeSummary(String summary, int count);

  /// Phase 13 counters.
  ///
  /// In so, this message translates to:
  /// **'Tababar — lama kaydiyo'**
  String get counterPractice;

  /// Phase 13 counters.
  ///
  /// In so, this message translates to:
  /// **'Ku tababar tiriyaha'**
  String get counterPracticeOpen;

  /// Phase 13 counters.
  ///
  /// In so, this message translates to:
  /// **'Tani waa tababar. Tirintan lama kaydiyo, wax saameyn ahna kuma yeelato tirinta dhabta ah ama hagahaaga.'**
  String get counterPracticeNote;

  /// Phase 13 counters.
  ///
  /// In so, this message translates to:
  /// **'Beddel'**
  String get counterChange;

  /// Phase 13 counters.
  ///
  /// In so, this message translates to:
  /// **'Dooro waxa aad tirinayso'**
  String get counterChooseTitle;

  /// Phase 13 counters.
  ///
  /// In so, this message translates to:
  /// **'Tirin kasta waxay ku xiran tahay tallaabadeeda. Mid kale ma beddesho.'**
  String get counterChooseIntro;

  /// Phase 13 counters.
  ///
  /// In so, this message translates to:
  /// **'Tallaabooyin tirin leh weli lagama heli karo noocan app-ka. Waxaad isticmaali kartaa tababarka.'**
  String get counterChooseEmpty;

  /// Phase 13 counters.
  ///
  /// In so, this message translates to:
  /// **'Lama bilaabin'**
  String get counterNotStarted;

  /// Phase 13 counters.
  ///
  /// In so, this message translates to:
  /// **'Waa la dhammeeyay'**
  String get counterCompleteShort;

  /// Counter value, always shown left to right.
  ///
  /// In so, this message translates to:
  /// **'{count} / {total}'**
  String counterFraction(int count, int total);

  /// Ritual and step of a counter session.
  ///
  /// In so, this message translates to:
  /// **'{ritual} · {step}'**
  String counterStepLine(String ritual, String step);

  /// Unfinished session note.
  ///
  /// In so, this message translates to:
  /// **'Tirintan lama dhammeyn ({count} / {total}). Halkaas ka sii wad, ama dib u bilow.'**
  String counterResumeNote(int count, int total);

  /// Phase 13 counters.
  ///
  /// In so, this message translates to:
  /// **'Tirinta dib ma loo bilaabaa?'**
  String get counterResetTitle;

  /// Reset confirmation.
  ///
  /// In so, this message translates to:
  /// **'Tirinta hadda ({count} / {total}) waxay ku noqonaysaa 0.'**
  String counterResetBody(int count, int total);

  /// Phase 13 counters.
  ///
  /// In so, this message translates to:
  /// **'Dib u celi'**
  String get counterUndo;

  /// Phase 13 counters.
  ///
  /// In so, this message translates to:
  /// **'Riix «+» kaliya markaad dhammeyso wareeg buuxa: laga bilaabo Dhagaxa Madow ilaa aad mar kale gaarto.'**
  String get counterTawafInstruction;

  /// Phase 13 counters.
  ///
  /// In so, this message translates to:
  /// **'Wareeg kasta wuxuu ka bilaabmaa kuna dhammaadaa Dhagaxa Madow.'**
  String get counterTawafStartEnd;

  /// Phase 13 counters.
  ///
  /// In so, this message translates to:
  /// **'Kacbadu waxay kaa xigtaa dhinaca bidix (lid ku ah socodka saacadda).'**
  String get counterTawafDirection;

  /// Safa or Marwah.
  ///
  /// In so, this message translates to:
  /// **'{place, select, safa{Safa} marwah{Marwa} other{-}}'**
  String saiPlace(String place);

  /// Sa'i instruction.
  ///
  /// In so, this message translates to:
  /// **'Riix «+» markaad gaarto {place}.'**
  String counterSaiInstruction(String place);

  /// One Sa'i passage.
  ///
  /// In so, this message translates to:
  /// **'Socodka {number}: {from} → {to}'**
  String counterSaiPassage(int number, String from, String to);

  /// Current Sa'i position.
  ///
  /// In so, this message translates to:
  /// **'Hadda waxaad joogtaa {place}'**
  String counterSaiAt(String place);

  /// Phase 13 counters.
  ///
  /// In so, this message translates to:
  /// **'Socod kasta waa hal jiho: Safa → Marwa waa hal socod, Marwa → Safa waa socod kale.'**
  String get counterSaiOneWay;

  /// Phase 13 counters.
  ///
  /// In so, this message translates to:
  /// **'Saciga wuxuu ka bilaabmaa Safa.'**
  String get counterSaiStart;

  /// Sa'i passages left.
  ///
  /// In so, this message translates to:
  /// **'{count, plural, =0{Socod kale ma harin} =1{Hal socod ayaa haray} other{{count} socod ayaa haray}}'**
  String passagesLeft(int count);

  /// Phase 13 counters.
  ///
  /// In so, this message translates to:
  /// **'Ku dar hal socod'**
  String get counterIncreaseSai;

  /// Phase 13 counters.
  ///
  /// In so, this message translates to:
  /// **'Ka jar hal socod'**
  String get counterDecreaseSai;

  /// Phase 13 counters.
  ///
  /// In so, this message translates to:
  /// **'Toddobada wareeg waa la tiriyay.'**
  String get counterTawafDone;

  /// Phase 13 counters.
  ///
  /// In so, this message translates to:
  /// **'Toddobada socod waa la tiriyay. Waxaad ku dhammaatay Marwa.'**
  String get counterSaiDone;

  /// Phase 13 counters.
  ///
  /// In so, this message translates to:
  /// **'Tiriyuhu wuxuu kaa caawiyaa tirinta oo keliya. Ma xaqiijiyo in cibaadadu sax tahay ama la aqbalay.'**
  String get counterNoValidity;

  /// Phase 13 counters.
  ///
  /// In so, this message translates to:
  /// **'Riixis labaad oo degdeg ah waa la iska dhaafay si aan laba jeer loo tirin.'**
  String get counterIgnoredTap;

  /// Phase 13 counters.
  ///
  /// In so, this message translates to:
  /// **'Ma ka shakisan tahay tirada?'**
  String get counterUnsure;

  /// Phase 13 counters.
  ///
  /// In so, this message translates to:
  /// **'Ku noqo hagaha'**
  String get counterBackToGuide;

  /// Phase 13 counters.
  ///
  /// In so, this message translates to:
  /// **'Tallaabadan waxaa lagu calaamadeeyay hagaha inay dhammaatay.'**
  String get counterStepMarked;

  /// Phase 13 counters.
  ///
  /// In so, this message translates to:
  /// **'Tirinta oo 7 gaartay tallaabada ma calaamadeyso. Adiga ayaa go\'aansanaya.'**
  String get counterMarkHint;

  /// Phase 13 counters.
  ///
  /// In so, this message translates to:
  /// **'Dareenka riixista'**
  String get counterFeedback;

  /// Phase 13 counters.
  ///
  /// In so, this message translates to:
  /// **'Gariir'**
  String get counterVibrate;

  /// Phase 13 counters.
  ///
  /// In so, this message translates to:
  /// **'Cod'**
  String get counterSound;

  /// Phase 13 counters.
  ///
  /// In so, this message translates to:
  /// **'Wuu damsan yahay marka hore.'**
  String get counterSoundHint;

  /// Phase 13 counters.
  ///
  /// In so, this message translates to:
  /// **'Fur tiriyaha'**
  String get counterOpen;

  /// Phase 13 counters.
  ///
  /// In so, this message translates to:
  /// **'Saciga'**
  String get screenSaiCounterShort;

  /// Phase 13 counters.
  ///
  /// In so, this message translates to:
  /// **'Dawaafka'**
  String get screenTawafCounterShort;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Weli ma jiro hage aad gudanayso. Ka bilow Habka Gudashada, horumarkaaguna halkan ayuu ka muuqan doonaa.'**
  String get progressEmpty;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Fur Habka Gudashada'**
  String get progressStartGuide;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Hagaha hadda'**
  String get progressCurrentTitle;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Socda'**
  String get progressStatusActive;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'La hakiyay'**
  String get progressStatusPaused;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'La xiray'**
  String get progressStatusFinished;

  /// Marked of applicable steps.
  ///
  /// In so, this message translates to:
  /// **'{done} ka mid ah {total} tallaabo ayaa la calaamadeeyay'**
  String progressStepsLine(int done, int total);

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'La calaamadeeyay'**
  String get progressCompletedLabel;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Haray'**
  String get progressRemainingLabel;

  /// Current step line.
  ///
  /// In so, this message translates to:
  /// **'Tallaabada hadda: {step}'**
  String progressCurrentStep(String step);

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Calaamadee tallaabooyinka'**
  String get progressManageSteps;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Dib u deji horumarka'**
  String get progressReset;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Horumarka ma la tirtiraa?'**
  String get progressResetTitle;

  /// Reset progress confirmation.
  ///
  /// In so, this message translates to:
  /// **'Fadhigan {ritual} iyo tallaabooyinkii aad calaamadeysay waa la tirtiri doonaa. Tirinta Dawaafka iyo Saciga iyo taariikhda kale waa la hayaa. Dib looma soo celin karo.'**
  String progressResetBody(String ritual);

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Tirtir'**
  String get progressResetConfirm;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Horumarku wuxuu muujiyaa oo keliya waxa aad app-kan ku calaamadeysay. Xataa 100% ma caddeynayo in Xajkaaga ama Cumradaadu sax yihiin ama la aqbalay.'**
  String get progressNoValidity;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Hagayaal kale oo furan'**
  String get progressOtherOpen;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Tirinta Dawaafka iyo Saciga'**
  String get progressCountersTitle;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Tirin kasta waa gooni. 7/7 tallaabada ma calaamadeyso.'**
  String get progressCountersNote;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Barashada'**
  String get progressLearningTitle;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Barashadu waa akhris iyo daraasad oo keliya. Kuma xisaabsana gudashada cibaadada.'**
  String get progressLearningNote;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Weli wax casharro ah ma aadan furin.'**
  String get progressLearningEmpty;

  /// Learning counts.
  ///
  /// In so, this message translates to:
  /// **'{studied} / {total} la bartay · {viewed} la eegay'**
  String progressLearningCounts(int studied, int total, int viewed);

  /// Last studied step.
  ///
  /// In so, this message translates to:
  /// **'Ugu dambeysay: {step}'**
  String progressLastStudied(String step);

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Taariikhda cibaadooyinka la xiray'**
  String get progressHistoryTitle;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Weli ma jiro hage aad xirtay.'**
  String get progressHistoryEmpty;

  /// Finish date.
  ///
  /// In so, this message translates to:
  /// **'La xiray {date}'**
  String progressFinishedOn(String date);

  /// Counts kept in history.
  ///
  /// In so, this message translates to:
  /// **'{count, plural, =1{1 tirin waa la kaydiyay} other{{count} tirin waa la kaydiyay}}'**
  String progressCountersKept(int count);

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Tirtir'**
  String get progressDelete;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Taariikhdan ma la tirtiraa?'**
  String get progressDeleteTitle;

  /// Delete history confirmation.
  ///
  /// In so, this message translates to:
  /// **'Fadhiga {ritual} ee la xiray iyo waxa lagu calaamadeeyay waa la tirtiri doonaa. Dib looma soo celin karo.'**
  String progressDeleteBody(String ritual);

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Xogtan waxaa qoray nooc ka cusub oo app-ka ah. Waa la muujinayaa laakiin isbeddelada lama kaydinayo si aan xogtaas loo lumin.'**
  String get progressReadOnly;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Calaamadee tallaabooyinka'**
  String get progressStepsTitle;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Calaamadee tallaabo markaad dhammeyso, ama ka saar calaamadda. Tallaabooyinka sunnada ah ama shardiga ah waad ka reebi kartaa haddii aadan sameynayn.'**
  String get progressStepsIntro;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Sunno ama bannaan (qabyo) · lama khasbo'**
  String get progressNeedOptional;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Shardi · waxaa la xisaabiyaa kaliya haddii ay ku khusayso'**
  String get progressNeedConditional;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Ma sameynayo'**
  String get progressExcluded;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Ma sameynayo'**
  String get progressExclude;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Dib ugu dar'**
  String get progressInclude;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Halkan ayaad joogtaa'**
  String get progressCurrentMarker;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Calaamadee inaan bartay'**
  String get learningMarkStudied;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Waan bartay · ka saar'**
  String get learningStudied;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Liiska lama furi karo. Fadlan dib u fur app-ka.'**
  String get checklistLoadError;

  /// Checklist done line.
  ///
  /// In so, this message translates to:
  /// **'{done} ka mid ah {total} ayaa diyaar ah'**
  String checklistDoneLine(int done, int total);

  /// Checklist items left.
  ///
  /// In so, this message translates to:
  /// **'{count, plural, =0{Wax ma harin} =1{Hal shay ayaa haray} other{{count} shay ayaa haray}}'**
  String checklistRemaining(int count);

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Shuruudaha safarka, fiisaha iyo tallaalka way isbeddelaan. Ka hubi meelaha rasmiga ah ee hadda ka hor safarka. Liiskani ma aha shuruudo joogto ah.'**
  String get checklistOfficialNote;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Liiskan waa talooyin wax ku ool ah, maaha waajibaad diimeed. Xukunnada Ixraamka iyo cibaadada waxaad ka eegtaa hagaha.'**
  String get checklistPracticalNote;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Waxyaabaha Ixraamka laga reebay'**
  String get checklistIhramLink;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Dhammaan'**
  String get checklistFilterAll;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Qari kuwa diyaarka ah'**
  String get checklistHideDone;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Qaybtan wax la muujiyo ma leh.'**
  String get checklistCategoryDone;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Diyaar'**
  String get checklistItemDone;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Hubi shuruudaha rasmiga ah'**
  String get checklistKindOfficial;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'La xiriira Ixraamka · eeg hagaha'**
  String get checklistKindIhram;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Adiga ayaa ku daray'**
  String get checklistKindCustom;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Wax ka beddel ama tirtir'**
  String get checklistItemActions;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Ku dar shay'**
  String get checklistAdd;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Wax ka beddel'**
  String get checklistEdit;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Wax ka beddel shayga'**
  String get checklistEditTitle;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Tirtir'**
  String get checklistDelete;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Shaygan ma la tirtiraa?'**
  String get checklistDeleteTitle;

  /// Delete custom item confirmation.
  ///
  /// In so, this message translates to:
  /// **'«{item}» waa laga saarayaa liiska.'**
  String checklistDeleteBody(String item);

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Shayga'**
  String get checklistItemLabel;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Qaybta'**
  String get checklistCategoryLabel;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Kaydi'**
  String get checklistSave;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Dib u bilow liiska'**
  String get checklistReset;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Liiska dib ma loo bilaabaa?'**
  String get checklistResetTitle;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Calaamad kasta waa laga saarayaa. Waxyaabaha aad ku dartay way sii jirayaan.'**
  String get checklistResetBody;

  /// Phase 14 progress and checklist.
  ///
  /// In so, this message translates to:
  /// **'Dib u bilow'**
  String get checklistResetConfirm;

  /// Label inside the progress ring.
  ///
  /// In so, this message translates to:
  /// **'Horumar'**
  String get progressRingLabel;

  /// Label inside the checklist ring.
  ///
  /// In so, this message translates to:
  /// **'Diyaar'**
  String get checklistRingLabel;

  /// Suggested search terms, separated by ", ". Names of rites and topics only.
  ///
  /// In so, this message translates to:
  /// **'Dawaaf, Saci, Ixraam, Carafo, Talbiyo, Xayd, Miiqaat, Dawaafka Macsalaamaynta'**
  String get searchSuggestionTerms;

  /// searchRecent
  ///
  /// In so, this message translates to:
  /// **'Raadintii u dambeysay'**
  String get searchRecent;

  /// searchClearHistory
  ///
  /// In so, this message translates to:
  /// **'Tirtir taariikhda'**
  String get searchClearHistory;

  /// searchClearHistoryTitle
  ///
  /// In so, this message translates to:
  /// **'Taariikhda raadinta ma la tirtiraa?'**
  String get searchClearHistoryTitle;

  /// searchClearHistoryBody
  ///
  /// In so, this message translates to:
  /// **'Raadintaada u dambeysay waa laga tirtirayaa qalabkan.'**
  String get searchClearHistoryBody;

  /// searchClearHistoryConfirm
  ///
  /// In so, this message translates to:
  /// **'Tirtir'**
  String get searchClearHistoryConfirm;

  /// searchRemoveRecent
  ///
  /// In so, this message translates to:
  /// **'Ka saar “{query}”'**
  String searchRemoveRecent(String query);

  /// Type of a search result.
  ///
  /// In so, this message translates to:
  /// **'{kind, select, guide{Hage} step{Tallaabo} ruling{Xukun} dua{Duco} evidence{Daliil} topic{Mawduuc} mistake{Khalad caam ah} page{Bog} other{Bog}}'**
  String searchKind(String kind);

  /// searchMatchInText
  ///
  /// In so, this message translates to:
  /// **'Waxaa laga helay qoraalka aayadda, xadiiska ama ducada'**
  String get searchMatchInText;

  /// Screen reader label of a search result.
  ///
  /// In so, this message translates to:
  /// **'{kind}: {title}'**
  String searchResultLabel(String kind, String title);

  /// bookmarksCount
  ///
  /// In so, this message translates to:
  /// **'{count, plural, =0{Wax la kaydiyay ma jiro} =1{1 shay oo la kaydiyay} other{{count} shay oo la kaydiyay}}'**
  String bookmarksCount(int count);

  /// bookmarksSearchHint
  ///
  /// In so, this message translates to:
  /// **'Ka raadi waxa aad kaydisay…'**
  String get bookmarksSearchHint;

  /// Sort order of saved items.
  ///
  /// In so, this message translates to:
  /// **'{sort, select, recent{Kuwii u dambeeyay} title{Magaca} other{Kuwii u dambeeyay}}'**
  String bookmarksSort(String sort);

  /// bookmarksSortLabel
  ///
  /// In so, this message translates to:
  /// **'U kala horeysii'**
  String get bookmarksSortLabel;

  /// bookmarksClearAll
  ///
  /// In so, this message translates to:
  /// **'Tirtir dhammaan'**
  String get bookmarksClearAll;

  /// bookmarksClearTitle
  ///
  /// In so, this message translates to:
  /// **'Dhammaan waxa aad kaydisay ma la tirtiraa?'**
  String get bookmarksClearTitle;

  /// bookmarksClearBody
  ///
  /// In so, this message translates to:
  /// **'{count} shay ayaa laga saarayaa kaydka. Nuxurka laftiisa waxba kama dhacaan.'**
  String bookmarksClearBody(int count);

  /// bookmarksUnavailable
  ///
  /// In so, this message translates to:
  /// **'{count, plural, =1{1 shay oo la kaydiyay hadda lama heli karo: waa la beddelay ama looma oggola noocan.} other{{count} shay oo la kaydiyay hadda lama heli karo: waa la beddelay ama looma oggola noocan.}}'**
  String bookmarksUnavailable(int count);

  /// bookmarksRemoveUnavailable
  ///
  /// In so, this message translates to:
  /// **'Ka saar'**
  String get bookmarksRemoveUnavailable;

  /// bookmarksNoMatch
  ///
  /// In so, this message translates to:
  /// **'Wax la kaydiyay oo u dhigma lama helin.'**
  String get bookmarksNoMatch;

  /// contentUnavailableTitle
  ///
  /// In so, this message translates to:
  /// **'Nuxurkan lama heli karo'**
  String get contentUnavailableTitle;

  /// contentUnavailableBody
  ///
  /// In so, this message translates to:
  /// **'Waxaa laga yaabaa in la beddelay ama aan loo oggolayn noocan. Haddii aad kaydisay, waxaad ka saari kartaa kaydka.'**
  String get contentUnavailableBody;

  /// mistakeDetailTitle
  ///
  /// In so, this message translates to:
  /// **'Khalad caam ah'**
  String get mistakeDetailTitle;

  /// relatedStepsTitle
  ///
  /// In so, this message translates to:
  /// **'Tallaabooyinka la xiriira'**
  String get relatedStepsTitle;

  /// rulingBookmarkLabel
  ///
  /// In so, this message translates to:
  /// **'Kaydi xukunkan'**
  String get rulingBookmarkLabel;

  /// rulingBookmarkRemove
  ///
  /// In so, this message translates to:
  /// **'Ka saar xukunkan kaydka'**
  String get rulingBookmarkRemove;

  /// settingsAppearance
  ///
  /// In so, this message translates to:
  /// **'Muuqaalka'**
  String get settingsAppearance;

  /// settingsThemeTitle
  ///
  /// In so, this message translates to:
  /// **'Midabka'**
  String get settingsThemeTitle;

  /// Text size choice.
  ///
  /// In so, this message translates to:
  /// **'{size, select, small{Yar} normal{Caadi} large{Weyn} extraLarge{Aad u weyn} other{Caadi}}'**
  String textSizeOption(String size);

  /// textSizeHint
  ///
  /// In so, this message translates to:
  /// **'Cabbirka taleefanka waa la ilaaliyaa; kan waa lagu darayaa.'**
  String get textSizeHint;

  /// textSizePreviewTitle
  ///
  /// In so, this message translates to:
  /// **'Tusaale'**
  String get textSizePreviewTitle;

  /// textSizePreviewBody
  ///
  /// In so, this message translates to:
  /// **'Qoraalkan wuxuu muujinayaa cabbirka aad dooratay.'**
  String get textSizePreviewBody;

  /// Arabic sample with diacritics for the text size preview. Not religious text.
  ///
  /// In so, this message translates to:
  /// **'هَذَا نَصٌّ عَرَبِيٌّ لِلتَّجْرِبَةِ'**
  String get textSizePreviewArabic;

  /// audioDefaultSpeed
  ///
  /// In so, this message translates to:
  /// **'Xawaaraha codka'**
  String get audioDefaultSpeed;

  /// A playback speed such as 1.25×.
  ///
  /// In so, this message translates to:
  /// **'{speed}×'**
  String audioSpeedValue(String speed);

  /// audioRepeatSetting
  ///
  /// In so, this message translates to:
  /// **'Ku celi codka'**
  String get audioRepeatSetting;

  /// audioRepeatHint
  ///
  /// In so, this message translates to:
  /// **'Ducadu way is-celinaysaa ilaa aad joojiso.'**
  String get audioRepeatHint;

  /// audioVolumeSetting
  ///
  /// In so, this message translates to:
  /// **'Heerka codka'**
  String get audioVolumeSetting;

  /// audioVolumeHint
  ///
  /// In so, this message translates to:
  /// **'Waxay la socotaa heerka codka taleefanka.'**
  String get audioVolumeHint;

  /// audioVolumeValue
  ///
  /// In so, this message translates to:
  /// **'{percent}%'**
  String audioVolumeValue(int percent);

  /// audioNeverAutoplay
  ///
  /// In so, this message translates to:
  /// **'Cod marna si toos ah uma bilaabmo. Riix “Dhageyso” si aad u dhageysato.'**
  String get audioNeverAutoplay;

  /// counterSoundSetting
  ///
  /// In so, this message translates to:
  /// **'Codka tiriyaha'**
  String get counterSoundSetting;

  /// counterSoundSettingHint
  ///
  /// In so, this message translates to:
  /// **'Cod gaaban marka la tiriyo. Wuu damsan yahay marka hore.'**
  String get counterSoundSettingHint;

  /// counterVibrateSetting
  ///
  /// In so, this message translates to:
  /// **'Gariirka tiriyaha'**
  String get counterVibrateSetting;

  /// counterVibrateSettingHint
  ///
  /// In so, this message translates to:
  /// **'Gariir yar marka la tiriyo.'**
  String get counterVibrateSettingHint;

  /// settingsAccessibility
  ///
  /// In so, this message translates to:
  /// **'Gaarsiinta'**
  String get settingsAccessibility;

  /// a11yLargeText
  ///
  /// In so, this message translates to:
  /// **'Qoraal weyn'**
  String get a11yLargeText;

  /// a11yLargeTextHint
  ///
  /// In so, this message translates to:
  /// **'Qoraalka app-ka oo dhan ayaa la weyneeyaa.'**
  String get a11yLargeTextHint;

  /// a11yHighContrast
  ///
  /// In so, this message translates to:
  /// **'Isbarbardhig sare'**
  String get a11yHighContrast;

  /// a11yHighContrastHint
  ///
  /// In so, this message translates to:
  /// **'Qoraalka, xuduudaha iyo badhamada ayaa la xoojiyaa.'**
  String get a11yHighContrastHint;

  /// a11yReduceMotion
  ///
  /// In so, this message translates to:
  /// **'Dhaqdhaqaaq yar'**
  String get a11yReduceMotion;

  /// a11yReduceMotionHint
  ///
  /// In so, this message translates to:
  /// **'Bog-u-gudubka iyo dhaqdhaqaaqa aan loo baahnayn waa la joojiyaa.'**
  String get a11yReduceMotionHint;

  /// a11ySystemMotionOn
  ///
  /// In so, this message translates to:
  /// **'Taleefankaagu wuxuu codsaday dhaqdhaqaaq yar, waana la raacayaa.'**
  String get a11ySystemMotionOn;

  /// a11yReadable
  ///
  /// In so, this message translates to:
  /// **'Akhris fudud'**
  String get a11yReadable;

  /// a11yReadableHint
  ///
  /// In so, this message translates to:
  /// **'Meel bannaan oo badan oo u dhexeysa sadarrada iyo qoraal madow.'**
  String get a11yReadableHint;

  /// settingsData
  ///
  /// In so, this message translates to:
  /// **'Maaraynta xogta'**
  String get settingsData;

  /// dataContentKept
  ///
  /// In so, this message translates to:
  /// **'Ficillada halkan waxay tirtiraan xogtaada oo keliya. Nuxurka diinta ee app-ka ku jira weligiis lama tirtiro.'**
  String get dataContentKept;

  /// Data management action titles.
  ///
  /// In so, this message translates to:
  /// **'{action, select, search{Tirtir taariikhda raadinta} bookmarks{Tirtir waxa la kaydiyay} checklist{Dib u deji liiska safarka} learning{Dib u deji horumarka barashada} ritual{Dib u deji horumarka cibaadada} preferences{Soo celi dejinta caadiga ah} other{}}'**
  String dataAction(String action);

  /// What each data action removes.
  ///
  /// In so, this message translates to:
  /// **'{action, select, search{Raadintii u dambeysay ayaa laga tirtirayaa qalabkan.} bookmarks{Dhammaan waxa aad kaydisay ayaa laga saarayaa liiska. Nuxurka laftiisa lama taabanayo.} checklist{Calaamadaha liiska safarka ayaa laga qaadayaa. Shayada aad ku dartay way sii jiraan.} learning{Tallaabooyinka aad akhriday ama baratay ee Habka Barashada ayaa la tirtirayaa.} ritual{Hagayaasha tallaabo-tallaabada ah (kuwa socda iyo kuwa dhammaaday) iyo tiriyeyaasha Dawaafka iyo Saciga ayaa la tirtirayaa.} preferences{Muuqaalka, cabbirka qoraalka, gaarsiinta, codka iyo jawaab-celinta tiriyaha ayaa dib loogu celinayaa sidii hore. Luqadda, waxa la kaydiyay iyo horumarkaagu way sii jiraan.} other{}}'**
  String dataActionBody(String action);

  /// dataCannotUndo
  ///
  /// In so, this message translates to:
  /// **'Tan lagama noqon karo.'**
  String get dataCannotUndo;

  /// dataConfirm
  ///
  /// In so, this message translates to:
  /// **'{action, select, preferences{Soo celi} other{Tirtir}}'**
  String dataConfirm(String action);

  /// dataDone
  ///
  /// In so, this message translates to:
  /// **'Waa la sameeyay.'**
  String get dataDone;

  /// settingsAboutSection
  ///
  /// In so, this message translates to:
  /// **'Ku saabsan'**
  String get settingsAboutSection;

  /// aboutAppVersion
  ///
  /// In so, this message translates to:
  /// **'Nooca app-ka: {version}'**
  String aboutAppVersion(String version);

  /// aboutAppBody
  ///
  /// In so, this message translates to:
  /// **'Hage offline ah oo tallaabo-tallaabo u sharaxa Xajka iyo Cumrada, ducooyinka, daliilada iyo axkaamta, Af-Soomaali, Ingiriisi iyo Carabi.'**
  String get aboutAppBody;

  /// aboutSources
  ///
  /// In so, this message translates to:
  /// **'Ilaha diinta'**
  String get aboutSources;

  /// aboutVerification
  ///
  /// In so, this message translates to:
  /// **'Xaqiijinta nuxurka'**
  String get aboutVerification;

  /// aboutAcknowledgments
  ///
  /// In so, this message translates to:
  /// **'Codadka, sawirrada iyo farta'**
  String get aboutAcknowledgments;

  /// aboutLicenses
  ///
  /// In so, this message translates to:
  /// **'Shatiyada software-ka furan'**
  String get aboutLicenses;

  /// sourcesIntro
  ///
  /// In so, this message translates to:
  /// **'Kuwani waa ilaha uu nuxurka app-ku tixraacayo, sida ay ugu qoran yihiin xogta app-ka. Il kasta xaaladdeeda dib-u-eegista ayaa la tusayaa.'**
  String get sourcesIntro;

  /// sourcesEmpty
  ///
  /// In so, this message translates to:
  /// **'Il la tusi karo ma jirto. Ilaha weli lama ansixin, mana muuqdaan noocan.'**
  String get sourcesEmpty;

  /// verifyStatusTitle
  ///
  /// In so, this message translates to:
  /// **'Xaaladda hadda'**
  String get verifyStatusTitle;

  /// verifyStatusBody
  ///
  /// In so, this message translates to:
  /// **'Nuxurka diinta ee app-kan weli waa qabyo. Ma uusan hubin, mana ansixin guddi culimo ah oo u qalma. Qoraal kasta oo aan la ansixin waxaa lagu calaamadeeyaa “Qabyo — lama hubin”, nooca dadweynaha loo daabacayana lama tusayo ilaa la ansixiyo.'**
  String get verifyStatusBody;

  /// verifyApprovedCount
  ///
  /// In so, this message translates to:
  /// **'La ansixiyay: {approved} ka mid ah {total}'**
  String verifyApprovedCount(int approved, int total);

  /// verifyReviewerCount
  ///
  /// In so, this message translates to:
  /// **'Dib-u-eegayaasha la diiwaangeliyay: {count}'**
  String verifyReviewerCount(int count);

  /// verifyProcessTitle
  ///
  /// In so, this message translates to:
  /// **'Sida loo ansixiyo'**
  String get verifyProcessTitle;

  /// verifyProcessBody
  ///
  /// In so, this message translates to:
  /// **'Qoraal kasta wuxuu u baahan yahay dib-u-eegis iyo ansixin ka timaadda dib-u-eegayaal u qalma, kuwaas oo lagu diiwaangeliyo xogta app-ka. App-ku isma ansixiyo, mana sheegto ansixin aan dhicin.'**
  String get verifyProcessBody;

  /// ackIllustrationsTitle
  ///
  /// In so, this message translates to:
  /// **'Sawirrada waxbarashada'**
  String get ackIllustrationsTitle;

  /// ackIllustrationsCount
  ///
  /// In so, this message translates to:
  /// **'{count} sawir'**
  String ackIllustrationsCount(int count);

  /// ackAudioTitle
  ///
  /// In so, this message translates to:
  /// **'Codadka ducooyinka'**
  String get ackAudioTitle;

  /// ackAudioNone
  ///
  /// In so, this message translates to:
  /// **'Weli cod duco ah kuma jiro app-ka. Marka cod lagu daro, akhriyaha iyo shatigiisa halkan ayaa lagu qori doonaa.'**
  String get ackAudioNone;

  /// ackAudioCount
  ///
  /// In so, this message translates to:
  /// **'{count} cod'**
  String ackAudioCount(int count);

  /// ackFontsTitle
  ///
  /// In so, this message translates to:
  /// **'Farta'**
  String get ackFontsTitle;

  /// ackFontsBody
  ///
  /// In so, this message translates to:
  /// **'IBM Plex Sans Arabic iyo Amiri, shatiga SIL Open Font License 1.1.'**
  String get ackFontsBody;

  /// privacyIntro
  ///
  /// In so, this message translates to:
  /// **'Siyaasaddan waxay sharraxaysaa sida app-ku u maareeyo xogta. Waxay ku saleysan tahay sida app-ka loo dhisay.'**
  String get privacyIntro;

  /// privacyNoAdsTitle
  ///
  /// In so, this message translates to:
  /// **'Xayeysiis ma jiro'**
  String get privacyNoAdsTitle;

  /// privacyNoAdsBody
  ///
  /// In so, this message translates to:
  /// **'App-ku ma muujiyo xayeysiis, mana la wadaago xog shirkado xayeysiis.'**
  String get privacyNoAdsBody;

  /// privacyNoLocationTitle
  ///
  /// In so, this message translates to:
  /// **'Goobta lama raadraaco'**
  String get privacyNoLocationTitle;

  /// privacyNoLocationBody
  ///
  /// In so, this message translates to:
  /// **'App-ku ma isticmaalo GPS, mana weydiisto goobtaada.'**
  String get privacyNoLocationBody;

  /// privacyStoredTitle
  ///
  /// In so, this message translates to:
  /// **'Waxa qalabkan lagu kaydiyo'**
  String get privacyStoredTitle;

  /// privacyStoredBody
  ///
  /// In so, this message translates to:
  /// **'Luqadda iyo dejintaada, waxa aad kaydisay, raadintii u dambeysay, liiska safarka, horumarka barashada iyo hagaha, iyo tiriyeyaasha Dawaafka iyo Saciga. App-ku xogtan meelna uma diro; kaydka taleefankaaga, haddii aad shiday, wuu koobiyeyn karaa.'**
  String get privacyStoredBody;

  /// privacyDeleteTitle
  ///
  /// In so, this message translates to:
  /// **'Sida xogta loo tirtiro'**
  String get privacyDeleteTitle;

  /// privacyDeleteBody
  ///
  /// In so, this message translates to:
  /// **'Dejinta → Maaraynta xogta, ama ka saar app-ka taleefanka.'**
  String get privacyDeleteBody;

  /// privacyChangesTitle
  ///
  /// In so, this message translates to:
  /// **'Isbeddellada'**
  String get privacyChangesTitle;

  /// privacyChangesBody
  ///
  /// In so, this message translates to:
  /// **'Haddii app-ku bilaabo isticmaal internet ama xog cusub, siyaasaddan waa la cusboonaysiin doonaa kahor.'**
  String get privacyChangesBody;

  /// settingsOn
  ///
  /// In so, this message translates to:
  /// **'Shidan'**
  String get settingsOn;

  /// settingsOff
  ///
  /// In so, this message translates to:
  /// **'Dansan'**
  String get settingsOff;

  /// placesTitle
  ///
  /// In so, this message translates to:
  /// **'Goobaha la booqdo'**
  String get placesTitle;

  /// placesCityMakkah
  ///
  /// In so, this message translates to:
  /// **'Makka'**
  String get placesCityMakkah;

  /// placesCityMadinah
  ///
  /// In so, this message translates to:
  /// **'Madiina'**
  String get placesCityMadinah;

  /// placesCityCount
  ///
  /// In so, this message translates to:
  /// **'{count} goobood'**
  String placesCityCount(String count);

  /// placesCitiesSection
  ///
  /// In so, this message translates to:
  /// **'Magaalooyinka'**
  String get placesCitiesSection;

  /// placesToolsSection
  ///
  /// In so, this message translates to:
  /// **'Khariidado iyo qalab'**
  String get placesToolsSection;

  /// placesCategoriesTitle
  ///
  /// In so, this message translates to:
  /// **'Qaybaha'**
  String get placesCategoriesTitle;

  /// placesAll
  ///
  /// In so, this message translates to:
  /// **'Dhammaan'**
  String get placesAll;

  /// placesCatMosque
  ///
  /// In so, this message translates to:
  /// **'Masaajid'**
  String get placesCatMosque;

  /// placesCatHistorical
  ///
  /// In so, this message translates to:
  /// **'Goobo taariikhi ah'**
  String get placesCatHistorical;

  /// placesCatRitual
  ///
  /// In so, this message translates to:
  /// **'Goobaha cibaadada Xajka'**
  String get placesCatRitual;

  /// placesCatMiqat
  ///
  /// In so, this message translates to:
  /// **'Miiqaadyada'**
  String get placesCatMiqat;

  /// placesCatCemetery
  ///
  /// In so, this message translates to:
  /// **'Qabuuraha'**
  String get placesCatCemetery;

  /// placesCatServices
  ///
  /// In so, this message translates to:
  /// **'Adeegyada muhiimka ah'**
  String get placesCatServices;

  /// placesNearby
  ///
  /// In so, this message translates to:
  /// **'Goobaha kuu dhow'**
  String get placesNearby;

  /// placesSaved
  ///
  /// In so, this message translates to:
  /// **'Goobaha la keydiyay'**
  String get placesSaved;

  /// placesVisited
  ///
  /// In so, this message translates to:
  /// **'Goobaha la booqday'**
  String get placesVisited;

  /// placesPlan
  ///
  /// In so, this message translates to:
  /// **'Liiskayga booqashada'**
  String get placesPlan;

  /// placesSearchHint
  ///
  /// In so, this message translates to:
  /// **'Raadi goob'**
  String get placesSearchHint;

  /// placesSearchTitle
  ///
  /// In so, this message translates to:
  /// **'Raadi goobaha'**
  String get placesSearchTitle;

  /// placesNoResults
  ///
  /// In so, this message translates to:
  /// **'Wax goob ah lama helin.'**
  String get placesNoResults;

  /// placesListView
  ///
  /// In so, this message translates to:
  /// **'Liis'**
  String get placesListView;

  /// placesMapView
  ///
  /// In so, this message translates to:
  /// **'Khariidad'**
  String get placesMapView;

  /// placesViewDetails
  ///
  /// In so, this message translates to:
  /// **'Faahfaahin'**
  String get placesViewDetails;

  /// placesDirections
  ///
  /// In so, this message translates to:
  /// **'Jihada'**
  String get placesDirections;

  /// placesSave
  ///
  /// In so, this message translates to:
  /// **'Keydi'**
  String get placesSave;

  /// placesUnsave
  ///
  /// In so, this message translates to:
  /// **'La keydiyay'**
  String get placesUnsave;

  /// placesViewOnMap
  ///
  /// In so, this message translates to:
  /// **'Ku eeg khariidadda'**
  String get placesViewOnMap;

  /// placesShare
  ///
  /// In so, this message translates to:
  /// **'Koobiyee goobta'**
  String get placesShare;

  /// placesShareCopied
  ///
  /// In so, this message translates to:
  /// **'Goobta waa la koobiyeeyay. Waad la wadaagi kartaa.'**
  String get placesShareCopied;

  /// placesAddPlan
  ///
  /// In so, this message translates to:
  /// **'Ku dar liiskayga'**
  String get placesAddPlan;

  /// placesRemovePlan
  ///
  /// In so, this message translates to:
  /// **'Ka saar liiskayga'**
  String get placesRemovePlan;

  /// placesMarkVisited
  ///
  /// In so, this message translates to:
  /// **'Waan booqday'**
  String get placesMarkVisited;

  /// placesUnmarkVisited
  ///
  /// In so, this message translates to:
  /// **'La booqday ✓'**
  String get placesUnmarkVisited;

  /// placesVisitNote
  ///
  /// In so, this message translates to:
  /// **'Booqashadu saamayn kuma laha horumarka Xajka ama Cumrada.'**
  String get placesVisitNote;

  /// placesEmptySaved
  ///
  /// In so, this message translates to:
  /// **'Weli goob ma keydin.'**
  String get placesEmptySaved;

  /// placesEmptyVisited
  ///
  /// In so, this message translates to:
  /// **'Weli goob lama calaamadin \"la booqday\".'**
  String get placesEmptyVisited;

  /// placesSectionLocation
  ///
  /// In so, this message translates to:
  /// **'Goobta'**
  String get placesSectionLocation;

  /// placesSectionHistory
  ///
  /// In so, this message translates to:
  /// **'Taariikhda'**
  String get placesSectionHistory;

  /// placesSectionSignificance
  ///
  /// In so, this message translates to:
  /// **'Muhiimadda'**
  String get placesSectionSignificance;

  /// placesSectionGuidance
  ///
  /// In so, this message translates to:
  /// **'Hagitaan'**
  String get placesSectionGuidance;

  /// placesSectionReferences
  ///
  /// In so, this message translates to:
  /// **'Tixraacyo'**
  String get placesSectionReferences;

  /// placesSectionAccess
  ///
  /// In so, this message translates to:
  /// **'Gaaritaanka'**
  String get placesSectionAccess;

  /// placesSectionPhoto
  ///
  /// In so, this message translates to:
  /// **'Sawirka'**
  String get placesSectionPhoto;

  /// placesGuidanceSunnah
  ///
  /// In so, this message translates to:
  /// **'Waxa sunnada ku sugan'**
  String get placesGuidanceSunnah;

  /// placesGuidanceEtiquette
  ///
  /// In so, this message translates to:
  /// **'Edebta'**
  String get placesGuidanceEtiquette;

  /// placesGuidanceMistake
  ///
  /// In so, this message translates to:
  /// **'Khaladaad iyo fahan qaldan'**
  String get placesGuidanceMistake;

  /// placesGuidanceSafety
  ///
  /// In so, this message translates to:
  /// **'Badbaadada'**
  String get placesGuidanceSafety;

  /// placesNoSpecialWorship
  ///
  /// In so, this message translates to:
  /// **'Ma jiro caddeyn sugan oo sheegaysa fadli gaar ah ama cibaado gaar ah oo booqashada goobtan leh.'**
  String get placesNoSpecialWorship;

  /// placesNotRequired
  ///
  /// In so, this message translates to:
  /// **'Booqashadu shardi uma aha Xajka ama Cumrada.'**
  String get placesNotRequired;

  /// placesClassRitual
  ///
  /// In so, this message translates to:
  /// **'Goob cibaadada Xajka ama Cumrada'**
  String get placesClassRitual;

  /// placesClassSunnah
  ///
  /// In so, this message translates to:
  /// **'Booqasho sunnada ku sugan'**
  String get placesClassSunnah;

  /// placesClassHistorical
  ///
  /// In so, this message translates to:
  /// **'Goob taariikhi ah, cibaado gaar ah ma leh'**
  String get placesClassHistorical;

  /// placesClassService
  ///
  /// In so, this message translates to:
  /// **'Goob adeeg'**
  String get placesClassService;

  /// placesCoordinates
  ///
  /// In so, this message translates to:
  /// **'Isku-duwayaasha: {coords}'**
  String placesCoordinates(String coords);

  /// placesCoordSource
  ///
  /// In so, this message translates to:
  /// **'Isha goobta: OpenStreetMap (ODbL)'**
  String get placesCoordSource;

  /// placesPhotoCredit
  ///
  /// In so, this message translates to:
  /// **'Sawir: {author} · {license} · Wikimedia Commons'**
  String placesPhotoCredit(String author, String license);

  /// placesNoPhoto
  ///
  /// In so, this message translates to:
  /// **'Sawir shati leh lama helin'**
  String get placesNoPhoto;

  /// placesDistance
  ///
  /// In so, this message translates to:
  /// **'{distance} · xariiq toos ah'**
  String placesDistance(String distance);

  /// placesMeters
  ///
  /// In so, this message translates to:
  /// **'{value} m'**
  String placesMeters(String value);

  /// placesKm
  ///
  /// In so, this message translates to:
  /// **'{value} km'**
  String placesKm(String value);

  /// placesStraightLineNote
  ///
  /// In so, this message translates to:
  /// **'Masaafadu waa xariiq toos ah, ma aha jidka lugta. Jidka dhabta ahi wuu ka dheeraan karaa.'**
  String get placesStraightLineNote;

  /// placesReferenceQuran
  ///
  /// In so, this message translates to:
  /// **'Qur\'aanka {ref}'**
  String placesReferenceQuran(String ref);

  /// placesReferenceHadith
  ///
  /// In so, this message translates to:
  /// **'{collection}, lambar {number} (la hubiyo)'**
  String placesReferenceHadith(String collection, String number);

  /// placesCollectionName
  ///
  /// In so, this message translates to:
  /// **'{name, select, bukhari{Saxiix al-Bukhaari} muslim{Saxiix Muslim} tirmidhi{Sunan at-Tirmidhi} abu_dawud{Sunan Abii Daawuud} ibn_majah{Sunan Ibn Maajah} other{{name}}}'**
  String placesCollectionName(String name);

  /// placesBookName
  ///
  /// In so, this message translates to:
  /// **'{name, select, ibn_saad{Ibn Sacd, at-Tabaqaat al-Kubraa (la hubiyo)} ibn_hisham{Ibn Hishaam, as-Siirah an-Nabawiyyah (la hubiyo)} other{{name}}}'**
  String placesBookName(String name);

  /// placesLastVerified
  ///
  /// In so, this message translates to:
  /// **'Xogta goobta: {date}'**
  String placesLastVerified(String date);

  /// mapTitle
  ///
  /// In so, this message translates to:
  /// **'Khariidadaha offline'**
  String get mapTitle;

  /// mapAreaName
  ///
  /// In so, this message translates to:
  /// **'{area, select, makkah{Makka} mina{Mina} muzdalifah{Muzdalifa} arafat{Carafaad} madinah{Madiina} other{{area}}}'**
  String mapAreaName(String area);

  /// mapZoomIn
  ///
  /// In so, this message translates to:
  /// **'Weyneey'**
  String get mapZoomIn;

  /// mapZoomOut
  ///
  /// In so, this message translates to:
  /// **'Yaree'**
  String get mapZoomOut;

  /// mapMyLocation
  ///
  /// In so, this message translates to:
  /// **'Xarumee goobtayda'**
  String get mapMyLocation;

  /// mapAttribution
  ///
  /// In so, this message translates to:
  /// **'© OpenStreetMap contributors (ODbL) · xogta {date}'**
  String mapAttribution(String date);

  /// mapOfflineWarning
  ///
  /// In so, this message translates to:
  /// **'Khariidaddu ma muujinayso xiritaanka ku-meel-gaarka ah, nidaamka isku-buuqa Xajka iyo meelaha la xiray. Raac tilmaamaha maamulka.'**
  String get mapOfflineWarning;

  /// mapOutsideArea
  ///
  /// In so, this message translates to:
  /// **'Goobtaadu waxay ka baxsan tahay khariidaddan.'**
  String get mapOutsideArea;

  /// mapShowServices
  ///
  /// In so, this message translates to:
  /// **'Adeegyada'**
  String get mapShowServices;

  /// serviceType
  ///
  /// In so, this message translates to:
  /// **'{type, select, hospital{Isbitaal} clinic{Rug caafimaad} pharmacy{Farmashiye} wudu{Meel weysa} restroom{Musqul} zamzam{Biyaha Zamzam} bus{Boosteejo bas} transport{Saldhig gaadiid} emergency{Gurmad degdeg ah} other{Adeeg}}'**
  String serviceType(String type);

  /// servicesAll
  ///
  /// In so, this message translates to:
  /// **'Dhammaan adeegyada'**
  String get servicesAll;

  /// servicesLastVerified
  ///
  /// In so, this message translates to:
  /// **'Xogta OpenStreetMap ee {date}. Goobaha lama hubin; ma sheegayno in adeeg hadda furan yahay.'**
  String servicesLastVerified(String date);

  /// servicesNearestFirst
  ///
  /// In so, this message translates to:
  /// **'Kuwa ugu dhow ayaa ugu horreeya'**
  String get servicesNearestFirst;

  /// servicesUnnamed
  ///
  /// In so, this message translates to:
  /// **'{type} (magac la\'aan)'**
  String servicesUnnamed(String type);

  /// servicesGender
  ///
  /// In so, this message translates to:
  /// **'{gender, select, men{Ragga} women{Haweenka} other{}}'**
  String servicesGender(String gender);

  /// servicesShowing
  ///
  /// In so, this message translates to:
  /// **'{shown} ka mid ah {total}'**
  String servicesShowing(String shown, String total);

  /// servicesShowMore
  ///
  /// In so, this message translates to:
  /// **'Tus kuwo kale'**
  String get servicesShowMore;

  /// locationTitle
  ///
  /// In so, this message translates to:
  /// **'Goobta iyo GPS'**
  String get locationTitle;

  /// locationStatusOff
  ///
  /// In so, this message translates to:
  /// **'GPS-ka taleefanku waa dansan yahay.'**
  String get locationStatusOff;

  /// locationStatusDenied
  ///
  /// In so, this message translates to:
  /// **'Ogolaanshaha goobta lama bixin.'**
  String get locationStatusDenied;

  /// locationStatusDeniedForever
  ///
  /// In so, this message translates to:
  /// **'Ogolaanshaha goobta waa la xiray; ka beddel dejinta taleefanka.'**
  String get locationStatusDeniedForever;

  /// locationStatusWaiting
  ///
  /// In so, this message translates to:
  /// **'Waxaa la sugayaa calaamadda GPS…'**
  String get locationStatusWaiting;

  /// locationStatusReady
  ///
  /// In so, this message translates to:
  /// **'Goobtaada waa la helay (sax ilaa ±{accuracy} m).'**
  String locationStatusReady(String accuracy);

  /// locationStatusUnsupported
  ///
  /// In so, this message translates to:
  /// **'Qalabkan goob ma bixin karo.'**
  String get locationStatusUnsupported;

  /// locationStatusStale
  ///
  /// In so, this message translates to:
  /// **'Goobta ugu dambeysay waa duug; waxaa la sugayaa mid cusub.'**
  String get locationStatusStale;

  /// locationAccuracyLow
  ///
  /// In so, this message translates to:
  /// **'Saxnaantu waa hoose; masaafaduhu waa qiyaas.'**
  String get locationAccuracyLow;

  /// locationAllow
  ///
  /// In so, this message translates to:
  /// **'Oggolow goobta'**
  String get locationAllow;

  /// locationOpenSettings
  ///
  /// In so, this message translates to:
  /// **'Fur dejinta'**
  String get locationOpenSettings;

  /// locationTurnOn
  ///
  /// In so, this message translates to:
  /// **'Shid GPS-ka'**
  String get locationTurnOn;

  /// locationPrivacy
  ///
  /// In so, this message translates to:
  /// **'Goobtaada waxaa loo isticmaalaa taleefanka gudihiisa oo keliya; meelna looma diro, lamana keydiyo.'**
  String get locationPrivacy;

  /// locationBrowseWithout
  ///
  /// In so, this message translates to:
  /// **'Waxaad weli daalacan kartaa dhammaan goobaha iyo khariidadaha adigoon goob bixin.'**
  String get locationBrowseWithout;

  /// locationOffline
  ///
  /// In so, this message translates to:
  /// **'GPS-ku internet uma baahna.'**
  String get locationOffline;

  /// directionsTitle
  ///
  /// In so, this message translates to:
  /// **'Jihada iyo masaafada'**
  String get directionsTitle;

  /// directionsBearing
  ///
  /// In so, this message translates to:
  /// **'{degrees}° laga bilaabo woqooyiga · {point}'**
  String directionsBearing(String degrees, String point);

  /// compassPoint
  ///
  /// In so, this message translates to:
  /// **'{point, select, n{Woqooyi} ne{Woqooyi-bari} e{Bari} se{Koonfur-bari} s{Koonfur} sw{Koonfur-galbeed} w{Galbeed} nw{Woqooyi-galbeed} other{}}'**
  String compassPoint(String point);

  /// directionsArrowNote
  ///
  /// In so, this message translates to:
  /// **'Fallaadhu waxay tilmaamaysaa jihada marka laga eego woqooyiga dhabta ah, ma aha jihada taleefanka.'**
  String get directionsArrowNote;

  /// directionsNoRoute
  ///
  /// In so, this message translates to:
  /// **'Jid lugeed oo la hubiyay lama hayo. Tani ma aha jid: waa jihada iyo masaafada xariiqda tooska ah.'**
  String get directionsNoRoute;

  /// directionsTo
  ///
  /// In so, this message translates to:
  /// **'Ilaa: {name}'**
  String directionsTo(String name);

  /// directionsFrom
  ///
  /// In so, this message translates to:
  /// **'Ka: goobtaada hadda'**
  String get directionsFrom;

  /// directionsNear
  ///
  /// In so, this message translates to:
  /// **'Waxaad u dhowdahay goobta.'**
  String get directionsNear;

  /// directionsNeedLocation
  ///
  /// In so, this message translates to:
  /// **'Si jihada loo muujiyo, waxaa loo baahan yahay goobtaada.'**
  String get directionsNeedLocation;

  /// hotelTitle
  ///
  /// In so, this message translates to:
  /// **'Hel hoteelkayga'**
  String get hotelTitle;

  /// hotelSaveTitle
  ///
  /// In so, this message translates to:
  /// **'Keydi goobta hoteelka'**
  String get hotelSaveTitle;

  /// hotelNone
  ///
  /// In so, this message translates to:
  /// **'Weli hoteel ma keydin.'**
  String get hotelNone;

  /// hotelAdd
  ///
  /// In so, this message translates to:
  /// **'Keydi hoteelkayga'**
  String get hotelAdd;

  /// hotelEdit
  ///
  /// In so, this message translates to:
  /// **'Wax ka beddel'**
  String get hotelEdit;

  /// hotelName
  ///
  /// In so, this message translates to:
  /// **'Magaca hoteelka'**
  String get hotelName;

  /// hotelNote
  ///
  /// In so, this message translates to:
  /// **'Qoraal (qol, dabaq, albaab)'**
  String get hotelNote;

  /// hotelUseGps
  ///
  /// In so, this message translates to:
  /// **'Isticmaal goobtayda hadda'**
  String get hotelUseGps;

  /// hotelLat
  ///
  /// In so, this message translates to:
  /// **'Loolka (latitude)'**
  String get hotelLat;

  /// hotelLng
  ///
  /// In so, this message translates to:
  /// **'Dhererka (longitude)'**
  String get hotelLng;

  /// hotelInvalidCoords
  ///
  /// In so, this message translates to:
  /// **'Geli isku-duwayaal sax ah.'**
  String get hotelInvalidCoords;

  /// hotelNameRequired
  ///
  /// In so, this message translates to:
  /// **'Geli magaca hoteelka.'**
  String get hotelNameRequired;

  /// hotelRemove
  ///
  /// In so, this message translates to:
  /// **'Tirtir hoteelka'**
  String get hotelRemove;

  /// hotelRemoveConfirm
  ///
  /// In so, this message translates to:
  /// **'Hoteelka la keydiyay ma la tirtiraa?'**
  String get hotelRemoveConfirm;

  /// hotelGpsUsed
  ///
  /// In so, this message translates to:
  /// **'Goobta GPS ayaa la isticmaalay (±{accuracy} m).'**
  String hotelGpsUsed(String accuracy);

  /// hotelLocalOnly
  ///
  /// In so, this message translates to:
  /// **'Xogta hoteelka waxay ku keydsan tahay taleefankan oo keliya; meelna looma diro.'**
  String get hotelLocalOnly;

  /// hotelSaved
  ///
  /// In so, this message translates to:
  /// **'Hoteelka waa la keydiyay.'**
  String get hotelSaved;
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
