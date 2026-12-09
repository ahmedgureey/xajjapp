# Performance Audit — Phase 18

All numbers below were measured on this development machine (Windows 11,
Flutter 3.47.7). None is estimated. The machine's load varied during the
session, so each comparison was made **in the same session, before and after**,
and fastest-of-N figures are given next to medians.

## 1. Tools available / not available

| Tool | Available |
|---|---|
| `flutter test` micro-benchmark (`test/performance/content_benchmark_test.dart`, new) | Yes |
| Release web build + browser first-frame timing | Yes |
| `flutter build apk --analyze-size` | Yes |
| Android device / emulator, Flutter DevTools on device, frame timing on device | **No** |
| iOS build / simulator (needs macOS) | **No** |

So rebuild counts and jank on a real phone were **not** profiled; the
rebuild findings come from code review.

## 2. Baseline (before changes)

### Content pipeline (µs, 11 runs, ~900 KiB of JSON)

| Stage | Fastest | Median |
|---|---|---|
| JSON decode | ~9,000 | — |
| Parse to models | ~3,000 | — |
| Snapshot + validate | ~2,000 | — |
| **Search index build** | **~220,000–227,000** | **~238,000–260,000** |
| One search query | ~10,000 | ~11,100 |

A probe showed `SearchText.words()` (RegExp split) took about 330 ms of index
work in total, the largest single cost.

### Web first frame (release build, iframe + `flutter-first-frame` event)

Session 1: [755, 1265, 1091, 1954, 1030, 1006, 999] ms, median ≈ 1,030 ms.

### Release APK

arm64, prod channel: **22,907,156 bytes**. See [ASSET_OPTIMIZATION_REPORT.md](ASSET_OPTIMIZATION_REPORT.md).

## 3. Findings

| # | Area | Finding |
|---|---|---|
| P1 | Search index | The Unicode RegExp tokenizer and the per-character normalization dominate index build time. Prefix scoring scanned word lists linearly (`any(startsWith)`). |
| P2 | Content load | The 21 content files were read one after another. |
| P3 | Home | The header verse future was rebuilt on every rebuild (also a UI flash). SVGs were decoded only when first painted (pop-in). |
| P4 | Startup | No artificial delay found: splash navigates in a post-frame callback; bootstrap reads only local preferences. Works with no network (all assets bundled; no network code). |
| P5 | Assets | Fonts are the biggest asset group (1.5 MB); one unused SVG; Amiri Bold used once. No audio recordings or raster images are bundled. |
| P6 | JSON | Decode is already cached per path and runs in an isolate for files over 200 KB; no change needed. |
| P7 | Lists | Lists are built eagerly (no `ListView.builder` / slivers). The longest lists (search results, dua lists, checklist) hold tens to a few hundred rows. Not changed in Phase 18, because there is no device profile showing a problem. Re-check on a low-end phone in Phase 19. |

Optimizations are in [PERFORMANCE_OPTIMIZATION_REPORT.md](PERFORMANCE_OPTIMIZATION_REPORT.md).
