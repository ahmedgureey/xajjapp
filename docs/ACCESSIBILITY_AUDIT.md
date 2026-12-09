# Accessibility Audit (Phase 16)

Date: 2026-12-09. Scope: every main screen of the app, with older and
first-time pilgrims in mind.

**Automated vs manual:** everything marked "automated" below ran as
Flutter widget tests on the development PC. **No manual test with
Android TalkBack or iOS VoiceOver, and no test on a physical device, has
been performed.** Those remain open (see the end).

## 1. Automated audit

`test/accessibility/screens_a11y_test.dart`: 24 main screens (Home,
Search, Saved, Settings, About, Privacy, guides list, Umrah, Hajj, a
Hajj guide, comparison, two step pages, Dua library, a dua, Tools, Tawaf
and Sa'i counters, checklist, progress, Guided Mode and a guided
session, a common mistake, an evidence page) in four appearances: light,
dark, light high contrast, dark high contrast. Each is checked against
Flutter's guidelines:

| Guideline | Meaning |
|---|---|
| `androidTapTargetGuideline` | tappable areas at least 48×48 dp |
| `iOSTapTargetGuideline` | at least 44×44 pt |
| `labeledTapTargetGuideline` | every tappable element has a label for screen readers |
| `textContrastGuideline` | text contrast 4.5:1 (3:1 for large text), measured from the rendered pixels |

Result after the fix below: **all 24 screens pass in all four
appearances.** The Settings screen has the same check in its own test
file, and earlier phases test their screens (tap targets, labels,
semantics of counters, progress and checklist).

### Issue found and fixed

| Screen | Problem | Fix |
|---|---|---|
| Home, "Xaj" / "Cumro" cards | White title on artwork measured 2.55:1 (the picture's light sand behind part of the text) | The dark scrim now covers the whole picture lightly (30 %, 50 % in high contrast) and fully near the title. Passes 3:1 for large text in every appearance. |

## 2. Requirement checklist

| Requirement | State | How it is met / checked |
|---|---|---|
| Large, readable type | met | body ≥ 18, secondary ≥ 14 (design system); text size up to 1.3× on top of the phone setting |
| 48 dp touch targets | met (automated) | theme minimum sizes; guideline test on 24 screens |
| Contrast | met (automated) | palette ratios tested since Phase 03; pixel contrast guideline; high contrast ≥ 7:1 for text |
| Clear labels | met (automated) | labelled-tap-target guideline; tooltips on icon buttons; Semantics labels on counters, cards and progress (earlier phases) |
| Simple navigation | met | four tabs, back button on every pushed page, no hidden gestures |
| Reduced distractions | met | no flashing, no autoplay, reduce motion option |
| One-handed use | partly | main actions are full-width buttons in the lower part; app bar actions (bookmark) are at the top |
| Outdoor readability | partly | high contrast option and high-contrast palette; not measured in sunlight |
| Increased system font size | met (automated) | all screens at 200 % on 320×568 in 3 languages and 2 themes without overflow; this phase adds Arabic + extra large + high contrast + readability |
| TalkBack / VoiceOver | **not tested on devices** | semantics tree checked in widget tests only |
| Icons, illustrations, counters labelled | met (automated) | illustrations carry alt text from the data; decorative icons excluded from semantics; counters announce count and total |
| Logical reading order | partly | layouts follow visual order (single column); not verified with a screen reader |
| Not colour alone | met | warnings use icon + text; completion uses check icon + text; draft status uses a text label; search highlights are bold + background |
| Reduced motion | met (automated) | setting and system flag both remove page transitions and set `disableAnimations` |
| RTL | met (automated) | Arabic switches every screen to RTL; directions of rites and illustrations are not mirrored |

## 3. What was not done

- No manual TalkBack (Android) or VoiceOver (iOS) session.
- No physical device: haptics, real system font sizes, screen
  brightness outdoors, one-handed reach on large phones.
- No test with older users.

These should be done before release, with a short script per screen
(navigate by swipe, activate each control, check announcements).
