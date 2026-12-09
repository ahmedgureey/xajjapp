# Performance Optimization Report — Phase 18

Findings refer to [PERFORMANCE_AUDIT.md](PERFORMANCE_AUDIT.md). All numbers were
measured; none is estimated.

## 1. Changes

| Finding | Change | Files |
|---|---|---|
| P1 | `SearchText`: code-unit mapping with an ASCII fast path; `normalize()` skips building the origin table; `words()` is a hand-written scanner (ASCII check first, cached Unicode RegExp only for non-ASCII). `SearchDoc` keeps sorted word lists, and prefix scoring uses binary search. | `lib/features/search/search_text.dart`, `search_index.dart` |
| P2 | Content files are read in parallel (`Future.wait`), still with one `ContentLoadFailure` per file. | `lib/core/content/content_repository.dart` |
| P3 | Header future kept across rebuilds; Home SVGs precached after the first frame; content load started after the first frame. | `home_screen.dart`, `asset_svg_icon.dart`, `splash_screen.dart` |
| P5 | Amiri Bold and an unused SVG removed (see the asset report). | assets, `pubspec.yaml` |

Correctness safeguards: `test/features/search_words_test.dart` (new) checks that
the new `words()` returns exactly what the old RegExp split returned, on
samples and on **every bundled content file**. Search hit count is unchanged
(436 for the benchmark queries), and all search tests pass.

## 2. Before / after

### Content pipeline (µs, same session, code switched with `git stash`)

| Stage | Before fastest / median | After fastest / median | Change |
|---|---|---|---|
| Search index build | ~220,000–227,000 / ~238,000–260,000 | ~63,000–67,000 / ~80,000–87,000 | **≈ 3.4× faster** |
| One query | ~10,000 / ~11,100 | ~7,700–8,100 / ~8,400–8,900 | ≈ 1.3× faster |
| Hits | 436 | 436 | same |

Final run with all changes: index 63,207 fastest / 86,754 median; query
8,287 / 10,763 (decode 12,729, parse 2,326, snapshot+validate 1,753 fastest).
That run was on a busier machine, which shows in the medians.

### Web first frame (release, same session, run back to back, 7 runs each)

| Build | Runs (ms) | Median |
|---|---|---|
| Before | 1354, 2239, 2479, 2750, 2290, 2158, 2020 | 2,239 |
| After | 1636, 2045, 1997, 2002, 2344, 1696, 1742 | 1,997 |

These times are higher than the session-1 baseline (≈ 1,030 ms) because the
machine was under more load. The difference between builds is within the noise,
so the honest conclusion is **no startup regression**, not a speed-up. This is
expected: the first frame is the splash, and the new precache and content
load run only after it.

### APK size

22,907,156 → 22,713,952 bytes (−193,204 bytes). See the asset report.

## 3. Animations and startup

No animation was added; existing ones still respect reduced motion. No delay was
added at startup. The app works in airplane mode: no network code, all content
bundled.

## 4. Tests

`flutter analyze`: no issues. `flutter test`: 606 passed. New tests:
`test/performance/content_benchmark_test.dart` (bounds: decode + parse +
snapshot < 2 s, query < 100 ms, hits > 0) and
`test/features/search_words_test.dart`.

## 5. Remaining issues

* No profiling on a real phone (rebuilds, jank, memory, cold start). Do this in Phase 19 on a low-end Android device.
* Lists are built eagerly (audit P7); measure on a device before changing.
* The search index is still built on the UI isolate on first search (now about 65–90 ms on this machine). This may be noticeable on low-end phones; consider building it in an isolate if device tests show jank.

## 6. Readiness for Phase 19

Ready once approved.
