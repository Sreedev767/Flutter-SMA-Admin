import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../design_system/layouts/modal_sheet_scaffold.dart';
import '../../design_system/theme/app_theme_extension.dart';
import '../domain/value_objects/govt_id_document.dart';

enum DocumentSourceOption { camera, gallery, files }

class PickedDocumentFile {
  final String path;
  final String name;
  final int sizeInBytes;
  final Uint8List? bytes;

  const PickedDocumentFile({
    required this.path,
    required this.name,
    required this.sizeInBytes,
    this.bytes,
  });

  int get effectiveSizeInBytes =>
      sizeInBytes > 0 ? sizeInBytes : (bytes?.length ?? 0);
}

typedef DocumentSourcePickerCallback =
    Future<PickedDocumentFile?> Function(DocumentSourceOption source);

class DocumentAcquisitionSheet extends StatefulWidget {
  final String? initialFilePath;
  final int? initialFileSizeInBytes;
  final ValueChanged<String> onFileSelected;
  final ValueChanged<PickedDocumentFile?>? onDocumentSelected;
  final DocumentSourcePickerCallback? onPickFromSource;

  const DocumentAcquisitionSheet({
    super.key,
    this.initialFilePath,
    this.initialFileSizeInBytes,
    required this.onFileSelected,
    this.onDocumentSelected,
    this.onPickFromSource,
  });

  static Future<void> show({
    required BuildContext context,
    String? initialFilePath,
    int? initialFileSizeInBytes,
    required ValueChanged<String> onFileSelected,
    ValueChanged<PickedDocumentFile?>? onDocumentSelected,
    DocumentSourcePickerCallback? onPickFromSource,
  }) {
    return ModalSheetScaffold.show(
      context: context,
      useRootNavigator: true,
      title: 'Acquire Document Proof',
      subtitle: 'Attach a clear copy of Government ID (JPG, JPEG, PNG, PDF)',
      body: DocumentAcquisitionSheet(
        initialFilePath: initialFilePath,
        initialFileSizeInBytes: initialFileSizeInBytes,
        onFileSelected: onFileSelected,
        onDocumentSelected: onDocumentSelected,
        onPickFromSource: onPickFromSource,
      ),
    );
  }

  @override
  State<DocumentAcquisitionSheet> createState() =>
      _DocumentAcquisitionSheetState();
}

class _DocumentAcquisitionSheetState extends State<DocumentAcquisitionSheet> {
  final GlobalKey _entryPointKey = GlobalKey();
  String? _currentFilePath;
  int? _currentFileSizeBytes;
  bool _isAcquiring = false;
  String? _errorMessage;

  bool get _hasAttachedFile =>
      _currentFilePath != null && _currentFilePath!.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _currentFilePath = widget.initialFilePath;
    _currentFileSizeBytes = widget.initialFileSizeInBytes;
  }

  @override
  void didUpdateWidget(covariant DocumentAcquisitionSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialFilePath != widget.initialFilePath) {
      _currentFilePath = widget.initialFilePath;
      _currentFileSizeBytes = widget.initialFileSizeInBytes;
    }
  }

  void _handleRemoveAttachment() {
    if (_isAcquiring) return;
    setState(() {
      _currentFilePath = '';
      _currentFileSizeBytes = null;
      _errorMessage = null;
    });
    widget.onFileSelected('');
    widget.onDocumentSelected?.call(null);
  }

  Future<void> _showCompactSourceMenu() async {
    if (_isAcquiring) return;

    final buttonContext = _entryPointKey.currentContext ?? context;
    final renderBox = buttonContext.findRenderObject() as RenderBox?;
    final overlay =
        Overlay.of(context, rootOverlay: true).context.findRenderObject()
            as RenderBox?;

    RelativeRect position = const RelativeRect.fromLTRB(24, 300, 24, 100);
    if (renderBox != null && overlay != null) {
      final offset = renderBox.localToGlobal(Offset.zero, ancestor: overlay);
      position = RelativeRect.fromLTRB(
        offset.dx,
        offset.dy + renderBox.size.height + 6,
        overlay.size.width - offset.dx - renderBox.size.width,
        overlay.size.height - offset.dy,
      );
    }

    final colors = context.semanticColors;

    final selectedSource = await showMenu<DocumentSourceOption>(
      context: context,
      useRootNavigator: true,
      position: position,
      color: colors.surfaceContainer,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.border),
      ),
      items: [
        _buildSourceMenuItem(
          value: DocumentSourceOption.camera,
          icon: Icons.camera_alt_outlined,
          title: 'Camera',
          subtitle: 'Capture photo using camera',
        ),
        _buildSourceMenuItem(
          value: DocumentSourceOption.gallery,
          icon: Icons.photo_library_outlined,
          title: 'Photo Gallery',
          subtitle: 'Select image from gallery',
        ),
        _buildSourceMenuItem(
          value: DocumentSourceOption.files,
          icon: Icons.folder_open_rounded,
          title: 'Browse Files',
          subtitle: 'Select JPG, JPEG, PNG or PDF (Max 5 MB)',
        ),
      ],
    );

    if (!mounted || selectedSource == null) return;
    await _handleSourceSelected(selectedSource);
  }

  PopupMenuEntry<DocumentSourceOption> _buildSourceMenuItem({
    required DocumentSourceOption value,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final colors = context.semanticColors;
    return PopupMenuItem<DocumentSourceOption>(
      key: ValueKey('source_option_${value.name}'),
      value: value,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: colors.background,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: colors.brandPrimary, size: 20),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(color: colors.textSecondary, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleSourceSelected(DocumentSourceOption source) async {
    if (_isAcquiring) return;
    setState(() {
      _isAcquiring = true;
      _errorMessage = null;
    });

    try {
      final pickedFile = widget.onPickFromSource != null
          ? await widget.onPickFromSource!(source)
          : await _acquireFromNativePicker(source);

      if (!mounted) return;

      // User cancelled the native picker; keep current selection intact.
      if (pickedFile == null) {
        return;
      }

      final validationPath = pickedFile.path.trim().isNotEmpty
          ? pickedFile.path.trim()
          : pickedFile.name.trim();
      final effectiveSize = pickedFile.effectiveSizeInBytes;
      final doc = GovtIdDocument(
        validationPath,
        isRequired: true,
        fileSizeInBytes: effectiveSize,
        fileBytes: pickedFile.bytes,
        requireExistingFile: widget.onPickFromSource == null,
      );

      if (!doc.isValid) {
        setState(() {
          _errorMessage = doc.errorMessage ?? 'Selected document is invalid.';
        });
        return;
      }

      if (widget.onPickFromSource == null &&
          (pickedFile.bytes == null || pickedFile.bytes!.isEmpty)) {
        setState(() {
          _errorMessage =
              'Unable to read file bytes from the selected document. Please try again.';
        });
        return;
      }

      setState(() {
        _currentFilePath = validationPath;
        _currentFileSizeBytes = effectiveSize;
        _errorMessage = null;
      });
      widget.onFileSelected(validationPath);
      widget.onDocumentSelected?.call(pickedFile);

      if (mounted) {
        Navigator.of(context).pop();
      }
    } on PlatformException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = _mapPlatformExceptionMessage(e);
      });
    } on FormatException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message.isNotEmpty
            ? e.message
            : 'Unable to read the selected file.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to attach file. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isAcquiring = false;
        });
      }
    }
  }

  Future<PickedDocumentFile?> _acquireFromNativePicker(
    DocumentSourceOption source,
  ) async {
    switch (source) {
      case DocumentSourceOption.camera:
      case DocumentSourceOption.gallery:
        final picker = ImagePicker();
        final xFile = await picker.pickImage(
          source: source == DocumentSourceOption.camera
              ? ImageSource.camera
              : ImageSource.gallery,
          imageQuality: 85,
        );
        if (xFile == null) return null;

        final fileName = _extractFileName(
          xFile.name.isNotEmpty ? xFile.name : xFile.path,
        );
        final declaredLength = await xFile.length();
        if (declaredLength > GovtIdDocument.maxFileSizeBytes) {
          return PickedDocumentFile(
            path: fileName,
            name: fileName,
            sizeInBytes: declaredLength,
          );
        }

        final bytes = await xFile.readAsBytes();
        return PickedDocumentFile(
          path: fileName,
          name: fileName,
          sizeInBytes: bytes.length,
          bytes: bytes,
        );

      case DocumentSourceOption.files:
        final result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: GovtIdDocument.supportedExtensions,
          withData: true,
        );
        if (result == null || result.files.isEmpty) return null;

        final platformFile = result.files.first;
        final fileName = _extractFileName(
          platformFile.name.isNotEmpty
              ? platformFile.name
              : (platformFile.path ?? 'document.pdf'),
        );
        final sizeBytes = platformFile.size > 0
            ? platformFile.size
            : (platformFile.bytes?.length ?? 0);
        if (sizeBytes > GovtIdDocument.maxFileSizeBytes) {
          return PickedDocumentFile(
            path: fileName,
            name: fileName,
            sizeInBytes: sizeBytes,
          );
        }

        final bytes = platformFile.bytes;
        if (bytes == null || bytes.isEmpty) {
          throw const FormatException(
            'Unable to read file bytes from the selected document. Please try again.',
          );
        }
        return PickedDocumentFile(
          path: fileName,
          name: fileName,
          sizeInBytes: bytes.length,
          bytes: bytes,
        );
    }
  }

  String _mapPlatformExceptionMessage(PlatformException e) {
    final code = e.code.toLowerCase();
    if (code.contains('denied') || code.contains('permission')) {
      return 'Permission denied. Please allow camera or storage access in settings.';
    }
    if (code.contains('camera_access') ||
        code.contains('no_available_camera')) {
      return 'Camera is unavailable on this device.';
    }
    return e.message ?? 'Could not open device file picker.';
  }

  String _extractFileName(String rawPath) {
    return rawPath.trim().split('/').last.split('\\').last;
  }

  String? _formatAttachedFileSize(int? bytes) {
    if (bytes == null || bytes <= 0) return null;
    if (bytes < 1024) return '$bytes B';
    final kb = bytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
    final mb = kb / 1024;
    return '${mb.toStringAsFixed(2)} MB';
  }

  IconData _resolveFileIcon(String path) {
    final ext = _extractFileName(path).split('.').last.toLowerCase();
    if (ext == 'pdf') {
      return Icons.picture_as_pdf_outlined;
    }
    return Icons.image_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.semanticColors;
    final hasFile = _hasAttachedFile;
    final attachedName = hasFile ? _extractFileName(_currentFilePath!) : '';
    final attachedSize = hasFile
        ? _formatAttachedFileSize(_currentFileSizeBytes)
        : null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasFile) ...[
          Container(
            key: const Key('attached_document_card'),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surfaceContainer,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.brandPrimary),
            ),
            child: Row(
              children: [
                Icon(
                  _resolveFileIcon(_currentFilePath!),
                  color: colors.brandPrimary,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        attachedSize != null
                            ? 'Attached Document • $attachedSize'
                            : 'Attached Document',
                        style: TextStyle(
                          color: colors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        attachedName,
                        style: TextStyle(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  key: const Key('remove_attached_document_button'),
                  tooltip: 'Remove attachment',
                  icon: Icon(
                    Icons.close_rounded,
                    color: colors.danger,
                    size: 20,
                  ),
                  onPressed: _isAcquiring ? null : _handleRemoveAttachment,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        if (_errorMessage != null) ...[
          Container(
            key: const Key('attachment_error_banner'),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: colors.danger.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.danger.withValues(alpha: 0.4)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.error_outline_rounded,
                  color: colors.danger,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(
                      color: colors.danger,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        InkWell(
          key: const Key('primary_attachment_entry_point'),
          onTap: _isAcquiring ? null : _showCompactSourceMenu,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            key: _entryPointKey,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            decoration: BoxDecoration(
              color: colors.surfaceContainer,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: colors.brandPrimary.withValues(alpha: 0.5),
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.background,
                    shape: BoxShape.circle,
                  ),
                  child: _isAcquiring
                      ? SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colors.brandPrimary,
                          ),
                        )
                      : Icon(
                          Icons.upload_file_rounded,
                          color: colors.brandPrimary,
                          size: 24,
                        ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasFile
                            ? 'Replace Attached Document'
                            : 'Select Document to Attach',
                        style: TextStyle(
                          color: colors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'JPG, JPEG, PNG or PDF (Max 5 MB)',
                        style: TextStyle(
                          color: colors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_drop_down_circle_outlined,
                  color: colors.brandPrimary,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
