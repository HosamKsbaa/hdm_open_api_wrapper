import 'package:flutter/material.dart';

import 'error_logic.dart';

/// Lifecycle states tracked by [HDMHttpRequestsStates].
enum HDMHttpRequestsStatesEnum {
  /// No request has been started yet.
  idle,

  /// A request is currently in flight.
  loading,

  /// The last request completed successfully with data.
  success,

  /// The last request failed with an error.
  fail,

  /// The last request succeeded but returned an empty result.
  successButEmpty,
}

/// Lightweight mutable state holder for HTTP request lifecycles.
///
/// Used internally by `ApiBase`, `ApiSinglePage`, `ApiSingleWidget`, and
/// `ApiInfiniteList`, and can also be passed externally to observe callbacks
/// such as [onLoading], [onSuccess], [onErr], and [onIdleAgain].
class HDMHttpRequestsStates<T> {
  /// Optional build context associated with the request owner.
  BuildContext? context;

  /// Callback invoked when [setSuccess] is called with the response payload.
  Function(T result)? onSuccess;

  /// Callback invoked when [setErr] is called.
  Function()? onErr;

  /// Callback invoked when [setLoading] is called.
  Function()? onLoading;

  /// Callback invoked when [setIdle] is called.
  Function()? onIdleAgain;

  /// Enables verbose debug logging of state transitions when `true`.
  bool deBug = false;

  /// Creates an HTTP request state controller.
  HDMHttpRequestsStates({
    this.onSuccess,
    this.onErr,
    this.onLoading,
    this.onIdleAgain,
  });

  /// Current state of the managed HTTP request.
  HDMHttpRequestsStatesEnum states = HDMHttpRequestsStatesEnum.idle;

  /// Listener callback triggered on every state change (managed by loaders).
  VoidCallback? set;

  void _set() {
    set?.call();
  }

  /// Returns `true` when [states] is [HDMHttpRequestsStatesEnum.idle].
  bool checkIfSetToIdle() => states == HDMHttpRequestsStatesEnum.idle;

  /// Returns `true` when [states] is [HDMHttpRequestsStatesEnum.fail].
  bool checkIfSetToErr() => states == HDMHttpRequestsStatesEnum.fail;

  /// Returns `true` when [states] is [HDMHttpRequestsStatesEnum.loading].
  bool checkIfSetToLoading() => states == HDMHttpRequestsStatesEnum.loading;

  /// Returns `true` when [states] is [HDMHttpRequestsStatesEnum.success].
  bool checkIfSetTOSuccess() => states == HDMHttpRequestsStatesEnum.success;

  /// Transitions the state back to [HDMHttpRequestsStatesEnum.idle].
  void setIdle() {
    onIdleAgain?.call();
    states = HDMHttpRequestsStatesEnum.idle;
    if (deBug) {
      HdmLogger.log('Set to idle', HdmLoggerMode.debug);
    }
    _set();
  }

  /// Transitions the state to [HDMHttpRequestsStatesEnum.fail] and logs the
  /// error exactly once with its [stackTrace].
  Future<void> setErr(String message, StackTrace stackTrace) async {
    onErr?.call();
    states = HDMHttpRequestsStatesEnum.fail;
    if (deBug) {
      HdmLogger.log('Set to fail', HdmLoggerMode.debug);
    }
    _set();
    HdmLogger.log(message, HdmLoggerMode.error, stackTrace);
  }

  /// Transitions the state to [HDMHttpRequestsStatesEnum.loading].
  void setLoading() {
    onLoading?.call();
    states = HDMHttpRequestsStatesEnum.loading;
    if (deBug) {
      HdmLogger.log('Set to loading', HdmLoggerMode.debug);
    }
    _set();
  }

  /// Transitions the state to [HDMHttpRequestsStatesEnum.success].
  void setSuccess(T result) {
    if (T == dynamic) {
      HdmLogger.log(
        'Warning: HDMHttpRequestsStates type parameter is dynamic',
        HdmLoggerMode.warning,
      );
    }
    onSuccess?.call(result);
    states = HDMHttpRequestsStatesEnum.success;
    if (deBug) {
      HdmLogger.log('Set to success', HdmLoggerMode.debug);
    }
    _set();
  }
}
