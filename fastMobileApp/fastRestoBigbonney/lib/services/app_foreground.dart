import 'package:flutter/widgets.dart';

/// Whether the app is on screen. Polling timers check this and skip
/// their API calls while the app is backgrounded: FCM push covers alerts
/// there, and iOS background location would otherwise keep the timers
/// hitting the API with the phone in a pocket. Updated from the root
/// lifecycle observer in `main.dart`; the screens refresh on resume.
class AppForeground {
  AppForeground._();

  static bool _active = true;

  static bool get isActive => _active;

  /// `inactive` is a transient state (control centre, system sheets,
  /// PaymentSheet) and still counts as foreground.
  ///
  /// Returns true when this is a return from the background. Flutter goes
  /// paused -> hidden -> inactive -> resumed, so the background visit is
  /// remembered across the `inactive` step.
  static bool update(AppLifecycleState state) {
    _active =
        state == AppLifecycleState.resumed ||
        state == AppLifecycleState.inactive;
    if (!_active) _wasBackgrounded = true;
    if (state != AppLifecycleState.resumed) return false;
    final returned = _wasBackgrounded;
    _wasBackgrounded = false;
    return returned;
  }

  static bool _wasBackgrounded = false;
}
