# Asset Optimization Report — Phase 18

Rule from the brief: remove only resources confirmed unused. All sizes were
measured from files or from `flutter build apk --analyze-size`.

## 1. Inventory (after)

| Folder | Files | Bytes |
|---|---|---|
| assets/data (JSON content) | 21 | 1,024,971 |
| assets/fonts | 4 | 1,148,728 |
| assets/images (SVG) | 44 | 165,999 |
| assets/icons (SVG) | 21 | 11,475 |
| assets/licenses | 2 | 8,936 |
| assets/audio | 6 (placeholders / manifest only) | 775 |

No raster images (PNG / JPG / WebP) and **no audio recordings** are bundled,
so there were no images or audio to recompress. All SVGs are small, the largest
under 20 KB.

## 2. Removed resources

| File | Bytes | Why it was safe |
|---|---|---|
| `assets/fonts/Amiri-Bold.ttf` | 403,996 | Its only use was the Home verse citation. That citation now uses the UI font. All Quran, dua and hadith Arabic uses Amiri **Regular**, which stays. |
| `assets/images/home/hero_kaaba.svg` | 12,512 | No reference in `lib`, `test`, `tool`, `assets/data`, platform folders or docs. |

A scan of every remaining asset name against `lib` and `assets/data` found
no other unused file.

## 3. Release size (arm64 APK, prod channel, `--analyze-size`)

| | Before | After |
|---|---|---|
| APK total | **22,907,156 bytes** (21.8 MB) | **22,713,952 bytes** (21.7 MB) |
| flutter_assets | 1 MB | 841 KB |
| package:xajjapp (AOT) | 816 KB | 821 KB |

Change: **−193,204 bytes**. The font removal saves about 400 KB uncompressed
(fonts compress well inside the APK). Code grew by 5 KB.

Web release folder: 46,395,561 → 45,977,938 bytes (−417,623).

## 4. Not done

* **Font subsetting** (Amiri Regular ~420 KB, IBM Plex Sans Arabic 3 weights ~727 KB). No subsetting tool (Python / fonttools) is installed on this machine. Subsetting the Latin and Arabic ranges could save several hundred KB more. Recommended later, with a check that every diacritic in the content still renders.
* Split per-ABI release (`--split-per-abi` or an app bundle) is a publishing choice for the release phase. The fat APK built earlier was about 48–51 MB.

## 5. Tests

All 606 tests pass after the removals.

## 6. Readiness for Phase 19

Ready once approved.
