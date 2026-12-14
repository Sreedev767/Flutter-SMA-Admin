import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class ISecureCredentialStorage {
  Future<void> saveAccessToken(String token);
  Future<String?> getAccessToken();
  Future<void> deleteAccessToken();

  Future<void> saveRefreshToken(String token);
  Future<String?> getRefreshToken();
  Future<void> deleteRefreshToken();

  Future<void> setBiometricEnabled(bool enabled);
  Future<bool> isBiometricEnabled();

  Future<void> clearAll();
}

class SecureCredentialStorage implements ISecureCredentialStorage {
  static const FlutterSecureStorage defaultSecureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
      resetOnError: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  final FlutterSecureStorage _storage;
  final bool _isWeb;

  /// On Flutter Web (`SEC-01`), bearer and refresh tokens are kept strictly in
  /// volatile JS heap memory and are NEVER persisted to `SharedPreferences`
  /// (`localStorage`). Long-lived session refresh on Web must use an
  /// `HttpOnly; Secure; SameSite=None` cookie issued by `Dorm-Api`.
  String? _webMemoryAccessToken;
  String? _webMemoryRefreshToken;

  SecureCredentialStorage([
    FlutterSecureStorage? storage,
    @visibleForTesting bool? isWebOverride,
  ]) : _storage = storage ?? defaultSecureStorage,
       _isWeb = isWebOverride ?? kIsWeb;

  static const String _keyAccessToken = 'auth_access_token';
  static const String _keyRefreshToken = 'auth_refresh_token';
  static const String _keyBiometricEnabled = 'auth_biometric_enabled';
  static const String _legacyWorkspaceDataKey =
      'auth_encrypted_workspace_cache';
  static const String _legacyWorkspaceSchemaKey =
      'auth_workspace_cache_schema_version';

  Future<void> _removeLegacyWebKey(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.containsKey(key)) {
        await prefs.remove(key);
      }
    } catch (_) {
      // Never block memory-only token operations if web storage is unavailable.
    }
  }

  Future<void> _writePreference(String key, String value) async {
    if (_isWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, value);
      return;
    }
    await _storage.write(key: key, value: value);
  }

  Future<String?> _readPreference(String key) async {
    if (_isWeb) {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(key);
    }
    return _storage.read(key: key);
  }

  @override
  Future<void> saveAccessToken(String token) async {
    if (_isWeb) {
      _webMemoryAccessToken = token;
      await _removeLegacyWebKey(_keyAccessToken);
      return;
    }
    await _storage.write(key: _keyAccessToken, value: token);
  }

  @override
  Future<String?> getAccessToken() async {
    if (_isWeb) {
      return _webMemoryAccessToken;
    }
    return _storage.read(key: _keyAccessToken);
  }

  @override
  Future<void> deleteAccessToken() async {
    if (_isWeb) {
      _webMemoryAccessToken = null;
      await _removeLegacyWebKey(_keyAccessToken);
      return;
    }
    await _storage.delete(key: _keyAccessToken);
  }

  @override
  Future<void> saveRefreshToken(String token) async {
    if (_isWeb) {
      _webMemoryRefreshToken = token;
      await _removeLegacyWebKey(_keyRefreshToken);
      return;
    }
    await _storage.write(key: _keyRefreshToken, value: token);
  }

  @override
  Future<String?> getRefreshToken() async {
    if (_isWeb) {
      return _webMemoryRefreshToken;
    }
    return _storage.read(key: _keyRefreshToken);
  }

  @override
  Future<void> deleteRefreshToken() async {
    if (_isWeb) {
      _webMemoryRefreshToken = null;
      await _removeLegacyWebKey(_keyRefreshToken);
      return;
    }
    await _storage.delete(key: _keyRefreshToken);
  }

  @override
  Future<void> setBiometricEnabled(bool enabled) =>
      _writePreference(_keyBiometricEnabled, enabled.toString());

  @override
  Future<bool> isBiometricEnabled() async {
    final val = await _readPreference(_keyBiometricEnabled);
    return val == 'true';
  }

  @override
  Future<void> clearAll() async {
    _webMemoryAccessToken = null;
    _webMemoryRefreshToken = null;
    if (_isWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyAccessToken);
      await prefs.remove(_keyRefreshToken);
      await prefs.remove(_keyBiometricEnabled);
      await prefs.remove(_legacyWorkspaceDataKey);
      await prefs.remove(_legacyWorkspaceSchemaKey);
      return;
    }
    await _storage.deleteAll();
  }
}
