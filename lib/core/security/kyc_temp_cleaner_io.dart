import 'dart:io';

/// Deletes any legacy/temporary KYC or ID proof files stored under
/// `Directory.systemTemp/dormin_doc_proofs` on native mobile/desktop platforms (`SEC-08`).
Future<void> purgeTempDocumentCachePlatform() async {
  try {
    final dir = Directory(
      '${Directory.systemTemp.path}${Platform.pathSeparator}dormin_doc_proofs',
    );
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  } catch (_) {
    // Best-effort cleanup; never block logout or form dismissal.
  }
}
