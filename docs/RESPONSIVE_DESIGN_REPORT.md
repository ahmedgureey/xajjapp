# Responsive Design Report — Phase 18

## 1. What was checked

| Check | How | Result |
|---|---|---|
| Small phones (320×568) to tablets (768×1024) | `test/l10n/screens_overflow_test.dart`: every screen, so / en / ar, light / dark, text 1.0× and 2.0× | No overflow |
| Design-system galleries at tablet size and 2.0× text | `test/design_system/showcase_test.dart` | No overflow |
| RTL (Arabic) | Same tests; RTL mirroring test | Mirrors correctly; the Umrah scene is deliberately not mirrored (Tawaf direction) |
| Phone 390×844, light and dark | Release web build, by eye | Correct (screenshots in `docs/screenshots/phase18/`) |
| Max content width on wide screens | `AppSizes.maxContentWidth` 640 | Unchanged, applied |

## 2. Phase 18 responsive changes

* **Xaj / Cumro cards**: the artwork band has a fixed height (112 px); the label band grows with the text, so long labels and 2.0× text never clip. The two cards share one row and stretch to the taller one.
* **Quick access grid**: column count still follows width and text scale (1–4 columns). All labels now share one scale, computed from the actual tile width.
* **Step page**: warnings moved up; layout rules unchanged.

## 3. Large Android phones and iPhones

Covered only by logical sizes in tests and the browser (320 to 1024 px wide).
No real Android phone, iPhone, notch or safe-area check was possible on this
machine; the app already uses `SafeArea` and the platform scaffolds.

## 4. Light / dark

Dark mode was checked by eye on Home. Contrast in all four palettes is tested.
The new `onSuccess` / `onError` roles fix a dark-mode contrast failure
(white on light green, about 1.95:1).

## 5. Remaining issues

* The Hajj scene shows only its lower part on narrow phones; confirm on devices.
* Real-device checks (Android small and large, iPhone with notch, landscape) belong in Phase 19.

## 6. Test results

`flutter test`: 606 passed. `flutter analyze`: no issues.

## 7. Readiness for Phase 19

Ready once approved. The Phase 17 religious review stays pending; this phase does
not approve any content.
