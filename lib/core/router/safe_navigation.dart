import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Cross-platform safe navigation helpers (`BUG-16`).
///
/// Prevents `GoError: There is nothing to pop` on direct Web URL refreshes /
/// deep links and avoids `No GoRouter found in context` assertions when pages
/// are rendered inside isolated Navigator scopes or widget tests.
extension SafeNavigationContext on BuildContext {
  /// Returns `true` when either the enclosing [GoRouter] or [Navigator] has a
  /// previous route that can be popped safely.
  bool safeCanPop() {
    final router = GoRouter.maybeOf(this);
    if (router != null) {
      return router.canPop();
    }
    return Navigator.maybeOf(this)?.canPop() ?? false;
  }

  /// Pops the current route if possible; otherwise navigates directly to
  /// [fallbackRoute] so deep-linked or refreshed Web pages never crash.
  void safePop<T extends Object?>({
    required String fallbackRoute,
    T? result,
  }) {
    final router = GoRouter.maybeOf(this);
    if (router != null) {
      if (router.canPop()) {
        router.pop(result);
      } else {
        router.go(fallbackRoute);
      }
      return;
    }

    final navigator = Navigator.maybeOf(this);
    if (navigator != null && navigator.canPop()) {
      navigator.pop(result);
    }
  }
}
