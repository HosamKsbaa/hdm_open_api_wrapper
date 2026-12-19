import 'package:flutter/material.dart';
import 'package:hdm_open_api_wrapper/hdm_open_api_wrapper.dart';

void main() {
  HOAW.setLogger((message, mode, trace) {
    debugPrint('[HOAW][${mode.name}] $message');
    if (trace != null) debugPrint('$trace');
  });
  runApp(const ExampleApp());
}

/// Minimal example showcasing [HOAW], [ApiButton], [ApiSinglePage],
/// [ApiSingleWidget], [ApiInfiniteList], and [hdmMsg].
class ExampleApp extends StatelessWidget {
  /// Creates an [ExampleApp].
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HDM Open API Wrapper Example',
      scaffoldMessengerKey: HOAW.scaffoldMessengerKey,
      home: const _HomePage(),
    );
  }
}

class _HomePage extends StatelessWidget {
  const _HomePage();

  Future<String> _fetchGreeting() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return 'Welcome to hdm_open_api_wrapper 0.2.0';
  }

  Future<List<String>> _fetchPage(int page, int size) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (page > 2) return const [];
    return List.generate(size, (i) => 'Item ${(page - 1) * size + i + 1}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('HOAW Example')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ApiSingleWidget<String>(
              requestFunction: _fetchGreeting,
              child: (context, greeting) => Text(
                greeting,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 16),
            ApiButton<bool>(
              requestFunction: () async {
                await Future<void>.delayed(const Duration(milliseconds: 250));
                return true;
              },
              onSuccess: (_) => hdmMsg.showSnackBar(
                title: 'Done',
                message: 'Action completed safely.',
                contentType: ContentType.success,
              ),
              resetAfterSuccess: true,
              buttonStyle: ElevatedButton.styleFrom(),
              idleWidget: (style) => ElevatedButton(
                onPressed: null,
                style: style,
                child: const Text('Run Action'),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ApiInfiniteList<List<String>, String>(
                pageSize: 5,
                requestFunction: _fetchPage,
                extractTheLIst: (items) => items,
                isFinished: (items) => items.length < 5,
                listViewBuilder: (context, items) => ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) =>
                      ListTile(title: Text(items[index])),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
