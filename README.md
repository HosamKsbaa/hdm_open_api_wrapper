# HDM Open API Wrapper

A production-ready Flutter package that wraps `Dio` networking with lifecycle-safe UI loaders (`ApiButton`, `ApiSinglePage`, `ApiSingleWidget`, `ApiInfiniteList`, `ApiDataTable`), standardized global snackbars (`hdmMsg` / `HdmMsg`), converters, and pluggable logging (`HOAW.setLogger`).

---

## Features

- **Lifecycle-Safe Async Buttons (`ApiButton`)**: Automatically manages `idle`, `idleNotReady`, `loading`, `success`, and retryable `error` states, prevents duplicate taps while loading, and guards all post-`await` `setState` and `onSuccess` calls with `mounted`.
- **Single-Request Loaders (`ApiSinglePage`, `ApiSingleWidget`, `ApiBase`)**: Built-in loading, `Skeletonizer` shimmer (`fakeData`), empty, and retryable error states.
- **Infinite Pagination (`ApiInfiniteList` + `LoadMore`)**: Stores accumulated pages inside `State` (so parent rebuilds never wipe data), extracts each page once, supports `initialPageNumber`, custom `emptyWidget` / `errorWidget`, and safely handles unmounted responses.
- **Paginated Data Table (`ApiDataTable`)**: Dual table (`DataTable2`) and card view modes with local sorting, filtering, safe copying of unmodifiable response lists, and `ScaffoldMessenger.maybeOf` error handling.
- **Context-Free Snackbars (`hdmMsg` / `HdmMsg`)**: Global floating snackbars via `awesome_snackbar_content` and `HOAW.scaffoldMessengerKey`.
- **Safe Logging (`HdmLogger`)**: Route diagnostics to Talker, Crashlytics, or your own logger via `HOAW.setLogger` — safely falls back to `debugPrint` if uninitialized (never crashes).
- **Formatting & Sound Helpers**: `Converters` (currency/date formatting) and `SoundsController`.

---

## Installation

```yaml
dependencies:
  hdm_open_api_wrapper: ^0.2.0
```

Import everything through the single public barrel file:

```dart
import 'package:hdm_open_api_wrapper/hdm_open_api_wrapper.dart';
```

---

## Quick Start

### 1. Initialize in `main.dart`

```dart
void main() {
  // Optional: forward package logs to your preferred logger.
  HOAW.setLogger((message, mode, trace) {
    debugPrint('[${mode.name}] $message');
    if (trace != null) debugPrint('$trace');
  });

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      scaffoldMessengerKey: HOAW.scaffoldMessengerKey,
      home: const HomePage(),
    );
  }
}
```

### 2. `ApiButton` (Async Actions)

```dart
ApiButton<User>(
  requestFunction: () => api.createUser(request),
  responseValidator: (user) => user.id.isNotEmpty,
  onSuccess: (user) {
    hdmMsg.showSnackBar(
      title: 'Success',
      message: 'Created ${user.name}',
      contentType: ContentType.success,
    );
  },
  buttonStyle: ElevatedButton.styleFrom(
    minimumSize: const Size(double.infinity, 48),
  ),
  idleWidget: (style) => ElevatedButton(
    onPressed: null, // Handled internally by ApiButton
    style: style,
    child: const Text('Create Account'),
  ),
)
```

### 3. `ApiSinglePage` / `ApiSingleWidget`

```dart
ApiSinglePage<UserProfile>(
  requestFunction: () => api.fetchProfile(),
  fakeData: UserProfile.fake(), // Optional Skeletonizer placeholder
  child: (context, profile) => Text(profile.name),
)
```

Use `ApiSingleWidget` for compact inline sections inside an existing page.

### 4. `ApiInfiniteList` (Pagination)

```dart
ApiInfiniteList<PaginatedUsers, User>(
  requestFunction: (page, size) => api.fetchUsers(page: page, size: size),
  extractTheLIst: (response) => response.items,
  isFinished: (items) => items.length < 20,
  emptyWidget: const Center(child: Text('No users found')),
  listViewBuilder: (context, users) => ListView.builder(
    itemCount: users.length,
    itemBuilder: (context, index) => ListTile(title: Text(users[index].name)),
  ),
)
```

### 5. `ApiDataTable`

Requires `ScreenUtilInit` above it in the widget tree:

```dart
ApiDataTable<PaginatedUsers, User>(
  columns: const [
    ApiDataColumn(label: Text('Name')),
    ApiDataColumn(label: Text('Email')),
  ],
  fakeData: PaginatedUsers.fake(),
  requestFunction: (page, size) => api.fetchUsers(page: page, size: size),
  extractTheList: (res) => res.items,
  isFinished: (items) => items.length < 20,
  rowBuilder: (user) => DataRow(cells: [
    DataCell(Text(user.name)),
    DataCell(Text(user.email)),
  ]),
)
```

### 6. Global Snackbars (`hdmMsg` / `HdmMsg`)

```dart
hdmMsg.showSnackBar(
  title: 'Saved',
  message: 'Your changes have been applied.',
  contentType: ContentType.success, // success, warning, failure, help
);
```

---

## Usage Rules

1. Always import from the barrel file:
   `import 'package:hdm_open_api_wrapper/hdm_open_api_wrapper.dart';`
2. Attach `HOAW.scaffoldMessengerKey` to `MaterialApp.scaffoldMessengerKey` to enable `hdmMsg` / `HdmMsg`.
3. Prefer `hdmMsg` for new code (`HdmMsg` is kept as an identical backward-compatible alias).

---

## License

MIT License. See [LICENSE](LICENSE) for details.
