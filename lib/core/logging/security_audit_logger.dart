import 'package:flutter/foundation.dart';

import 'log_redactor.dart';

abstract class ISecurityAuditLogger {
  void logEvent(String eventName, [Map<String, dynamic>? metadata]);
}

/// Debug-only audit logger. Every event name is redacted and metadata is
/// passed through [LogRedactor] (`SEC-09`) so tokens, emails, phone numbers,
/// Aadhaar-like numbers and URL queries can never reach the console.
class SecurityAuditLogger implements ISecurityAuditLogger {
  const SecurityAuditLogger();

  @override
  void logEvent(String eventName, [Map<String, dynamic>? metadata]) {
    if (kDebugMode) {
      final meta = LogRedactor.describeMetadata(metadata);
      final metaStr = meta.isNotEmpty ? ' | Metadata: $meta' : '';
      debugPrint(
        '🔒 [SECURITY AUDIT] Event: ${LogRedactor.redactText(eventName)}$metaStr',
      );
    }
  }
}
