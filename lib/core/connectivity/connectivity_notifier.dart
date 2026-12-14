import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'connectivity_service_impl.dart';
import 'connectivity_status.dart';
import 'i_connectivity_service.dart';

final connectivityServiceProvider = Provider<IConnectivityService>((ref) {
  return ConnectivityServiceImpl();
});

class ConnectivityNotifier extends StateNotifier<ConnectivityStatus> {
  final IConnectivityService _service;
  StreamSubscription<ConnectivityStatus>? _subscription;

  ConnectivityNotifier(this._service) : super(ConnectivityStatus.checking) {
    _init();
  }

  Future<void> _init() async {
    final initialStatus = await _service.checkStatus();
    if (!mounted) return;
    state = initialStatus;

    _subscription = _service.onConnectivityChanged.listen((status) {
      if (!mounted) return;
      state = status;
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

final connectivityNotifierProvider = StateNotifierProvider<ConnectivityNotifier, ConnectivityStatus>((ref) {
  final service = ref.watch(connectivityServiceProvider);
  return ConnectivityNotifier(service);
});
