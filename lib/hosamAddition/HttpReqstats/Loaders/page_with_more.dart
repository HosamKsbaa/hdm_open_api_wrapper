import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../error_logic.dart';
import '../http_stats.dart';
import 'source.dart';

/// Paginated list widget with automatic infinite scrolling via [LoadMore].
///
/// Accumulated items are stored inside the widget's [State] so parent rebuilds
/// never wipe already-loaded pages.
///
/// Requires:
/// - [requestFunction]: Fetches a page of data (starting at [initialPageNumber]).
/// - [extractTheLIst]: Extracts the `List<RepetedDate>` items from each response.
/// - [isFinished]: Returns `true` when the latest page indicates there is no more data.
/// - [listViewBuilder]: Renders the accumulated items (typically a `ListView.builder`).
class ApiInfiniteList<ResponseObj, RepetedDate> extends StatefulWidget {
  /// Fetches a single page for the given [pageNumber] and [pageSize].
  final Future<ResponseObj> Function(int pageNumber, int pageSize)
  requestFunction;

  /// Optional external state controller observing lifecycle transitions.
  final HDMHttpRequestsStates<List<RepetedDate>>? httpRequestsStates;

  /// Extracts the list of items from each API response object.
  final List<RepetedDate> Function(ResponseObj responseObj) extractTheLIst;

  /// Builds the scrollable list widget for the accumulated [items].
  final Widget Function(BuildContext context, List<RepetedDate> items)
  listViewBuilder;

  /// Returns `true` when the latest fetched page indicates pagination is complete.
  final bool Function(List<RepetedDate> response) isFinished;

  /// Initial page index passed to the first [requestFunction] call. Defaults to `1`.
  final int initialPageNumber;

  /// Number of items requested per page. Defaults to `20`.
  final int pageSize;

  /// Optional placeholder response rendered with [Skeletonizer] during initial load.
  final ResponseObj? fakeData;

  /// Optional custom widget rendered during initial load (cannot be combined with [fakeData]).
  final Widget? idleWidget;

  /// Optional custom widget displayed when an initial fetch fails.
  final Widget? errorWidget;

  /// Optional custom widget displayed when the request completes with no items.
  final Widget? emptyWidget;

  /// Creates an [ApiInfiniteList].
  const ApiInfiniteList({
    super.key,
    required this.requestFunction,
    this.httpRequestsStates,
    required this.listViewBuilder,
    required this.isFinished,
    this.initialPageNumber = 1,
    this.pageSize = 20,
    required this.extractTheLIst,
    this.fakeData,
    this.idleWidget,
    this.errorWidget,
    this.emptyWidget,
  }) : assert(
         fakeData == null || idleWidget == null,
         'Cannot provide both fakeData and idleWidget',
       );

  @override
  State<ApiInfiniteList<ResponseObj, RepetedDate>> createState() =>
      _ApiInfiniteListState<ResponseObj, RepetedDate>();
}

class _ApiInfiniteListState<ResponseObj, RepetedDate>
    extends State<ApiInfiniteList<ResponseObj, RepetedDate>> {
  final List<RepetedDate> _data = [];
  late int pageNumber;
  late HDMHttpRequestsStates<List<RepetedDate>> httpRequestsStates;
  bool isFinished = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    pageNumber = widget.initialPageNumber;
    httpRequestsStates =
        widget.httpRequestsStates ?? HDMHttpRequestsStates<List<RepetedDate>>();
    httpRequestsStates.set = () {
      if (mounted) {
        setState(() {});
      }
    };
    _makeRequest();
  }

  @override
  void dispose() {
    httpRequestsStates.set = null;
    super.dispose();
  }

  Future<void> _makeRequest() async {
    if (isLoading || !mounted) return;
    setState(() => isLoading = true);
    httpRequestsStates.setLoading();
    try {
      if (ResponseObj == dynamic) {
        HdmLogger.log(
          'Warning: ResponseObj is dynamic in ${widget.runtimeType}',
          HdmLoggerMode.warning,
        );
      }
      final ResponseObj response = await widget.requestFunction(
        pageNumber,
        widget.pageSize,
      );
      if (!mounted) return;

      if (response != null) {
        final extracted = widget.extractTheLIst(response);
        _data.addAll(extracted);
        if (widget.isFinished(extracted)) {
          isFinished = true;
        } else {
          pageNumber++;
        }
      }
      httpRequestsStates.setSuccess(List<RepetedDate>.unmodifiable(_data));
    } catch (e, s) {
      if (mounted) {
        await httpRequestsStates.setErr(e.toString(), s);
      } else {
        HdmLogger.log(e.toString(), HdmLoggerMode.error, s);
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<bool> _loadMore() async {
    if (!mounted || isFinished) {
      return false;
    }
    await _makeRequest();
    return mounted && !httpRequestsStates.checkIfSetToErr();
  }

  @override
  Widget build(BuildContext context) {
    return _buildContent();
  }

  Widget _buildContent() {
    if (httpRequestsStates.states == HDMHttpRequestsStatesEnum.loading &&
        pageNumber == widget.initialPageNumber &&
        _data.isEmpty) {
      return _buildLoading();
    } else if (httpRequestsStates.states == HDMHttpRequestsStatesEnum.fail) {
      return _buildError();
    } else if (httpRequestsStates.states == HDMHttpRequestsStatesEnum.success ||
        httpRequestsStates.states == HDMHttpRequestsStatesEnum.loading) {
      return _buildSuccess(context, _data);
    } else if (httpRequestsStates.states ==
        HDMHttpRequestsStatesEnum.successButEmpty) {
      return _buildEmptySuccess();
    } else {
      return _buildIdle();
    }
  }

  Widget _buildIdle() {
    return const SizedBox.shrink();
  }

  Widget _buildLoading() {
    if (widget.fakeData != null) {
      return Skeletonizer(
        enabled: true,
        child: widget.listViewBuilder(
          context,
          widget.extractTheLIst(widget.fakeData as ResponseObj),
        ),
      );
    }
    if (widget.idleWidget != null) {
      return widget.idleWidget!;
    }
    return const Center(child: CircularProgressIndicator());
  }

  Widget _buildError() {
    if (widget.errorWidget != null) {
      return widget.errorWidget!;
    }
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error, size: 32, color: Colors.red),
          const SizedBox(height: 8),
          const Text(
            'حدث خطأ ما..',
            style: TextStyle(fontSize: 16, color: Colors.red),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _makeRequest,
            child: const Text('المحاولة مرة أخرى'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptySuccess() {
    if (widget.emptyWidget != null) {
      return widget.emptyWidget!;
    }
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

  Widget _buildSuccess(BuildContext context, List<RepetedDate> data) {
    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification scrollInfo) {
        if (!isLoading &&
            !isFinished &&
            scrollInfo.metrics.maxScrollExtent > 0 &&
            scrollInfo.metrics.pixels >= scrollInfo.metrics.maxScrollExtent) {
          _loadMore();
        }
        return false;
      },
      child: LoadMore(
        isFinish: isFinished,
        onLoadMore: _loadMore,
        child: widget.listViewBuilder(context, data),
      ),
    );
  }
}
