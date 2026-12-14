import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/connectivity/connectivity_guard.dart';
import '../../../../core/design_system/foundation/colors/semantic_colors.dart';
import '../../../../core/design_system/layouts/page_header.dart';
import '../../../../core/design_system/layouts/page_scaffold.dart';
import '../../../../core/design_system/theme/app_theme_extension.dart';
import '../../../../core/feedback/app_feedback.dart';
import '../../../../core/router/safe_navigation.dart';
import '../../../../core/security/kyc_temp_cleaner.dart';
import '../../../../core/validation/domain/form_validators.dart';
import '../../../../core/validation/domain/value_objects/govt_id_document.dart';
import '../../../../core/validation/presentation/app_form_field_binder.dart';
import '../../application/providers/staff_providers.dart';
import '../../domain/entities/staff_member.dart';
import '../widgets/document_proof_uploader.dart';

class StaffFormPage extends ConsumerStatefulWidget {
  final StaffMember? existingStaff;

  const StaffFormPage({super.key, this.existingStaff});

  @override
  ConsumerState<StaffFormPage> createState() => _StaffFormPageState();
}

class _StaffFormPageState extends ConsumerState<StaffFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _fullNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _mobileController;
  late final TextEditingController _docTypeController;
  late final TextEditingController _joiningDateController;

  late String _selectedRole;
  late bool _isActive;
  String? _filePath;
  Uint8List? _fileBytes;
  String? _fileName;

  final _roles = [
    'HouseKeeping',
    'Manager',
    'General',
    'Staff',
    'Admin',
    'FoodManager',
  ];

  bool get _isEditing =>
      widget.existingStaff != null && widget.existingStaff!.staffId > 0;

  @override
  void initState() {
    super.initState();
    final staff = widget.existingStaff;
    _fullNameController = TextEditingController(text: staff?.fullName ?? '');
    _emailController = TextEditingController(text: staff?.email ?? '');
    _mobileController = TextEditingController(text: staff?.mobile ?? '');
    _docTypeController = TextEditingController(
      text: (staff != null && staff.govtIdType.isNotEmpty)
          ? staff.govtIdType
          : 'Aadhaar',
    );
    _joiningDateController = TextEditingController(
      text: staff != null
          ? staff.joiningDate
          : DateTime.now().toIso8601String().substring(0, 10),
    );
    _selectedRole = (staff != null && _roles.contains(staff.role))
        ? staff.role
        : 'HouseKeeping';
    _isActive = staff?.isActive ?? true;
    _filePath = staff?.govtIdFilePath;
  }

  @override
  void dispose() {
    KycTempCleaner.zeroizeBytes(_fileBytes);
    _fileBytes = null;
    _fullNameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _docTypeController.dispose();
    _joiningDateController.dispose();
    super.dispose();
  }

  void _onSave() async {
    if (!_formKey.currentState!.validate()) return;

    final notifier = ref.read(staffFormNotifierProvider.notifier);
    final updatedFullName = _fullNameController.text.trim();
    final updatedMobile = _mobileController.text.trim();
    final updatedEmail = _emailController.text.trim();
    final updatedDocType = _docTypeController.text.trim();
    final updatedJoiningDate = _joiningDateController.text.trim();

    final hasNewAttachment = _fileBytes != null && _fileBytes!.isNotEmpty;
    final success = await notifier.submitStaff(
      existingStaff: widget.existingStaff,
      fullName: updatedFullName,
      mobile: updatedMobile,
      email: updatedEmail,
      role: _selectedRole,
      govtIdType: updatedDocType,
      joiningDate: updatedJoiningDate,
      isActive: _isActive,
      filePath: hasNewAttachment ? (_fileName ?? _filePath) : null,
      fileBytes: hasNewAttachment ? _fileBytes : null,
      fileName: hasNewAttachment ? _fileName : null,
    );

    if (mounted) {
      if (success) {
        KycTempCleaner.zeroizeBytes(_fileBytes);
        _fileBytes = null;
        unawaited(KycTempCleaner.purgeTempDocumentCache());
        final dirNotifier = ref.read(staffDirectoryNotifierProvider.notifier);
        if (_isEditing) {
          final existing = widget.existingStaff!;
          final updatedStaff = existing.copyWith(
            fullName: updatedFullName,
            mobile: updatedMobile,
            email: updatedEmail.isNotEmpty ? updatedEmail : existing.email,
            role: _selectedRole,
            govtIdType: updatedDocType,
            joiningDate: updatedJoiningDate.isNotEmpty
                ? updatedJoiningDate
                : existing.joiningDate,
            isActive: _isActive,
            govtIdFilePath: _filePath,
          );
          dirNotifier.cacheKnownStaffDetails(updatedStaff);
          AppFeedback.showSuccess(
            context,
            'Staff details updated successfully',
          );
          dirNotifier.loadStaff();
          context.safePop(fallbackRoute: '/staff', result: updatedStaff);
        } else {
          AppFeedback.showSuccess(context, 'Staff added successfully');
          dirNotifier.loadStaff();
          context.safePop(fallbackRoute: '/staff');
        }
      } else {
        final formState = ref.read(staffFormNotifierProvider);
        AppFeedback.showError(
          context,
          formState.errorMessage ??
              (_isEditing ? 'Update failed' : 'Failed to add staff'),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.semanticColors;
    final formState = ref.watch(staffFormNotifierProvider);
    final existing = widget.existingStaff;

    return ConnectivityGuard(
      child: PageScaffold(
        header: PageHeader(
          title: _isEditing ? 'Edit Staff Profile' : 'Add New Staff',
          subtitle: _isEditing
              ? 'Update profile details for ${existing!.fullName}'
              : 'Create a new staff member profile',
          onBackTap: () => context.safePop(fallbackRoute: '/staff'),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          child: Form(
            key: _formKey,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colors.surfaceContainer,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: colors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel('Full Name', colors),
                  const SizedBox(height: 6),
                  _buildInputField(
                    _fullNameController,
                    'Enter full name',
                    colors,
                    validator: (v) => FormValidators.fullName(v ?? ''),
                  ),
                  const SizedBox(height: 16),

                  _buildLabel('Role', colors),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: colors.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colors.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedRole,
                        dropdownColor: colors.surfaceContainer,
                        isExpanded: true,
                        icon: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: colors.textMuted,
                        ),
                        items: _roles.map((r) {
                          return DropdownMenuItem(
                            value: r,
                            child: Text(
                              r,
                              style: TextStyle(color: colors.textPrimary),
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedRole = val);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  _buildLabel(
                    _isEditing ? 'Email (Optional on Update)' : 'Email',
                    colors,
                  ),
                  const SizedBox(height: 6),
                  _buildInputField(
                    _emailController,
                    _isEditing && (existing?.email.isEmpty ?? true)
                        ? 'Not returned by server — leave blank to keep existing'
                        : 'Enter email address',
                    colors,
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) => FormValidators.email(v ?? ''),
                  ),
                  const SizedBox(height: 16),

                  _buildLabel('Mobile Number', colors),
                  const SizedBox(height: 6),
                  _buildInputField(
                    _mobileController,
                    'Enter 10-digit mobile',
                    colors,
                    keyboardType: TextInputType.phone,
                    validator: (v) => FormValidators.mobile(v ?? ''),
                  ),
                  const SizedBox(height: 16),

                  _buildLabel('Government ID Type', colors),
                  const SizedBox(height: 6),
                  _buildInputField(
                    _docTypeController,
                    'Aadhaar / VoterId / Passport',
                    colors,
                  ),
                  const SizedBox(height: 16),

                  _buildLabel(
                    _isEditing
                        ? 'Joining Date (Optional on Update)'
                        : 'Joining Date',
                    colors,
                  ),
                  const SizedBox(height: 6),
                  _buildInputField(
                    _joiningDateController,
                    _isEditing && (existing?.joiningDate.isEmpty ?? true)
                        ? 'Not returned by server — leave blank to keep existing'
                        : 'YYYY-MM-DD',
                    colors,
                  ),
                  const SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildLabel('Is Active', colors),
                      Switch(
                        value: _isActive,
                        onChanged: (val) => setState(() => _isActive = val),
                        activeThumbColor: Colors.white,
                        activeTrackColor: colors.brandPrimary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Divider(color: colors.border),
                  const SizedBox(height: 16),

                  AppFormFieldBinder<String?>(
                    initialValue: _filePath,
                    validator: (path) {
                      final val = GovtIdDocument(
                        path,
                        isRequired: !_isEditing,
                        fileSizeInBytes: _fileBytes?.length,
                        fileBytes: _fileBytes,
                        requireExistingFile: !_isEditing,
                      );
                      return val.isValid ? null : val.errorMessage;
                    },
                    builderWidget: (fieldState) => DocumentProofUploader(
                      initialFilePath: fieldState.value,
                      initialFileSizeInBytes: _fileBytes?.length,
                      onFileSelected: (path) {
                        final normalized = path.trim().isEmpty
                            ? null
                            : path.trim();
                        fieldState.didChange(normalized);
                        setState(() {
                          _filePath = normalized;
                          if (normalized == null) {
                            _fileBytes = null;
                            _fileName = null;
                          }
                        });
                        if (normalized == null) {
                          ref
                              .read(staffFormNotifierProvider.notifier)
                              .setUploadedFilePath(null);
                        }
                      },
                      onDocumentSelected: (doc) {
                        final normalized =
                            (doc == null || doc.name.trim().isEmpty)
                            ? null
                            : doc.name.trim();
                        fieldState.didChange(normalized);
                        setState(() {
                          _filePath = normalized;
                          _fileBytes = doc?.bytes;
                          _fileName = normalized;
                        });
                        ref
                            .read(staffFormNotifierProvider.notifier)
                            .setUploadedFilePath(
                              normalized,
                              fileBytes: doc?.bytes,
                              fileName: normalized,
                            );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () =>
                              context.safePop(fallbackRoute: '/staff'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: BorderSide(color: colors.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            'Cancel',
                            style: TextStyle(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: formState.isSubmitting ? null : _onSave,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colors.brandPrimary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 0,
                          ),
                          child: formState.isSubmitting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  _isEditing ? 'Save Changes' : 'Save Staff',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text, SemanticColors colors) {
    return Text(
      text,
      style: TextStyle(
        color: colors.textSecondary,
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildInputField(
    TextEditingController controller,
    String hint,
    SemanticColors colors, {
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: TextStyle(color: colors.textPrimary, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: colors.textMuted, fontSize: 12),
        filled: true,
        fillColor: colors.background,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colors.brandPrimary),
        ),
      ),
    );
  }
}
