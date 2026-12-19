## 0.2.0

* **Lifecycle safety (`ApiButton`, `ApiBase`, `ApiInfiniteList`)**:
  * Guard all post-`await` `setState` and `onSuccess` calls with `mounted` checks (fixes `setState() called after dispose()` crashes when navigating away mid-request).
  * Add double-tap guard in `ApiButton` to ignore taps while already loading.
  * Guard `ApiBase` retry callback with `mounted` and preserve original stack traces using `rethrow`.
* **Safe logging (`HdmLogger`)**:
  * Fall back to `debugPrint` when `HOAW.setLogger` has not been called instead of throwing an uncaught `Exception`.
  * Add `HdmLogger.isInitialized` and `@visibleForTesting HdmLogger.resetLogger()`.
  * Eliminate duplicate/triple error logging in `HDMHttpRequestsStates.setErr`, `ApiBase`, and `ApiInfiniteList`.
  * Invoke `onLoading` callback in `HDMHttpRequestsStates.setLoading()`.
  * Remove false-positive `runtimeType != T` warnings for generic subtypes such as `List<T>`.
* **Pagination & UI fixes (`ApiInfiniteList`, `LoadMore`, `ApiSinglePage`, `ApiDataTable`)**:
  * Move accumulated item list into `_ApiInfiniteListState` so parent rebuilds no longer wipe loaded pages.
  * Call `extractTheLIst` once per page instead of twice.
  * Add optional `emptyWidget` and `errorWidget` overrides to `ApiInfiniteList` and replace spinning empty states with proper empty placeholders.
  * Fix `initialPageNumber` check and scroll-extent guard in `ApiInfiniteList`.
  * Fix `LoadMore` mutating `SliverChildListDelegate.children` in place, remove unreachable branch in `_buildSliverList`, and handle `onLoadMore` exceptions cleanly.
  * Copy fetched items with `List<TItem>.from(...)` in `ApiDataTable` so unmodifiable/const lists do not throw on sort or pagination append; use `ScaffoldMessenger.maybeOf(context)`.
  * Fix Arabic retry label typo (`'المحاولة مرة أخرى'`).
* **Public exports & backward compatibility**:
  * Export `ApiBase`, `ApiSingleWidget`, and `LoadMore` (`source.dart`) from `lib/hdm_open_api_wrapper.dart`.
  * Restore `HdmMsg` as an identical alias for `hdmMsg`.
* **Package quality & docs**:
  * Remove unused dependencies (`fluttertoast`, `progress_state_button`, `talker_flutter`).
  * Add complete Dartdoc comments, `example/lib/main.dart`, updated `README.md`, and `.pubignore`.
  * Add comprehensive unit and widget tests in `test/hdm_open_api_wrapper_test.dart`.

## 0.1.7

* Rename internal source files to `snake_case` and add `ApiDataTable`.

## 0.1.6

* Add skeletonizer enhancements and internal loader refactors.

## 0.1.5

* Maintenance release published on pub.dev.

## 0.1.4

* Add documentation to loaders (`ApiInfiniteList`, `LoadMore`, `ApiButton`).

## 0.1.3

* Add `skeletonizer` support to loaders (`ApiSinglePage`, `ApiSingleWidget`, `ApiInfiniteList`).

## 0.1.2

* Remove `Response` wrapper from API signatures.
* `requestFunction` now returns `Future<ResponseObj>` directly.
* Remove `dio` dependency from public API where possible.

## 0.1.1

* Auto-incremented version.

## 0.1.0

* Accept HTTP status codes 200-300 (2xx responses) as successful.
