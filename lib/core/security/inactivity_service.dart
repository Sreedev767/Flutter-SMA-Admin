import 'dart:async';

import 'package:flutter/foundation.dart';

typedef InactivityCallback = void Function();

/// Tracks session inactivity without allocating a new [Timer] on every pointer,
/// scroll, or keyboard event (`P1-3`).
///
/// - `userActivityDetected()` is throttled (default: at most once per second)
///   and only updates [_lastActivityTime]; zero [Timer]s are canceled or
///   allocated per event.
/// - A single one-shot [Timer] is scheduled for the remaining inactivity window;
///   when it fires, if recent activity extended [_lastActivityTime], it simply
///   reschedules ONE one-shot timer for the remaining delta.
/// - Preserves all Phase 0.5 security guarantees (`recordPaused`,
///   `checkInactivityOnResume`, `/lock`, and keyboard/pointer/scroll on web).
class InactivityService {
  static const Duration defaultActivityThrottle = Duration(seconds: 1);

  final Duration timeout;
  final Duration activityThrottle;
  final InactivityCallback onInactivityTimeout;

  /// Injectable clock so background-elapsed-time and throttle logic are
  /// deterministic in tests (`SEC-11`, `P1-3`).
  final DateTime Function() _now;
  Timer? _timer;
  DateTime? _lastActivityTime;
  int _timerAllocationCount = 0;

  InactivityService({
    this.timeout = const Duration(minutes: 30),
    this.activityThrottle = defaultActivityThrottle,
    required this.onInactivityTimeout,
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now {
    resetTimer();
  }

  DateTime? get lastActivityTime => _lastActivityTime;

  /// Total number of [Timer] instances allocated over this service's lifetime
  /// (used by performance tests to prove zero per-event timer churn).
  @visibleForTesting
  int get timerAllocationCount => _timerAllocationCount;

  Duration get _effectiveThrottle =>
      activityThrottle < timeout ? activityThrottle : Duration.zero;

  void userActivityDetected() {
    final now = _now();
    final last = _lastActivityTime;
    final throttle = _effectiveThrottle;
    if (last != null &&
        throttle > Duration.zero &&
        now.difference(last) < throttle) {
      return;
    }

    _lastActivityTime = now;
    // Never cancel/reallocate an active timer on every event (`P1-3`).
    // Only arm the single one-shot timer if none is currently scheduled
    // (e.g. after `recordPaused()`).
    if (_timer == null || !_timer!.isActive) {
      _scheduleOneShot(timeout);
    }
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
    _scheduleOneShot(timeout);
  }

  void _scheduleOneShot(Duration delay) {
    _timer?.cancel();
    final safeDelay = delay.isNegative ? Duration.zero : delay;
    _timerAllocationCount++;
    _timer = Timer(safeDelay, _handleTimerFired);
  }

  void _handleTimerFired() {
    _timer = null;
    final last = _lastActivityTime;
    if (last == null) {
      onInactivityTimeout();
      return;
    }

    final elapsed = _now().difference(last);
    if (elapsed >= timeout) {
      onInactivityTimeout();
    } else {
      // Activity happened since this timer was armed; arm ONE timer for the
      // remaining window instead of churning timers on every pointer event.
      _scheduleOneShot(timeout - elapsed);
    }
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
      _scheduleOneShot(remaining);
      return false;
    }
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
  }
}
