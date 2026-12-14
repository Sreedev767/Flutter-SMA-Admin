import 'connectivity_status.dart';

abstract class IConnectivityService {
  Stream<ConnectivityStatus> get onConnectivityChanged;
  Future<bool> hasInternetConnection();
  Future<ConnectivityStatus> checkStatus();
  void dispose();
}
