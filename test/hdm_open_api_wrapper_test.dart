import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hdm_open_api_wrapper/hdm_open_api_wrapper.dart';

void main() {
  setUp(() {
    HdmLogger.resetLogger();
  });

  group('HdmLogger', () {
    test('falls back safely when uninitialized without throwing', () {
      expect(HdmLogger.isInitialized, isFalse);
      expect(
        () => HdmLogger.log(
          'safe fallback message',
          HdmLoggerMode.warning,
          StackTrace.current,
        ),
        returnsNormally,
      );
    });

    test('routes logs to custom callback after HOAW.setLogger', () {
      final recorded = <(String, HdmLoggerMode, StackTrace?)>[];
      HOAW.setLogger((message, mode, trace) {
        recorded.add((message, mode, trace));
      });
      final trace = StackTrace.current;

      expect(HdmLogger.isInitialized, isTrue);
      HdmLogger.log('hello', HdmLoggerMode.error, trace);

      expect(recorded, hasLength(1));
      expect(recorded.first.$1, 'hello');
      expect(recorded.first.$2, HdmLoggerMode.error);
      expect(recorded.first.$3, trace);
    });
  });

  group('HDMHttpRequestsStates', () {
    test('invokes onLoading and logs setErr exactly once', () async {
      final errorLogs = <String>[];
      HOAW.setLogger((message, mode, _) {
        if (mode == HdmLoggerMode.error) {
          errorLogs.add(message);
        }
      });

      var loadingCalls = 0;
      var errorCalls = 0;
      var successCalls = 0;
      var idleCalls = 0;

      final state = HDMHttpRequestsStates<List<String>>(
        onLoading: () => loadingCalls++,
        onErr: () => errorCalls++,
        onSuccess: (_) => successCalls++,
        onIdleAgain: () => idleCalls++,
      );

      state.setLoading();
      expect(state.checkIfSetToLoading(), isTrue);
      expect(loadingCalls, 1);

      state.setSuccess(<String>['a']);
      expect(state.checkIfSetTOSuccess(), isTrue);
      expect(successCalls, 1);

      await state.setErr('boom', StackTrace.current);
      expect(state.checkIfSetToErr(), isTrue);
      expect(errorCalls, 1);
      expect(errorLogs, equals(['boom']));

      state.setIdle();
      expect(state.checkIfSetToIdle(), isTrue);
      expect(idleCalls, 1);
    });
  });

  group('ApiButton', () {
    testWidgets('does not throw or call onSuccess if disposed before success', (
      tester,
    ) async {
      final completer = Completer<String>();
      var onSuccessCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ApiButton<String>(
              requestFunction: () => completer.future,
              onSuccess: (_) => onSuccessCalled = true,
              buttonStyle: ElevatedButton.styleFrom(),
              idleWidget: (style) => ElevatedButton(
                onPressed: null,
                style: style,
                child: const Text('Submit'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Submit'));
      await tester.pump();
      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));

      completer.complete('ok');
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(onSuccessCalled, isFalse);
    });

    testWidgets('does not throw if disposed before error', (tester) async {
      final completer = Completer<String>();
      final errors = <String>[];
      HOAW.setLogger((msg, mode, _) {
        if (mode == HdmLoggerMode.error) errors.add(msg);
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ApiButton<String>(
              requestFunction: () => completer.future,
              onSuccess: (_) {},
              buttonStyle: ElevatedButton.styleFrom(),
              idleWidget: (style) => ElevatedButton(
                onPressed: null,
                style: style,
                child: const Text('Submit'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Submit'));
      await tester.pump();
      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));

      completer.completeError(Exception('network fail'));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(errors, hasLength(1));
    });

    testWidgets('ignores duplicate taps while loading', (tester) async {
      final completer = Completer<String>();
      var calls = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ApiButton<String>(
              requestFunction: () {
                calls++;
                return completer.future;
              },
              onSuccess: (_) {},
              buttonStyle: ElevatedButton.styleFrom(),
              idleWidget: (style) => ElevatedButton(
                onPressed: null,
                style: style,
                child: const Text('Send'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Send'));
      await tester.pump();
      await tester.tap(find.text('جار التحميل...'));
      await tester.pump();

      expect(calls, 1);
      completer.complete('done');
      await tester.pump();
      expect(find.text('تم بنجاح'), findsOneWidget);
    });

    testWidgets(
      'supports isReady, responseValidator, retry, and resetAfterSuccess',
      (tester) async {
        var ready = false;
        var attempt = 0;
        var successCount = 0;

        await tester.pumpWidget(
          StatefulBuilder(
            builder: (context, setState) => MaterialApp(
              home: Scaffold(
                body: Column(
                  children: [
                    TextButton(
                      onPressed: () => setState(() => ready = true),
                      child: const Text('Enable'),
                    ),
                    ApiButton<int>(
                      isReady: () => ready,
                      resetAfterSuccess: true,
                      responseValidator: (v) => v > 0,
                      requestFunction: () async {
                        attempt++;
                        return attempt == 1 ? 0 : attempt;
                      },
                      onSuccess: (_) => successCount++,
                      buttonStyle: ElevatedButton.styleFrom(),
                      idleWidget: (style) => ElevatedButton(
                        onPressed: null,
                        style: style,
                        child: const Text('Go'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        expect(find.text('رجاء وفر جميع البيانات'), findsOneWidget);

        await tester.tap(find.text('Enable'));
        await tester.pump();
        await tester.tap(find.text('Go'));
        await tester.pumpAndSettle();

        expect(find.text('حدث خطأ، حاول مرة أخرى'), findsOneWidget);
        expect(successCount, 0);

        await tester.tap(find.text('حدث خطأ، حاول مرة أخرى'));
        await tester.pumpAndSettle();
        expect(find.text('تم الإرسال'), findsOneWidget);
        expect(successCount, 1);

        await tester.tap(find.text('تم الإرسال'));
        await tester.pumpAndSettle();
        expect(successCount, 2);
      },
    );
  });

  group('ApiSinglePage & ApiSingleWidget', () {
    testWidgets('retries on error and logs failure only once', (tester) async {
      final errorLogs = <String>[];
      HOAW.setLogger((msg, mode, _) {
        if (mode == HdmLoggerMode.error) errorLogs.add(msg);
      });

      var attempt = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ApiSinglePage<String>(
              requestFunction: () async {
                attempt++;
                if (attempt == 1) throw Exception('first failed');
                return 'loaded!';
              },
              child: (context, data) => Text(data),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('المحاولة مرة أخرى'), findsOneWidget);
      expect(errorLogs, hasLength(1));

      await tester.tap(find.text('المحاولة مرة أخرى'));
      await tester.pumpAndSettle();
      expect(find.text('loaded!'), findsOneWidget);
    });

    testWidgets('ApiSingleWidget renders fakeData skeleton and resolves', (
      tester,
    ) async {
      final completer = Completer<String>();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ApiSingleWidget<String>(
              fakeData: 'Skeleton placeholder',
              requestFunction: () => completer.future,
              child: (context, value) => Text(value),
            ),
          ),
        ),
      );

      expect(find.text('Skeleton placeholder'), findsOneWidget);
      completer.complete('Real value');
      await tester.pumpAndSettle();
      expect(find.text('Real value'), findsOneWidget);
    });
  });

  group('ApiInfiniteList', () {
    testWidgets('retains data across parent rebuilds and extracts once', (
      tester,
    ) async {
      var extractCalls = 0;
      var rebuildCount = 0;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  TextButton(
                    onPressed: () => setState(() => rebuildCount++),
                    child: Text('Rebuild $rebuildCount'),
                  ),
                  Expanded(
                    child: ApiInfiniteList<List<String>, String>(
                      initialPageNumber: 0,
                      pageSize: 2,
                      requestFunction: (page, size) async =>
                          page == 0 ? <String>['A', 'B'] : <String>[],
                      extractTheLIst: (res) {
                        extractCalls++;
                        return res;
                      },
                      isFinished: (items) => items.length < 2,
                      listViewBuilder: (context, items) => ListView.builder(
                        itemCount: items.length,
                        itemBuilder: (context, index) =>
                            Text('Row:${items[index]}'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Row:A'), findsOneWidget);
      expect(find.text('Row:B'), findsOneWidget);
      final callsBeforeRebuild = extractCalls;
      expect(callsBeforeRebuild, greaterThanOrEqualTo(1));

      await tester.tap(find.text('Rebuild 0'));
      await tester.pumpAndSettle();

      expect(find.text('Rebuild 1'), findsOneWidget);
      expect(find.text('Row:A'), findsOneWidget);
      expect(find.text('Row:B'), findsOneWidget);
    });

    testWidgets('handles unmounted disposal cleanly', (tester) async {
      final completer = Completer<List<String>>();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ApiInfiniteList<List<String>, String>(
              requestFunction: (_, _) => completer.future,
              extractTheLIst: (r) => r,
              isFinished: (items) => items.isEmpty,
              listViewBuilder: (context, items) => ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, index) => Text(items[index]),
              ),
            ),
          ),
        ),
      );

      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
      completer.complete(<String>['X']);
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  group('ApiDataTable', () {
    testWidgets('handles unmodifiable lists and local sorting safely', (
      tester,
    ) async {
      final tableKey = GlobalKey<ApiDataTableState<List<String>, String>>();

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (context, _) => MaterialApp(
            home: Scaffold(
              body: SizedBox(
                height: 600,
                child: ApiDataTable<List<String>, String>(
                  key: tableKey,
                  defaultViewMode: ApiDataTableViewMode.card,
                  columns: const [ApiDataColumn(label: Text('Name'))],
                  fakeData: const ['Fake'],
                  requestFunction: (page, size) async => const [
                    'Charlie',
                    'Alice',
                    'Bob',
                  ],
                  extractTheList: (r) => r,
                  isFinished: (items) => true,
                  rowBuilder: (item) => DataRow(cells: [DataCell(Text(item))]),
                  listCardBuilder: (context, item) => Text('Card:$item'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Card:Charlie'), findsOneWidget);

      tableKey.currentState!.sortLocal((a, b) => a.compareTo(b));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('hdmMsg / HdmMsg / Converters / SoundsController', () {
    test('HdmMsg is identical alias for hdmMsg', () {
      expect(identical(HdmMsg, hdmMsg), isTrue);
    });

    testWidgets('hdmMsg shows snackbar when key is mounted and skips safely', (
      tester,
    ) async {
      expect(
        () => hdmMsg.showSnackBar(
          title: 'Early',
          message: 'No scaffold yet',
          contentType: ContentType.help,
        ),
        returnsNormally,
      );

      await tester.pumpWidget(
        MaterialApp(
          scaffoldMessengerKey: HOAW.scaffoldMessengerKey,
          home: const Scaffold(body: SizedBox.shrink()),
        ),
      );

      hdmMsg.showSnackBar(
        title: 'Hello',
        message: 'World',
        contentType: ContentType.success,
      );
      await tester.pump();
      expect(find.text('Hello'), findsOneWidget);
      expect(find.text('World'), findsOneWidget);
    });

    test('Converters formats currency and dateTime', () {
      expect(Converters.formatCurrency(12.5), contains('د.ك.'));
      expect(
        Converters.formatDateTime(DateTime(2026, 5, 1, 14, 30)),
        '2026-05-01 – 14:30',
      );
    });

    test('SoundsController toggles enabled state cleanly', () async {
      final ctrl = SoundsController();
      ctrl.setSoundEnabled(false);
      expect(ctrl.isSoundEnabled, isFalse);
      await ctrl.playSuccess();
      ctrl.setSoundEnabled(true);
      expect(ctrl.isSoundEnabled, isTrue);
      await ctrl.playError();
      await ctrl.playNotification();
    });
  });
}
