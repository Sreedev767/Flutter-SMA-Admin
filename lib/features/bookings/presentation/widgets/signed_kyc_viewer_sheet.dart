import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:printing/printing.dart';

import '../../../../core/design/design.dart';
import '../../infrastructure/dtos/booking_dtos.dart';

/// Maximum accepted KYC payload (the upload limit is 5 MB; allow headroom).
const int kMaxKycViewBytes = 10 * 1024 * 1024;

/// In-memory KYC document payload. Never written to disk.
class KycDocumentBytes {
  final Uint8List bytes;
  final bool isPdf;

  const KycDocumentBytes({required this.bytes, required this.isPdf});
}

typedef KycBytesFetcher = Future<KycDocumentBytes> Function(String signedUrl);
typedef KycPdfRasterizer = Future<List<Uint8List>> Function(Uint8List pdfBytes);

/// Fetches a signed KYC URL into memory (`SEC-08`).
///
/// * `https` only: any other scheme is rejected before a request is made.
/// * Uses a DEDICATED [Dio] with no interceptors so the DormIn bearer token is
///   never sent to the third-party storage host.
/// * No redirects to non-HTTPS targets; response capped at [kMaxKycViewBytes].
Future<KycDocumentBytes> fetchKycDocumentBytes(
  String signedUrl, {
  Dio? dio,
}) async {
  final uri = Uri.tryParse(signedUrl.trim());
  if (uri == null || uri.scheme.toLowerCase() != 'https' || uri.host.isEmpty) {
    throw const FormatException(
      'KYC document link is not a secure https URL and was blocked.',
    );
  }

  final client = dio ?? Dio();
  final response = await client.getUri<List<int>>(
    uri,
    options: Options(
      responseType: ResponseType.bytes,
      followRedirects: true,
      maxRedirects: 3,
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      headers: const {'Accept': 'image/*,application/pdf'},
    ),
  );

  final raw = response.data;
  if (raw == null || raw.isEmpty) {
    throw const FormatException('KYC document is empty.');
  }
  if (raw.length > kMaxKycViewBytes) {
    throw const FormatException('KYC document is too large to preview.');
  }
  final bytes = raw is Uint8List ? raw : Uint8List.fromList(raw);
  final isPdf =
      bytes.length > 4 &&
      bytes[0] == 0x25 && // %
      bytes[1] == 0x50 && // P
      bytes[2] == 0x44 && // D
      bytes[3] == 0x46; // F
  return KycDocumentBytes(bytes: bytes, isPdf: isPdf);
}

Future<List<Uint8List>> _defaultPdfRasterizer(Uint8List pdfBytes) async {
  final pages = <Uint8List>[];
  await for (final page in Printing.raster(
    pdfBytes,
    pages: const [0, 1, 2],
    dpi: 110,
  )) {
    pages.add(await page.toPng());
  }
  return pages;
}

/// Ephemeral, in-app-only viewer for a time-limited signed KYC document
/// (`SEC-08`). The document is held only in memory, rendered with
/// `Image.memory`, evicted from Flutter's global `imageCache`, and overwritten
/// when the sheet closes. It is NEVER handed to an external browser.
class SignedKycViewerSheet extends StatefulWidget {
  final SignedKycUrlDto signedKyc;
  final KycBytesFetcher? fetcher;
  final KycPdfRasterizer? pdfRasterizer;

  const SignedKycViewerSheet({
    super.key,
    required this.signedKyc,
    this.fetcher,
    this.pdfRasterizer,
  });

  @override
  State<SignedKycViewerSheet> createState() => _SignedKycViewerSheetState();
}

class _SignedKycViewerSheetState extends State<SignedKycViewerSheet> {
  late int _secondsRemaining;
  Timer? _timer;

  bool _loading = true;
  String? _error;
  Uint8List? _documentBytes;
  final List<Uint8List> _pageImages = [];
  final List<MemoryImage> _providers = [];
  bool _pdfPreviewUnavailable = false;

  @override
  void initState() {
    super.initState();
    _secondsRemaining = widget.signedKyc.expiresInSeconds.clamp(1, 300);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining -= 1);
        if (_secondsRemaining <= 0) _purgeDocument();
      } else {
        _timer?.cancel();
      }
    });
    _load();
  }

  Future<void> _load() async {
    try {
      final fetcher = widget.fetcher ?? fetchKycDocumentBytes;
      final doc = await fetcher(widget.signedKyc.signedUrl);
      if (!mounted) {
        _wipe(doc.bytes);
        return;
      }
      _documentBytes = doc.bytes;
      if (doc.isPdf) {
        try {
          final rasterizer = widget.pdfRasterizer ?? _defaultPdfRasterizer;
          final pages = await rasterizer(doc.bytes);
          if (!mounted) {
            for (final p in pages) {
              _wipe(p);
            }
            _wipe(doc.bytes);
            return;
          }
          _pageImages.addAll(pages);
          _pdfPreviewUnavailable = pages.isEmpty;
        } catch (_) {
          _pdfPreviewUnavailable = true;
        }
      } else {
        _pageImages.add(doc.bytes);
      }
      for (final bytes in _pageImages) {
        _providers.add(MemoryImage(bytes));
      }
      setState(() => _loading = false);
    } on FormatException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Unable to load the private KYC document.');
      }
    } finally {
      if (mounted && _error != null) {
        setState(() => _loading = false);
      }
    }
  }

  static void _wipe(Uint8List bytes) {
    try {
      bytes.fillRange(0, bytes.length, 0);
    } catch (_) {
      // Unmodifiable views cannot be overwritten; they are still dereferenced.
    }
  }

  /// Evicts decoded images from the global cache and overwrites buffers.
  void _purgeDocument() {
    for (final provider in _providers) {
      provider.evict();
    }
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
    for (final page in _pageImages) {
      _wipe(page);
    }
    final doc = _documentBytes;
    if (doc != null) _wipe(doc);
    _providers.clear();
    _pageImages.clear();
    _documentBytes = null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _purgeDocument();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    final expired = _secondsRemaining <= 0;
    final statusTone = expired ? c.danger : c.success;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: DesignSpacing.s12,
            vertical: DesignSpacing.s8,
          ),
          decoration: DesignRadii.decoration(
            color: statusTone.background,
            radius: DesignRadii.chip,
            borderColor: statusTone.border,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                expired
                    ? CupertinoIcons.clock_fill
                    : CupertinoIcons.lock_shield_fill,
                size: 15,
                color: statusTone.foreground,
              ),
              const SizedBox(width: DesignSpacing.s8),
              Flexible(
                child: Text(
                  expired
                      ? 'Signed URL Expired — Close & request a fresh token'
                      : 'Private Signed Link · Expires in ${_secondsRemaining}s',
                  style: t.labelCompact
                      .copyWith(
                        fontWeight: FontWeight.w700,
                        color: statusTone.foreground,
                      )
                      .tabular,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: DesignSpacing.s16),
        _buildBody(context, expired),
      ],
    );
  }

  Widget _buildBody(BuildContext context, bool expired) {
    final c = context.designColors;

    if (expired) {
      return const _KycMessageCard(
        key: Key('kyc_viewer_expired'),
        icon: CupertinoIcons.clock_fill,
        message: 'Signed KYC session expired.',
      );
    }
    if (_loading) {
      return const SizedBox(
        key: Key('kyc_viewer_loading'),
        height: 200,
        child: Center(child: CupertinoActivityIndicator(radius: 14)),
      );
    }
    if (_error != null) {
      return _KycMessageCard(
        key: const Key('kyc_viewer_error'),
        icon: CupertinoIcons.exclamationmark_triangle_fill,
        message: _error!,
      );
    }
    if (_pdfPreviewUnavailable || _providers.isEmpty) {
      return const _KycMessageCard(
        key: Key('kyc_viewer_pdf_unavailable'),
        icon: CupertinoIcons.doc_richtext,
        message:
            'This PDF cannot be previewed on this device. For privacy, KYC '
            'documents are never opened in an external browser.',
      );
    }
    return Column(
      key: const Key('kyc_viewer_content'),
      children: [
        for (final provider in _providers)
          Padding(
            padding: const EdgeInsets.only(bottom: DesignSpacing.s12),
            child: ClipRRect(
              borderRadius: DesignRadii.tileBorderRadius,
              child: Container(
                constraints: const BoxConstraints(maxHeight: 420),
                color: c.surfaceSecondary,
                child: Image(
                  image: provider,
                  fit: BoxFit.contain,
                  gaplessPlayback: false,
                  errorBuilder: (_, _, _) => const _KycMessageCard(
                    icon: CupertinoIcons.doc_fill,
                    message: 'Unable to render this document.',
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _KycMessageCard extends StatelessWidget {
  final IconData icon;
  final String message;

  const _KycMessageCard({super.key, required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    return AppCard(
      backgroundColor: c.surfaceSecondary,
      child: Column(
        children: [
          Icon(icon, size: 38, color: c.brandPrimary),
          const SizedBox(height: DesignSpacing.s8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: t.bodyStrong.copyWith(color: c.textPrimary),
          ),
        ],
      ),
    );
  }
}
