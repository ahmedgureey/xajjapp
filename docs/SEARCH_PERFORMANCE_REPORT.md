# Search Performance Report (Phase 15)

## Measurement actually performed

Test: `test/features/search_engine_test.dart`, "performance on this
machine". Development content, run with `flutter test` on the
development PC (Windows 11, Dart VM in JIT test mode). This was **not**
measured on a phone.

| Measure | Result |
|---|---|
| Records indexed | 319 |
| Index build (all records, 3 languages) | 145 ms |
| Average query, 10 queries × 20 rounds (Latin, Arabic, partial, no-result) | 5.69 ms |

An earlier exploratory run gave 154 ms to build and 3–13 ms per query.
The test asserts only loose limits (build under 2 s, query under 100 ms),
so a slower machine does not fail it.

## Design choices for speed and memory

- Built once per content snapshot (`Expando` cache), in memory, on first
  use: no build at app start, no storage.
- Each record keeps its normalized titles, title words, one normalized
  body string and its body words. No inverted index: at a few hundred
  records a linear scan is fast enough and simpler.
- Only the current language's page names (about 30) are added per query.
- Input is debounced (250 ms), so typing does not run a search per key.
- Previews and highlights are computed only for displayed results; the
  result list is built lazily (AppScrollPage).
- No new dependency.

## Not measured

- Release (AOT) builds and phones, especially low-end Android.
- Memory use (no profiler run). The index holds normalized copies of the
  text of 319 records (an estimate, not a measurement: well under a few
  MB).
- Frame timing while scrolling long result lists.
