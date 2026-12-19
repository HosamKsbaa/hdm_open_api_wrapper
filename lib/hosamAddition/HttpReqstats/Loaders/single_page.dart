import 'package:flutter/material.dart';

import '../base.dart';
import '../error_logic.dart';
import '../http_stats.dart';

/// Full-page loader that executes [requestFunction] and displays loading,
/// skeleton, success, retryable error, or empty states automatically.
class ApiSinglePage<ResponseObj> extends StatelessWidget {
  /// Executes the API request for this page.
  final Future<ResponseObj> Function() requestFunction;

  /// State controller tracking the HTTP request lifecycle.
  final HDMHttpRequestsStates<ResponseObj> httpRequestsStates;

  /// Builder invoked with the resolved [ResponseObj] on success.
  final Widget Function(BuildContext context, ResponseObj response) child;

  /// Optional placeholder object rendered with `Skeletonizer` while loading.
  final ResponseObj? fakeData;

  /// Optional custom widget rendered while loading (cannot be combined with [fakeData]).
  final Widget? idleWidget;

  /// Creates an [ApiSinglePage] loader.
  ApiSinglePage({
    super.key,
    required this.requestFunction,
    required this.child,
    HDMHttpRequestsStates<ResponseObj>? httpRequestsStates,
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
        'Warning: ApiSinglePage ResponseObj is dynamic',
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
    return Material(
      child: Container(
        color: Colors.white,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 50),
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: SizedBox(
                  height: 50,
                  width: 50,
                  child: CircularProgressIndicator(
                    color: Theme.of(context).primaryColor,
                  ),
                ),
              ),
            ],
          ),
        ),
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
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inbox_outlined, size: 40, color: Colors.grey),
          SizedBox(height: 8),
          Text(
            'لا توجد بيانات',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
