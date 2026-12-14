import 'dart:convert';

class JwtDecoderUtil {
  static Map<String, dynamic>? decodePayload(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;

      final payload = parts[1];
      final normalized = base64Url.normalize(payload);
      final resp = utf8.decode(base64Url.decode(normalized));
      final payloadMap = json.decode(resp);

      if (payloadMap is Map<String, dynamic>) {
        return payloadMap;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  static DateTime? getExpirationDate(String token, {int clockDriftSeconds = 30}) {
    final payload = decodePayload(token);
    if (payload == null || !payload.containsKey('exp')) return null;

    final exp = payload['exp'];
    if (exp is int) {
      return DateTime.fromMillisecondsSinceEpoch(exp * 1000);
    }
    return null;
  }

  static bool isExpired(String token, {int clockDriftSeconds = 30}) {
    final expirationDate = getExpirationDate(token, clockDriftSeconds: clockDriftSeconds);
    if (expirationDate == null) return true;

    final now = DateTime.now().add(Duration(seconds: clockDriftSeconds));
    return now.isAfter(expirationDate);
  }

  static bool isExpiringSoon(
    String token, {
    Duration refreshWindow = const Duration(minutes: 5),
    int clockDriftSeconds = 30,
  }) {
    final expirationDate = getExpirationDate(token, clockDriftSeconds: clockDriftSeconds);
    if (expirationDate == null) return true;

    final threshold = DateTime.now().add(refreshWindow).add(Duration(seconds: clockDriftSeconds));
    return threshold.isAfter(expirationDate);
  }
}
