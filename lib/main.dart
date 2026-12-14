import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/account/application/settings_notifier.dart';
import 'features/authentication/application/auth_notifier.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: AdminApp()));
}

class AdminApp extends ConsumerStatefulWidget {
  const AdminApp({super.key});

  @override
  ConsumerState<AdminApp> createState() => _AdminAppState();
}

class _AdminAppState extends ConsumerState<AdminApp> {
  @override
  void initState() {
    super.initState();
    // `SEC-11`: keyboard-only activity (Web / desktop) must also reset the
    // inactivity timer; pointer listeners alone miss it.
    HardwareKeyboard.instance.addHandler(_onKeyActivity);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKeyActivity);
    super.dispose();
  }

  bool _onKeyActivity(KeyEvent event) {
    if (mounted) {
      ref.read(authNotifierProvider.notifier).userActivityDetected();
    }
    return false; // never consume the event
  }

  void _pointerActivity() {
    ref.read(authNotifierProvider.notifier).userActivityDetected();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final settingsState = ref.watch(settingsNotifierProvider);

    return MaterialApp.router(
      title: 'DormIn Admin Portal',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: settingsState.themeMode,
      routerConfig: router,
      builder: (context, child) {
        return Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (_) => _pointerActivity(),
          onPointerMove: (_) => _pointerActivity(),
          onPointerSignal: (_) => _pointerActivity(),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
