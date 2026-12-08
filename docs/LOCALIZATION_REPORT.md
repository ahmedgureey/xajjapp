# Hagaha Xajka iyo Cumrada — Localization Report

Phase 04 deliverable (2026-12-08). Covers the language system, RTL support, language persistence and the tests behind them.

Status: **complete, waiting for approval.** Phase 05 has not started.

---

## 1. Summary

| Item | State |
|---|---|
| Languages | Soomaali (default), English, العربية |
| Infrastructure | Flutter `gen-l10n` with ARB files, generated `AppLocalizations` |
| Offline | All strings compiled into the app; no translation API or network |
| Instant switching | Yes, no restart; the current screen stays open |
| Persistence | `shared_preferences`, key `settings.v1`, restored before the first frame |
| RTL | Arabic switches the whole UI to RTL; ritual illustrations do not mirror |
| Hard-coded UI text | None left in app screens (checked by a test) |
| Tests | 119 passing (`flutter test`), `flutter analyze` clean |

---

## 2. Architecture

```
lib/l10n/
  app_so.arb                 template (Somali) — every key has a description
  app_en.arb                 English
  app_ar.arb                 Arabic
  l10n.dart                  delegates list + context.l10n extension
  somali_fallback_localizations.dart
  generated/                 output of flutter gen-l10n (committed)
l10n.yaml                    gen-l10n config
lib/core/constants/app_locales.dart   supported locales, native names
lib/core/state/settings_controller.dart  current locale, saves it
lib/shared/widgets/language_selector.dart  language picker
```

- **Two kinds of text, kept apart:**
  1. **UI text** (buttons, titles, labels, messages) lives in the ARB files and is compiled into Dart classes.
  2. **Religious content** (steps, evidence, duas, Quran, hadith, rulings) will live in local JSON files under `assets/` with per-language review status, as described in `CONTENT_MODEL.md`. No religious content is in the ARB files, and none was added in this phase.
- **Access:** widgets call `context.l10n.someKey`. There is no string lookup by name at runtime, so a missing key is a compile error, not a blank label.
- **Delegates** (`appLocalizationsDelegates`): app strings, then the Somali fallback delegates, then Flutter's Material, Cupertino and Widgets delegates.
- **Somali and Flutter's own widgets:** Flutter has no Somali strings for its own widgets (date picker, copy/paste menu, and so on). The Somali fallback delegates load the English Material and Cupertino strings for those, while text direction stays LTR. This affects only a few system labels.
- **App rebuild:** `HagahaApp` listens to `SettingsController`. Changing the locale rebuilds `MaterialApp.router` with the new `locale`. The router is kept, so the user stays on the same screen.

### 2.1 `l10n.yaml`

```yaml
arb-dir: lib/l10n
template-arb-file: app_so.arb
required-resource-attributes: true        # new: every key must have @key metadata
output-dir: lib/l10n/generated
output-localization-file: app_localizations.dart
output-class: AppLocalizations
nullable-getter: false
untranslated-messages-file: build/l10n_untranslated.json
```

---

## 3. Translation files and keys

78 keys in each of the three files. Current `build/l10n_untranslated.json`: `{}` (nothing missing).

### 3.1 Key naming

| Prefix | Meaning | Example |
|---|---|---|
| `screen…` | screen titles | `screenHajjTypes`, `screenStep(id)` |
| `nav…` | bottom navigation | `navHome` |
| `settings…`, `theme…`, `language…` | settings | `languageArabic` |
| `counter…`, `audio…`, `step…`, `progress…` | components | `counterReset`, `stepCount(count)` |
| `sample…`, `link…`, `placeholderNotice` | temporary placeholder screens (removed as screens are built) | `sampleDua` |
| `about…` | About screen | `aboutContentChannel(channel)` |
| plain words | shared actions and states | `back`, `retry`, `dialogCancel` |

### 3.2 Dynamic text, numbers, plurals, select

| Kind | Example key | Notes |
|---|---|---|
| Placeholders | `progressLabel(done, total, percent)` | typed `int` / `String` |
| Plural | `stepCount(count)`, `roundsLeft(count)` | Arabic uses `=0`, `=1`, `=2` (dual), `few` (3–10), `many` (11–99), `other` |
| Select | `hajjTypeTitle(type)` | `tamattu` / `qiran` / `ifrad`, with `other` fallback |
| Percent | `percentValue(percent)` | Arabic uses the Arabic percent sign `٪` |

**Digits:** all three languages use Western digits (0–9). This matches the reference design (which shows "3 / 14", "4 / 7" in Somali) and is common in Gulf Arabic apps. Eastern Arabic digits (٠–٩) can be added later if reviewers ask.

### 3.3 Missing-key detection during development

| Check | Where | When it fails |
|---|---|---|
| Key exists in code | Dart compiler | using a key that is not in the template |
| Key missing in `en`/`ar` | `gen-l10n` writes `build/l10n_untranslated.json`; test `every ARB file has every key` | a translation file lacks a key |
| Empty translation | `arb_consistency_test.dart` | a value is blank |
| Extra keys | `arb_consistency_test.dart` | a translation has a key the template does not |
| Lost placeholder | `arb_consistency_test.dart` | e.g. `{total}` missing in Arabic |
| Plural/select without `other` | `arb_consistency_test.dart` | ICU message incomplete |
| Arabic plural without dual | `arb_consistency_test.dart` | `=2{…}` missing |
| Description for translators | `required-resource-attributes` + test | template key without `@key.description` |
| Hard-coded UI text | `arb_consistency_test.dart` scans `lib/` | a literal string passed to `title:`, `label:`, `Text(…)`, etc. |

The hard-coded text scan skips generated code and the dev-only design showcase (`lib/features/dev/`). That screen is not in release builds and holds labelled sample content.

---

## 4. Languages and translation quality

| Code | Name shown | Direction | Fonts |
|---|---|---|---|
| `so` | Soomaali | LTR | IBM Plex Sans Arabic |
| `en` | English | LTR | IBM Plex Sans Arabic |
| `ar` | العربية | RTL | IBM Plex Sans Arabic (UI), Amiri (religious text) |

- Each language name appears in its own script and is tagged with its own locale, so it is shaped and read aloud correctly even inside another language's UI.
- **Somali:** natural, plain Somali for the UI. The common Islamic terms follow the reference design (Xaj, Cumro, Dawaaf, Saci, Daliil).
- **English:** plain English. Arabic terms keep a common transliteration (Tawaf, Sa'i, Tamattu').
- **Arabic:** Modern Standard Arabic, with standard terms (الطواف، السعي، حج التمتع/القِران/الإفراد، شوط/أشواط).
- **Religious texts:** none were written or translated in this phase. Quran and hadith will be shown only in their verified original Arabic, from the sources chosen in the content track. Translations of meaning come only from licensed, reviewed sources (`CONTENT_MODEL.md` §6).

---

## 5. RTL implementation

- `MaterialApp` gets `locale: ar`, and Flutter sets `Directionality.rtl` for the whole tree. Layouts use `EdgeInsetsDirectional`, `start`/`end` and `Row` order. A code scan found no `left`/`right` padding, `Alignment.centerLeft/Right` or `TextAlign.left/right` in app code.
- **Mirrored in Arabic:** screen layout, bottom navigation order, app bar back arrow, list chevrons (both use icons with `matchTextDirection`), cards and buttons, check marks, linear progress bars (fill from the right), dialogs, bottom sheets, search field and settings lists.
- **Never mirrored** (forced LTR or fixed):
  - `IllustrationContainer`: ritual illustrations, Tawaf and Sa'i directions, maps and diagrams. Mirroring could reverse the direction of Tawaf.
  - Audio seek bar and play/skip controls.
  - Counter number "4 / 7".
- **Arabic religious text** (`ArabicText`, `ArabicTextCard`, `EvidenceCard`) is always RTL with locale `ar`, even in Somali or English screens. Amiri renders Arabic diacritics (tashkeel).
- **Mixed text:** Somali or English sentences that contain Arabic words use the Unicode bidi algorithm inside the paragraph. A test renders mixed text in all three locales.

---

## 6. Language selection

`LanguageSelector` (`lib/shared/widgets/language_selector.dart`) reuses the Phase 03 `AppListCard`, so the look is unchanged: the selected row is filled green with a check, as in the reference.

- Each row: a round mark (`So`, `En`, `ع`) so a user can find their language by shape, the native name, and underneath the name in the current UI language (hidden when it would repeat).
- Tap → `SettingsController.setLocale` → the app rebuilds at once. No restart.
- Screen readers hear each row as a button, "selected" or not, in a single-choice group.
- Used on the Settings screen (S28) and the onboarding language screen (S02, still a placeholder; full onboarding comes in Phase 05).
- `AppListCard` gained two optional parameters: `titleLocale` and `isSingleChoice`. `AppSurface` gained `semanticSelected` and `inMutuallyExclusiveGroup`. Defaults keep every existing use unchanged. The theme rows in Settings now also use `isSingleChoice` and no longer show a chevron.

---

## 7. Language persistence

| Step | What happens |
|---|---|
| First launch | No stored settings → Somali (`AppSettings.defaults`) |
| User picks a language | `settings.v1` is written: `{"v":1,"locale":"ar","theme":"system"}` |
| App reopens | `bootstrap()` reads `settings.v1` synchronously before `runApp`, so the first frame is already in the saved language (no flash of Somali) |
| Damaged or unknown value | Falls back to Somali, field by field |

---

## 8. Tests

`flutter gen-l10n`, `dart format .`, `flutter analyze` (no issues) and `flutter test` (**119 passed, 0 failed**) were all run.

New in Phase 04:

| File | Covers |
|---|---|
| `test/l10n/arb_consistency_test.dart` | missing / empty / extra keys, placeholders, plural and select rules, descriptions, hard-coded text scan |
| `test/l10n/plurals_test.dart` | Somali, English and Arabic plural forms (incl. Arabic dual, few, many), select, percent |
| `test/l10n/language_switching_test.dart` | Somali on first launch; instant switch so → ar → en → so on the same screen; language survives a restart; onboarding picker; native and translated names; Arabic name tagged `ar`; selected state for screen readers; back arrow mirrors and moves to the right in Arabic; mixed Arabic and Latin text |
| `test/l10n/screens_overflow_test.dart` | all 22 routes × 3 languages × light and dark, on a 320×568 phone at 200% text: no overflow, no exception |

Existing tests that still cover localization:

- `localizations_test.dart`: Material, Cupertino and app strings load in all languages, correct direction.
- `showcase_test.dart`: every component, 3 languages × 3 screen sizes × 1.0x and 2.0x text.
- `components_test.dart`: illustrations stay LTR in Arabic; Arabic text is RTL; contrast and tap targets.
- `offline_guard_test.dart`: no network packages.

Manual check (web debug build, `localhost`): the Settings screen in Somali shows the new picker. Tapping العربية switched the whole screen to RTL at once: the nav order reversed, check marks and chevrons moved to the left, and the title changed.

---

## 9. Missing or unverified translations

| Item | State |
|---|---|
| All 78 UI keys | Translated in so / en / ar. None missing. |
| Somali UI text | Written by the developer; **pending review** by a Somali language reviewer (noted in `app_so.arb`). |
| Arabic UI text | Written by the developer in MSA; **pending review** by an Arabic reviewer. |
| Islamic terms in the UI | Hajj type names (`hajjTypeTitle`), Tawaf, Sa'i, round (شوط / wareeg): **pending religious and language review**. |
| Religious content (Quran, hadith, duas, evidence, rulings) | **None added.** Will come from verified sources. Items not approved for a language are excluded from production builds by the content validator (`CONTENT_MODEL.md` §6, §11). UI components show "QABYO — LAMA HUBIN" for unapproved content. |
| Placeholder-only keys (`sample…`, `link…`, `placeholderNotice`, `screenStep(id)`, …) | Temporary; removed as real screens are built. |
| Flutter's own widget strings in Somali | Fall back to English (Flutter has no Somali). |

---

## 10. Remaining blockers and limits

1. **Airplane mode on a real device was not tested** (no device or emulator was used in this phase). Offline behaviour is covered by design and by `offline_guard_test.dart`: the app has no network packages and makes no network calls, and all strings and fonts are bundled.
2. **TalkBack / VoiceOver** were not tested on a device. Semantics are checked by widget tests only.
3. **iOS** was not built (same as Phase 02/03).
4. **Language reviewers** (Somali, Arabic) and the religious board still have to approve the UI wording and terminology (§9).
5. The dev design showcase keeps its own labelled sample text in code; it is excluded from release builds.
6. Real Hajj/Umrah content and its translations depend on the content track (sources, licences, reviewers).
