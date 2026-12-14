import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'connectivity_status.dart';
import 'i_connectivity_service.dart';

class ConnectivityServiceImpl implements IConnectivityService {
  final Connectivity _connectivity;
  final InternetConnection _internetChecker;
  final StreamController<ConnectivityStatus> _controller = StreamController<ConnectivityStatus>.broadcast();
  StreamSubscription? _connSub;
  StreamSubscription? _internetSub;
  ConnectivityStatus _lastStatus = ConnectivityStatus.checking;
  Timer? _debounceTimer;

  ConnectivityServiceImpl({
    Connectivity? connectivity,
    InternetConnection? internetChecker,
  })  : _connectivity = connectivity ?? Connectivity(),
        _internetChecker = internetChecker ?? InternetConnection() {
    _initMonitoring();
  }

  void _initMonitoring() {
    if (kIsWeb) {
      _lastStatus = ConnectivityStatus.online;
      return;
    }
    _connSub = _connectivity.onConnectivityChanged.listen((results) {
      _debounceCheck();
    });

    _internetSub = _internetChecker.onStatusChange.listen((status) {
      _debounceCheck();
    });
  }

  void _debounceCheck() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () async {
      final newStatus = await checkStatus();
      if (_controller.isClosed) return;
      if (newStatus != _lastStatus) {
        if (_lastStatus == ConnectivityStatus.offline && newStatus == ConnectivityStatus.online) {
          _controller.add(ConnectivityStatus.restored);
        } else {
          _controller.add(newStatus);
        }
        _lastStatus = newStatus;
      }
    });
  }

  @override
  Stream<ConnectivityStatus> get onConnectivityChanged => _controller.stream;

  @override
  Future<bool> hasInternetConnection() async {
    if (kIsWeb) return true;
    try {
      final results = await _connectivity.checkConnectivity();
      if (results.contains(ConnectivityResult.none)) {
        return false;
      }

      // First check socket ping
      var hasAccess = await _internetChecker.hasInternetAccess;
      if (!hasAccess) {
        // Retry ping after 300ms buffer to allow Android socket wake-up on resume
        await Future.delayed(const Duration(milliseconds: 300));
        hasAccess = await _internetChecker.hasInternetAccess;
      }

      return hasAccess;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<ConnectivityStatus> checkStatus() async {
    if (kIsWeb) return ConnectivityStatus.online;
    try {
      final results = await _connectivity.checkConnectivity();
      if (results.contains(ConnectivityResult.none)) {
        return ConnectivityStatus.offline;
      }

      var hasAccess = await _internetChecker.hasInternetAccess;
      if (!hasAccess) {
        await Future.delayed(const Duration(milliseconds: 300));
        hasAccess = await _internetChecker.hasInternetAccess;
      }

      return hasAccess ? ConnectivityStatus.online : ConnectivityStatus.limitedInternet;
    } catch (_) {
      return ConnectivityStatus.offline;
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _connSub?.cancel();
    _internetSub?.cancel();
    _controller.close();
  }
}
