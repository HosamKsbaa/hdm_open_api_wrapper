import 'package:flutter/material.dart';
import 'package:hdm_open_api_wrapper/hdm_open_api_wrapper.dart';

/// A button widget that automatically manages asynchronous request states.
///
/// [ApiButton] handles the full lifecycle of an async action:
/// - **Idle**: Renders [idleWidget] (or [idleNotReadyWidget] when [isReady] returns `false`).
/// - **Loading**: Renders [loadingWidget] and blocks duplicate taps while [requestFunction] runs.
/// - **Success**: Renders [successWidget] and invokes [onSuccess] only if still mounted.
/// - **Error**: Renders [errorWidget] (tap to retry) if an exception occurs or [responseValidator] returns `false`.
///
/// All post-`await` state updates and callbacks are guarded with `mounted` so
/// navigating away mid-request will never trigger `setState() called after dispose()`.
///
/// Example:
/// ```dart
/// ApiButton<User>(
///   requestFunction: () => api.updateUser(user),
///   onSuccess: (u) => hdmMsg.showSnackBar(
///     title: 'Success',
///     message: 'Updated ${u.name}',
///     contentType: ContentType.success,
///   ),
///   buttonStyle: ElevatedButton.styleFrom(),
///   idleWidget: (style) => ElevatedButton(
///     onPressed: null,
///     style: style,
///     child: const Text('Update'),
///   ),
/// )
/// ```
class ApiButton<T> extends StatefulWidget {
  /// Asynchronous function executed when the user taps the button.
  final Future<T> Function() requestFunction;

  /// Callback invoked with the response when the request succeeds and passes
  /// [responseValidator] while this widget is still mounted.
  final void Function(T response) onSuccess;

  /// Predicate determining whether the button is enabled in the idle state.
  final bool Function() isReady;

  /// Optional predicate to validate a resolved response before declaring success.
  final bool Function(T response)? responseValidator;

  /// Widget displayed after a successful request.
  final Widget successWidget;

  /// Widget displayed while [requestFunction] is in flight.
  final Widget loadingWidget;

  /// Widget displayed after a failed request (tapping retries [requestFunction]).
  final Widget errorWidget;

  /// Widget displayed when [isReady] returns `false`.
  final Widget idleNotReadyWidget;

  /// Builder for the clickable idle state widget receiving [buttonStyle].
  final Widget Function(ButtonStyle style) idleWidget;

  /// Base [ButtonStyle] passed to [idleWidget] and default state widgets.
  final ButtonStyle buttonStyle;

  /// When `true`, allows tapping [successWidget] again to re-run [requestFunction].
  final bool? resetAfterSuccess;

  /// Creates an [ApiButton].
  ApiButton({
    super.key,
    required this.requestFunction,
    required this.onSuccess,
    Widget? successWidget,
    Widget? loadingWidget,
    Widget? errorWidget,
    this.isReady = _defaultIsReady,
    Widget? idleNotReadyWidget,
    required this.idleWidget,
    required this.buttonStyle,
    this.responseValidator,
    this.resetAfterSuccess,
  }) : successWidget =
           successWidget ??
           _defaultSuccessButton(buttonStyle, resetAfterSuccess),
       loadingWidget = loadingWidget ?? _defaultLoadingButton(buttonStyle),
       errorWidget = errorWidget ?? _defaultErrorButton(buttonStyle),
       idleNotReadyWidget =
           idleNotReadyWidget ?? _defaultIdleNotReady(buttonStyle);

  static bool _defaultIsReady() => true;

  static Widget _defaultSuccessButton(
    ButtonStyle buttonStyle, [
    bool? resetAfterSuccess,
  ]) {
    final message = resetAfterSuccess == true ? 'تم الإرسال' : 'تم بنجاح';
    return ElevatedButton(
      style: buttonStyle.copyWith(
        backgroundColor: WidgetStateProperty.all(Colors.green),
      ),
      onPressed: null,
      child: Text(message, style: const TextStyle(color: Colors.white)),
    );
  }

  static Widget _defaultLoadingButton(ButtonStyle buttonStyle) {
    return ElevatedButton(
      style: buttonStyle.copyWith(
        backgroundColor: WidgetStateProperty.all(Colors.orangeAccent),
      ),
      onPressed: null,
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 24,
            width: 24,
            child: CircularProgressIndicator(
              color: Colors.black,
              strokeWidth: 2,
            ),
          ),
          SizedBox(width: 10),
          Text('جار التحميل...', style: TextStyle(color: Colors.white)),
        ],
      ),
    );
  }

  static Widget _defaultErrorButton(ButtonStyle buttonStyle) {
    return ElevatedButton(
      style: buttonStyle.copyWith(
        backgroundColor: WidgetStateProperty.all(Colors.red),
      ),
      onPressed: null,
      child: const Text(
        'حدث خطأ، حاول مرة أخرى',
        style: TextStyle(color: Colors.white),
      ),
    );
  }

  static Widget _defaultIdleNotReady(ButtonStyle buttonStyle) {
    return ElevatedButton(
      style: buttonStyle.copyWith(
        backgroundColor: WidgetStateProperty.all(Colors.grey),
      ),
      onPressed: null,
      child: const Text(
        'رجاء وفر جميع البيانات',
        style: TextStyle(color: Colors.white),
      ),
    );
  }

  @override
  State<ApiButton<T>> createState() => _ApiButtonState<T>();
}

/// Visual states cycled by [ApiButton].
enum FutureButtonState {
  /// A request is currently executing.
  loading,

  /// The request succeeded and passed validation.
  success,

  /// The request threw an exception or failed validation.
  error,

  /// Waiting for user interaction.
  idle,
}

class _ApiButtonState<T> extends State<ApiButton<T>> {
  FutureButtonState states = FutureButtonState.idle;
  late T _responseObj;

  Future<void> _makeRequest() async {
    if (states == FutureButtonState.loading || !mounted) return;
    setState(() {
      states = FutureButtonState.loading;
    });

    try {
      if (T == dynamic) {
        HdmLogger.log(
          'Warning: ApiButton type parameter is dynamic',
          HdmLoggerMode.warning,
        );
      }
      final T response = await widget.requestFunction();
      if (!mounted) return;

      final isValid = widget.responseValidator?.call(response) ?? true;
      if (isValid) {
        _responseObj = response;
        setState(() {
          states = FutureButtonState.success;
        });
        if (!mounted) return;
        widget.onSuccess(_responseObj);
      } else {
        setState(() {
          states = FutureButtonState.error;
        });
      }
    } on DioException catch (error, stackTrace) {
      HdmLogger.log(error.toString(), HdmLoggerMode.error, stackTrace);
      if (!mounted) return;
      setState(() {
        states = FutureButtonState.error;
      });
    } catch (e, stackTrace) {
      HdmLogger.log(e.toString(), HdmLoggerMode.error, stackTrace);
      if (!mounted) return;
      setState(() {
        states = FutureButtonState.error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget buildButton() {
      switch (states) {
        case FutureButtonState.loading:
          return widget.loadingWidget;
        case FutureButtonState.error:
          return GestureDetector(
            onTap: _makeRequest,
            child: widget.errorWidget,
          );
        case FutureButtonState.success:
          if (widget.resetAfterSuccess == true) {
            return GestureDetector(
              onTap: _makeRequest,
              child: widget.successWidget,
            );
          }
          return widget.successWidget;
        case FutureButtonState.idle:
          if (!widget.isReady()) {
            return widget.idleNotReadyWidget;
          }
          return GestureDetector(
            onTap: _makeRequest,
            child: widget.idleWidget(widget.buttonStyle),
          );
      }
    }

    return SizedBox(width: double.infinity, child: buildButton());
  }
}

/// Visual container styled from a [ButtonStyle], useful as a lightweight
/// custom child inside [ApiButton].
class ApiButtonItem extends StatelessWidget {
  /// Optional style used to derive background, foreground, padding, shape, and elevation.
  final ButtonStyle? style;

  /// Content rendered inside the button container.
  final Widget? child;

  /// Creates an [ApiButtonItem].
  const ApiButtonItem({super.key, this.style, required this.child});

  @override
  Widget build(BuildContext context) {
    final backgroundColor = style?.backgroundColor?.resolve({}) ?? Colors.blue;
    final foregroundColor = style?.foregroundColor?.resolve({}) ?? Colors.white;
    final padding =
        style?.padding?.resolve({}) ??
        const EdgeInsets.symmetric(horizontal: 16, vertical: 12);
    final shape =
        style?.shape?.resolve({}) ??
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(8));
    final elevation = style?.elevation?.resolve({}) ?? 2.0;

    return Container(
      padding: padding,
      decoration: ShapeDecoration(
        color: backgroundColor,
        shape: shape,
        shadows: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: elevation,
            offset: Offset(0, elevation / 2),
          ),
        ],
      ),
      child: DefaultTextStyle(
        style: TextStyle(color: foregroundColor),
        textAlign: TextAlign.center,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
