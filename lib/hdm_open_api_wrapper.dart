/// Flutter utilities for streamlined Dio API integration, lifecycle-safe UI
/// loaders, infinite pagination, global snackbars, converters, and logging.
library;

import 'package:flutter/material.dart';

import 'hosamAddition/HttpReqstats/error_logic.dart';

export 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
export 'package:dio/dio.dart' hide Headers;
export 'package:overlay_support/overlay_support.dart';

export 'hosamAddition/Converters/converters.dart';
export 'hosamAddition/HttpReqstats/Loaders/api_data_table.dart';
export 'hosamAddition/HttpReqstats/Loaders/future_button.dart';
export 'hosamAddition/HttpReqstats/Loaders/page_with_more.dart';
export 'hosamAddition/HttpReqstats/Loaders/single_page.dart';
export 'hosamAddition/HttpReqstats/Loaders/single_widget.dart';
export 'hosamAddition/HttpReqstats/Loaders/source.dart';
export 'hosamAddition/HttpReqstats/base.dart';
export 'hosamAddition/HttpReqstats/error_logic.dart';
export 'hosamAddition/HttpReqstats/http_stats.dart';
export 'hosamAddition/SnackBars/scaffold_messenger_key.dart';
export 'hosamAddition/Sounds/sounds_controller.dart';

/// Global entry point for configuring `hdm_open_api_wrapper`.
///
/// Attach [scaffoldMessengerKey] to your `MaterialApp` to enable context-free
/// snackbars via [hdmMsg], and optionally call [setLogger] early in `main()`
/// to forward package diagnostics to your logging backend.
class HOAW {
  /// Global scaffold messenger key used by [hdmMsg] / [HdmMsg] to display
  /// snackbars without requiring a `BuildContext`.
  static final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  /// Configures the callback used by [HdmLogger] across the package.
  static void setLogger(
    void Function(String message, HdmLoggerMode mode, StackTrace? trace) logger,
  ) {
    HdmLogger.setLogger(logger);
  }
}
