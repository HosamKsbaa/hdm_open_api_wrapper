import 'package:flutter/material.dart';
import 'package:hdm_open_api_wrapper/hdm_open_api_wrapper.dart';

export 'package:awesome_snackbar_content/awesome_snackbar_content.dart';

/// Primary global helper for showing styled snackbars without a [BuildContext].
final MessengerImpl hdmMsg = MessengerImpl();

/// Backward-compatible alias for [hdmMsg] used by older integrations.
// ignore: non_constant_identifier_names
final MessengerImpl HdmMsg = hdmMsg;

/// Displays floating [AwesomeSnackbarContent] snackbars using
/// [HOAW.scaffoldMessengerKey].
class MessengerImpl {
  /// Shows a snackbar with [title], [message], and [contentType].
  ///
  /// Requires [HOAW.scaffoldMessengerKey] to be attached to your `MaterialApp`.
  /// If no messenger is currently mounted, logs a debug message instead of throwing.
  void showSnackBar({
    required String title,
    required String message,
    required ContentType contentType,
  }) {
    final messengerState = HOAW.scaffoldMessengerKey.currentState;
    if (messengerState != null) {
      messengerState
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            elevation: 0,
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.transparent,
            content: AwesomeSnackbarContent(
              title: title,
              message: message,
              contentType: contentType,
            ),
          ),
        );
    } else {
      HdmLogger.log(
        'ScaffoldMessenger is not mounted; attach HOAW.scaffoldMessengerKey to MaterialApp.',
        HdmLoggerMode.debug,
      );
    }
  }
}
