import 'dart:typed_data';

import 'kyc_temp_cleaner_stub.dart'
    if (dart.library.io) 'kyc_temp_cleaner_io.dart';

/// Cross-platform KYC buffer & temp-file hygiene utility (`SEC-08`).
///
/// * Overwrites in-memory `Uint8List` KYC / ID proof buffers with zeros when
///   uploads finish or pages dispose so sensitive scans do not linger on heap.
/// * Purges any residual `systemTemp/dormin_doc_proofs/` files on native
///   platforms without importing `dart:io` into Web builds.
abstract final class KycTempCleaner {
  static void zeroizeBytes(Uint8List? bytes) {
    if (bytes == null || bytes.isEmpty) return;
    try {
      bytes.fillRange(0, bytes.length, 0);
    } catch (_) {
      // Unmodifiable views cannot be overwritten; caller should drop reference.
    }
  }

  static Future<void> purgeTempDocumentCache() =>
      purgeTempDocumentCachePlatform();
}
