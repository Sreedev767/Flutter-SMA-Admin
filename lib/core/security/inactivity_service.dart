import 'dart:async';

typedef InactivityCallback = void Function();

class InactivityService {
  final Duration timeout;
  final InactivityCallback onInactivityTimeout;

  /// Injectable clock so background-elapsed-time logic is deterministic in
  /// tests (`SEC-11`). Defaults to the wall clock.
  final DateTime Function() _now;
  Timer? _timer;
  DateTime? _lastActivityTime;

  InactivityService({
    this.timeout = const Duration(minutes: 30),
    required this.onInactivityTimeout,
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now {
    resetTimer();
  }

  DateTime? get lastActivityTime => _lastActivityTime;

  void userActivityDetected() {
    resetTimer();
  }

  /// Called when the app transitions to background/paused (`SEC-11`).
  /// Ensures a baseline timestamp is recorded and pauses the foreground timer
  /// so wall-clock background duration is evaluated strictly on resume.
  void recordPaused() {
    _lastActivityTime ??= _now();
    _timer?.cancel();
    _timer = null;
  }

  void resetTimer() {
    _lastActivityTime = _now();
    _timer?.cancel();
    _timer = Timer(timeout, () {
      onInactivityTimeout();
    });
  }

  /// Evaluates elapsed time during background/sleep.
  /// If elapsed time exceeds timeout, triggers [onInactivityTimeout] and returns true.
  /// Otherwise, reschedules timer for remaining duration and returns false.
  bool checkInactivityOnResume() {
    if (_lastActivityTime == null) {
      resetTimer();
      return false;
    }

    final elapsed = _now().difference(_lastActivityTime!);
    if (elapsed >= timeout) {
      _timer?.cancel();
      _timer = null;
      onInactivityTimeout();
      return true;
    } else {
      final remaining = timeout - elapsed;
      _timer?.cancel();
      _timer = Timer(remaining, () {
        onInactivityTimeout();
      });
      return false;
    }
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
  }
}
