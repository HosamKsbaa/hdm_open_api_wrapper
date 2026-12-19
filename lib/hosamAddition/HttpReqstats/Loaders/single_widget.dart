import 'package:flutter/material.dart';

import '../base.dart';
import '../error_logic.dart';
import '../http_stats.dart';

/// Compact inline loader for embedding an API-driven widget inside an existing
/// screen without taking over the full page background.
class ApiSingleWidget<ResponseObj> extends StatelessWidget {
  /// Executes the API request for this widget section.
  final Future<ResponseObj> Function() requestFunction;

  /// State controller tracking the HTTP request lifecycle.
  final HDMHttpRequestsStates<ResponseObj> httpRequestsStates;

  /// Builder invoked with the resolved [ResponseObj] on success.
  final Widget Function(BuildContext context, ResponseObj response) child;

  /// Optional placeholder object rendered with `Skeletonizer` while loading.
  final ResponseObj? fakeData;

  /// Optional custom widget rendered while loading (cannot be combined with [fakeData]).
  final Widget? idleWidget;

  /// Creates an [ApiSingleWidget] loader.
  ApiSingleWidget({
    super.key,
    required this.requestFunction,
    HDMHttpRequestsStates<ResponseObj>? httpRequestsStates,
    required this.child,
    this.fakeData,
    this.idleWidget,
  }) : assert(
         fakeData == null || idleWidget == null,
         'Cannot provide both fakeData and idleWidget',
       ),
       httpRequestsStates =
           httpRequestsStates ?? HDMHttpRequestsStates<ResponseObj>();

  @override
  Widget build(BuildContext context) {
    if (ResponseObj == dynamic) {
      HdmLogger.log(
        'Warning: ApiSingleWidget ResponseObj is dynamic',
        HdmLoggerMode.warning,
      );
    }
    return ApiBase<ResponseObj>(
      requestFunction: requestFunction,
      httpRequestsStates: httpRequestsStates,
      buildIdle: _buildIdle,
      buildLoading: _buildLoading,
      buildSuccess: child,
      buildError: _buildError,
      buildEmptySuccess: _buildEmptySuccess,
      fakeData: fakeData,
      idleWidget: idleWidget,
    );
  }

  Widget _buildIdle(BuildContext context) {
    return const SizedBox.shrink();
  }

  Widget _buildLoading(BuildContext context) {
    return const Center(
      child: SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(strokeWidth: 2.0),
      ),
    );
  }

  Widget _buildError(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(8.0),
      child: Column(
        children: [
          Center(child: Icon(Icons.error, size: 20, color: Colors.red)),
          Text(
            'حدث خطأ ما..',
            style: TextStyle(fontSize: 16, color: Colors.red),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptySuccess(BuildContext context) {
    return const SizedBox.shrink();
  }
}
