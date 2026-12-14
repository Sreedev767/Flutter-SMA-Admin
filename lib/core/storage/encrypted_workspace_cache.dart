import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'secure_credential_storage.dart';

abstract class IEncryptedWorkspaceCache {
  Future<void> saveWorkspaceData(Map<String, dynamic> data);
  Future<Map<String, dynamic>?> getWorkspaceData();
  Future<void> clearCache();
  Future<bool> hasValidCache();
}

class EncryptedWorkspaceCache implements IEncryptedWorkspaceCache {
  final FlutterSecureStorage _storage;
  final bool _isWeb;
  static const int currentSchemaVersion = 3;
  static const String _keyWorkspaceData = 'auth_encrypted_workspace_cache';
  static const String _keySchemaVersion = 'auth_workspace_cache_schema_version';

  /// Credential keys that MUST NEVER be persisted inside the workspace cache
  /// (`SEC-01` / `SEC-02`).
  static const Set<String> _forbiddenCredentialKeys = {
    'accesstoken',
    'refreshtoken',
    'token',
    'jwt',
    'password',
    'authorization',
    'secret',
  };

  EncryptedWorkspaceCache([
    FlutterSecureStorage? storage,
    @visibleForTesting bool? isWebOverride,
  ]) : _storage = storage ?? SecureCredentialStorage.defaultSecureStorage,
       _isWeb = isWebOverride ?? kIsWeb;

  static Map<String, dynamic> _stripCredentials(Map<String, dynamic> source) {
    final clean = <String, dynamic>{};
    for (final entry in source.entries) {
      final lower = entry.key.toLowerCase();
      if (_forbiddenCredentialKeys.contains(lower)) {
        continue;
      }
      final val = entry.value;
      if (val is Map) {
        clean[entry.key] = _stripCredentials(Map<String, dynamic>.from(val));
      } else {
        clean[entry.key] = val;
      }
    }
    return clean;
  }

  Future<void> _write(String key, String value) async {
    if (_isWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, value);
      return;
    }
    await _storage.write(key: key, value: value);
  }

  Future<String?> _read(String key) async {
    if (_isWeb) {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(key);
    }
    return _storage.read(key: key);
  }

  Future<void> _delete(String key) async {
    if (_isWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(key);
      return;
    }
    await _storage.delete(key: key);
  }

  @override
  Future<void> saveWorkspaceData(Map<String, dynamic> data) async {
    final payload = _stripCredentials(data);
    payload['_metadata'] = {
      'schemaVersion': currentSchemaVersion,
      'updatedAt': DateTime.now().toIso8601String(),
    };

    final jsonString = json.encode(payload);
    await _write(_keyWorkspaceData, jsonString);
    await _write(_keySchemaVersion, currentSchemaVersion.toString());
  }

  @override
  Future<Map<String, dynamic>?> getWorkspaceData() async {
    try {
      final storedVersionStr = await _read(_keySchemaVersion);
      final storedVersion = int.tryParse(storedVersionStr ?? '1') ?? 1;

      final rawData = await _read(_keyWorkspaceData);
      if (rawData == null || rawData.isEmpty) return null;

      final Map<String, dynamic> decoded = _stripCredentials(
        Map<String, dynamic>.from(json.decode(rawData) as Map),
      );

      // Perform non-breaking schema migration if version changed (also purges
      // any pre-hardening `accessToken` persisted in older schema v1/v2 caches).
      if (storedVersion < currentSchemaVersion) {
        decoded['_migratedFromVersion'] = storedVersion;
        await saveWorkspaceData(decoded);
      }

      return decoded;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> hasValidCache() async {
    final data = await getWorkspaceData();
    return data != null && data.isNotEmpty;
  }

  @override
  Future<void> clearCache() async {
    await _delete(_keyWorkspaceData);
    await _delete(_keySchemaVersion);
  }
}
