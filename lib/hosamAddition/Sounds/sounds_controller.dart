import '../HttpReqstats/error_logic.dart';

/// Lightweight singleton sound controller placeholder for app feedback effects.
class SoundsController {
  static final SoundsController _instance = SoundsController._internal();

  /// Returns the shared [SoundsController] singleton instance.
  factory SoundsController() => _instance;

  SoundsController._internal();

  bool _soundEnabled = true;

  /// Whether sound effects are currently enabled.
  bool get isSoundEnabled => _soundEnabled;

  /// Enables or disables sound playback.
  void setSoundEnabled(bool enabled) {
    _soundEnabled = enabled;
  }

  /// Logs playback of [soundName] when [isSoundEnabled] is `true`.
  ///
  /// Replace this body or wrap with an audio plugin (e.g. `audioplayers`) in
  /// host applications that need actual sound output.
  Future<void> playSound(String soundName) async {
    if (!_soundEnabled) return;
    HdmLogger.log('Playing sound: $soundName', HdmLoggerMode.debug);
  }

  /// Plays the `success` feedback sound.
  Future<void> playSuccess() => playSound('success');

  /// Plays the `error` feedback sound.
  Future<void> playError() => playSound('error');

  /// Plays the `notification` feedback sound.
  Future<void> playNotification() => playSound('notification');
}

/// Global singleton instance of [SoundsController].
final SoundsController soundsController = SoundsController();
