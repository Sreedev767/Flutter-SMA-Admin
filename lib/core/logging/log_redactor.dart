import 'dart:convert';

/// Central log redaction (`SEC-09`). Every string that may reach a console,
/// crash reporter or audit sink MUST pass through [LogRedactor] first.
abstract final class LogRedactor {
  static const String redacted = '[REDACTED]';

  /// Lower-cased header names whose values are always masked.
  static const Set<String> _sensitiveHeaders = {
    'authorization',
    'proxy-authorization',
    'cookie',
    'set-cookie',
    'x-api-key',
    'x-auth-token',
    'x-csrf-token',
    'idempotency-key',
  };

  /// Lower-cased substrings that mark a map key / query param as sensitive.
  static const List<String> _sensitiveKeyFragments = [
    'token',
    'password',
    'passwd',
    'secret',
    'otp',
    'authorization',
    'jwt',
    'cookie',
    'signature',
    'signedurl',
    'aadhaar',
    'aadhar',
    'govtid',
    'phone',
    'mobile',
    'email',
    'query',
    'publicid',
    'passport',
  ];

  static final RegExp _jwtPattern = RegExp(
    r'eyJ[A-Za-z0-9_-]{5,}\.[A-Za-z0-9_-]{5,}\.[A-Za-z0-9_-]*',
  );
  static final RegExp _bearerPattern = RegExp(
    r'Bearer\s+[A-Za-z0-9\-._~+/]+=*',
    caseSensitive: false,
  );
  static final RegExp _emailPattern = RegExp(
    r'[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}',
  );
  static final RegExp _aadhaarPattern = RegExp(r'\b\d{4}[\s-]?\d{4}[\s-]?\d{4}\b');
  static final RegExp _phonePattern = RegExp(r'(?<!\d)(?:\+?91[\s-]?)?[6-9]\d{9}(?!\d)');
  static final RegExp _urlQueryPattern = RegExp(r'\?[^\s"\x27]+');

  static bool isSensitiveKey(String key) {
    final lower = key.toLowerCase().replaceAll(RegExp(r'[_\-\s]'), '');
    return _sensitiveKeyFragments.any(lower.contains);
  }

  /// Redacts free text: JWTs, bearer tokens, emails, Aadhaar-like 12 digits,
  /// Indian mobile numbers, and URL query strings.
  static String redactText(String? input) {
    if (input == null || input.isEmpty) return '';
    var out = input;
    out = out.replaceAll(_jwtPattern, redacted);
    out = out.replaceAll(_bearerPattern, 'Bearer $redacted');
    out = out.replaceAll(_urlQueryPattern, '?$redacted');
    out = out.replaceAll(_emailPattern, redacted);
    out = out.replaceAll(_aadhaarPattern, redacted);
    out = out.replaceAll(_phonePattern, redacted);
    return out;
  }

  /// Returns only `scheme://host[:port]/path` (query + fragment + userinfo
  /// stripped) so PII in `?query=<phone>` / `?publicId=<kyc>` is never logged.
  static String redactUri(Uri uri) {
    final port = uri.hasPort ? ':${uri.port}' : '';
    final base = '${uri.scheme}://${uri.host}$port${uri.path}';
    return uri.hasQuery ? '$base?$redacted' : base;
  }

  /// Case-insensitive header redaction.
  static Map<String, dynamic> redactHeaders(Map<String, dynamic> headers) {
    final out = <String, dynamic>{};
    headers.forEach((key, value) {
      final lower = key.toLowerCase();
      out[key] = (_sensitiveHeaders.contains(lower) || isSensitiveKey(lower))
          ? redacted
          : value;
    });
    return out;
  }

  /// Redacts structured metadata for audit events (recursive).
  static Map<String, dynamic> redactMetadata(Map<String, dynamic> metadata) {
    final out = <String, dynamic>{};
    metadata.forEach((key, value) {
      out[key] = isSensitiveKey(key) ? redacted : _redactValue(value);
    });
    return out;
  }

  static dynamic _redactValue(dynamic value) {
    if (value is String) return redactText(value);
    if (value is Map) {
      return redactMetadata(Map<String, dynamic>.from(value));
    }
    if (value is Iterable) return value.map(_redactValue).toList();
    return value;
  }

  /// Safe single-line rendering of metadata for `debugPrint`.
  static String describeMetadata(Map<String, dynamic>? metadata) {
    if (metadata == null || metadata.isEmpty) return '';
    return jsonEncode(
      redactMetadata(metadata),
      toEncodable: (o) => redactText(o.toString()),
    );
  }
}
