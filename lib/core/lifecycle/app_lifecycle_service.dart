import 'package:flutter/widgets.dart';

abstract class AppLifecycleHandler {
  void onAppResumed();
  void onAppPaused();
  void onAppDetached();
}

class AppLifecycleService with WidgetsBindingObserver {
  final List<AppLifecycleHandler> _handlers = [];
  bool _isInitialized = false;

  void addHandler(AppLifecycleHandler handler) {
    if (!_handlers.contains(handler)) {
      _handlers.add(handler);
    }
    if (!_isInitialized) {
      WidgetsBinding.instance.addObserver(this);
      _isInitialized = true;
    }
  }

  void removeHandler(AppLifecycleHandler handler) {
    _handlers.remove(handler);
    if (_handlers.isEmpty && _isInitialized) {
      WidgetsBinding.instance.removeObserver(this);
      _isInitialized = false;
    }
  }

  /// Detaches all handlers and removes WidgetsBindingObserver to prevent memory leaks.
  void dispose() {
    _handlers.clear();
    if (_isInitialized) {
      WidgetsBinding.instance.removeObserver(this);
      _isInitialized = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        for (final h in List<AppLifecycleHandler>.from(_handlers)) {
          h.onAppResumed();
        }
        break;
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
        for (final h in List<AppLifecycleHandler>.from(_handlers)) {
          h.onAppPaused();
        }
        break;
      case AppLifecycleState.detached:
        for (final h in List<AppLifecycleHandler>.from(_handlers)) {
          h.onAppDetached();
        }
        break;
      default:
        break;
    }
  }
}
