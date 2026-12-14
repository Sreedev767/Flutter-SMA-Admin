import 'package:flutter/material.dart';
import '../../../../core/design_system/theme/app_theme_extension.dart';
import '../../../../core/validation/presentation/document_acquisition_sheet.dart';

class DocumentProofUploader extends StatefulWidget {
  final String? initialFilePath;
  final int? initialFileSizeInBytes;
  final ValueChanged<String> onFileSelected;
  final ValueChanged<PickedDocumentFile?>? onDocumentSelected;
  final DocumentSourcePickerCallback? onPickFromSource;

  const DocumentProofUploader({
    super.key,
    this.initialFilePath,
    this.initialFileSizeInBytes,
    required this.onFileSelected,
    this.onDocumentSelected,
    this.onPickFromSource,
  });

  @override
  State<DocumentProofUploader> createState() => _DocumentProofUploaderState();
}

class _DocumentProofUploaderState extends State<DocumentProofUploader> {
  String? _selectedPath;
  int? _selectedSizeBytes;

  bool get _hasSelectedFile =>
      _selectedPath != null && _selectedPath!.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _selectedPath = widget.initialFilePath;
    _selectedSizeBytes = widget.initialFileSizeInBytes;
  }

  @override
  void didUpdateWidget(covariant DocumentProofUploader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialFilePath != widget.initialFilePath) {
      _selectedPath = widget.initialFilePath;
      _selectedSizeBytes = widget.initialFileSizeInBytes;
    }
  }

  void _handleUploadTap() {
    DocumentAcquisitionSheet.show(
      context: context,
      initialFilePath: _selectedPath,
      initialFileSizeInBytes: _selectedSizeBytes,
      onPickFromSource: widget.onPickFromSource,
      onFileSelected: (path) {
        if (mounted) {
          setState(() {
            _selectedPath = path;
            if (path.trim().isEmpty) {
              _selectedSizeBytes = null;
            }
          });
        }
        widget.onFileSelected(path);
      },
      onDocumentSelected: (doc) {
        if (mounted) {
          setState(() {
            _selectedSizeBytes = doc?.effectiveSizeInBytes;
          });
        }
        widget.onDocumentSelected?.call(doc);
      },
    );
  }

  String _extractDisplayFileName(String rawPath) {
    final cleaned = rawPath.trim().split('/').last.split('\\').last;
    // Strip leading numeric timestamp prefix if staged in temp directory
    return cleaned.replaceFirst(RegExp(r'^\d{10,}_'), '');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.semanticColors;
    final hasFile = _hasSelectedFile;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Document Proof',
          style: TextStyle(
            color: colors.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          key: const Key('document_proof_uploader_tap_area'),
          onTap: _handleUploadTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            decoration: BoxDecoration(
              color: colors.surfaceContainer,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: hasFile ? colors.brandPrimary : colors.border,
                width: 1.5,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.background,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    hasFile
                        ? Icons.check_circle_outline_rounded
                        : Icons.cloud_upload_outlined,
                    color: hasFile ? colors.brandPrimary : colors.textSecondary,
                    size: 24,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  hasFile
                      ? 'Attached: ${_extractDisplayFileName(_selectedPath!)}'
                      : 'Click to upload ID proof',
                  style: TextStyle(
                    color: hasFile ? colors.brandPrimary : colors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  hasFile
                      ? 'Tap to replace or remove file'
                      : 'JPG, JPEG, PNG or PDF (Max 5 MB)',
                  style: TextStyle(color: colors.textMuted, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
