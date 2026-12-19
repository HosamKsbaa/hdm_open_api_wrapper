import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'error_logic.dart';
import 'http_stats.dart';

/// Base stateful widget that executes an async [requestFunction] and renders
/// builders for idle, loading, success, error (with retry), and empty states.
///
/// Prefer the higher-level [ApiSinglePage] and [ApiSingleWidget] loaders for
/// standard screens and embedded sections.
class ApiBase<ResponseObj> extends StatefulWidget {
  /// Executes the underlying asynchronous request.
  final Future<ResponseObj> Function() requestFunction;

  /// Optional external state controller observing lifecycle transitions.
  final HDMHttpRequestsStates<ResponseObj> httpRequestsStates;

  /// Builder displayed when no data has been received yet.
  final Widget Function(BuildContext context) buildIdle;

  /// Builder displayed while waiting for the first response when neither
  /// [fakeData] nor [idleWidget] is supplied.
  final Widget Function(BuildContext context) buildLoading;

  /// Builder displayed when the request completes with data.
  final Widget Function(BuildContext context, ResponseObj response)
  buildSuccess;

  /// Builder displayed above the retry button when the request throws.
  final Widget Function(BuildContext context) buildError;

  /// Builder displayed for empty-success states.
  final Widget Function(BuildContext context) buildEmptySuccess;

  /// Optional placeholder payload wrapped in [Skeletonizer] while loading.
  final ResponseObj? fakeData;

  /// Optional custom widget shown while loading (mutually exclusive with [fakeData]).
  final Widget? idleWidget;

  /// Creates an [ApiBase] widget.
  ApiBase({
    super.key,
    required this.requestFunction,
    HDMHttpRequestsStates<ResponseObj>? httpRequestsStates,
    required this.buildIdle,
    required this.buildLoading,
    required this.buildSuccess,
    required this.buildError,
    required this.buildEmptySuccess,
    this.fakeData,
    this.idleWidget,
  }) : assert(
         fakeData == null || idleWidget == null,
         'Cannot provide both fakeData and idleWidget',
       ),
       httpRequestsStates =
           httpRequestsStates ?? HDMHttpRequestsStates<ResponseObj>();

  @override
  State<ApiBase<ResponseObj>> createState() => _ApiBaseState<ResponseObj>();
}

class _ApiBaseState<ResponseObj> extends State<ApiBase<ResponseObj>> {
  late Future<ResponseObj> _future;

  @override
  void initState() {
    super.initState();
    _future = _makeRequest();
  }

  Future<ResponseObj> _makeRequest() async {
    widget.httpRequestsStates.setLoading();
    if (ResponseObj == dynamic) {
      HdmLogger.log(
        'Warning: ResponseObj is dynamic in ${widget.runtimeType}',
        HdmLoggerMode.warning,
      );
    }
    try {
      final response = await widget.requestFunction();
      if (!mounted) return response;

      widget.httpRequestsStates.setSuccess(response);
      return response;
    } catch (e, stackTrace) {
      if (mounted) {
        await widget.httpRequestsStates.setErr(e.toString(), stackTrace);
      } else {
        HdmLogger.log(e.toString(), HdmLoggerMode.error, stackTrace);
      }
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ResponseObj>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          if (widget.fakeData != null) {
            return Skeletonizer(
              enabled: true,
              child: widget.buildSuccess(
                context,
                widget.fakeData as ResponseObj,
              ),
            );
          }
          if (widget.idleWidget != null) {
            return widget.idleWidget!;
          }
          return widget.buildLoading(context);
        } else if (snapshot.hasError) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              widget.buildError(context),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: ElevatedButton(
                  onPressed: () {
                    if (!mounted) return;
                    setState(() {
                      _future = _makeRequest();
                    });
                  },
                  child: const Text(
                    'المحاولة مرة أخرى',
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              ),
            ],
          );
        } else if (snapshot.hasData) {
          return widget.buildSuccess(context, snapshot.data as ResponseObj);
        } else {
          return widget.buildIdle(context);
        }
      },
    );
  }
}
