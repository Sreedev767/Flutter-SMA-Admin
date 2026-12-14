import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/adaptive/domain/entities/adaptive_enums.dart';
import '../../../../core/adaptive/domain/entities/property_feature_config.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../../../core/security/permissions/user_permissions_model.dart';
import '../../../../core/validation/domain/form_validators.dart';
import '../../application/properties_notifier.dart';
import '../../infrastructure/dtos/property_dtos.dart';

/// Apple HIG Property Management Page (`/properties`).
/// Lists all accessible properties, allows 1-tap switching of `activePropertyIdProvider`,
/// and lets Owners create or edit properties (via `POST /api/Property/InsertProperty` and
/// `PUT /api/Property/UpdateProperty`) while automatically refreshing `permissionsProvider`.
class PropertiesPage extends ConsumerStatefulWidget {
  const PropertiesPage({super.key});

  @override
  ConsumerState<PropertiesPage> createState() => _PropertiesPageState();
}

class _PropertiesPageState extends ConsumerState<PropertiesPage> {
  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? AppColors.appleRed : AppColors.appleGreen,
      ),
    );
  }

  Future<void> _openPropertyEditor({PropertyItemDto? existing}) async {
    final isEdit = existing != null;
    final types = ref.read(propertiesNotifierProvider).propertyTypes;

    await showIosG2BottomSheet<void>(
      context: context,
      heightFactor: 0.90,
      title: isEdit ? 'Edit ${existing.propertyName}' : 'Add New Property',
      leading: Property3DThumb.forSubType(
        PropertySubType.fromString(
          existing?.propertyTypeName ??
              (types.isNotEmpty ? types.first.propertyTypeName : 'hostel'),
        ),
        size: 40,
        radius: 12,
        isSelected: true,
      ),
      builder: (_) => _PropertyEditorSheetBody(
        existing: existing,
        types: types,
        onSave: (updatePayload, createPayload) async {
          final notifier = ref.read(propertiesNotifierProvider.notifier);
          if (updatePayload != null) {
            return notifier.updateProperty(updatePayload);
          }
          return notifier.createProperty(createPayload!);
        },
        onSuccessMessage: (msg) => _showSnack(msg),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(propertiesNotifierProvider);
    final activePropertyId = ref.watch(activePropertyIdProvider);
    final permissions = ref.watch(permissionsProvider).valueOrNull;
    final isOwner = permissions?.isOwner ?? false;
    final canManageRooms =
        permissions != null &&
        (isOwner ||
            permissions.hasMenuPermission(
              'assets.rooms',
              action: PermissionActionType.edit,
            ));

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canvas = isDark
        ? AppColors.darkBackground
        : AppColors.lightBackground;
    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Scaffold(
      backgroundColor: canvas,
      appBar: IosMinimalAppBar(
        title: 'Properties',
        subtitle: state.properties.isNotEmpty
            ? '${state.properties.length} properties'
            : null,
        actions: [
          if (isOwner)
            IconButton(
              tooltip: 'Add Property',
              icon: const Icon(
                CupertinoIcons.plus_circle_fill,
                color: AppColors.brandRose,
                size: 24,
              ),
              onPressed: () {
                HapticFeedback.lightImpact();
                _openPropertyEditor();
              },
            ),
        ],
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          CupertinoSliverRefreshControl(
            onRefresh: () => ref
                .read(propertiesNotifierProvider.notifier)
                .loadAll(isRefresh: true),
          ),
          if (state.errorMessage != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: IosG2Card(
                  padding: const EdgeInsets.all(14),
                  backgroundColor: AppColors.appleRed.withValues(
                    alpha: isDark ? 0.16 : 0.08,
                  ),
                  borderColor: AppColors.appleRed.withValues(alpha: 0.35),
                  child: Text(
                    state.errorMessage!,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.appleRed,
                    ),
                  ),
                ),
              ),
            ),
          if (state.isLoading && !state.hasLoaded)
            const SliverFillRemaining(
              child: Center(child: CupertinoActivityIndicator(radius: 14)),
            )
          else if (state.properties.isEmpty)
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverToBoxAdapter(
                child: IosG2Card(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        CupertinoIcons.building_2_fill,
                        size: 36,
                        color: AppColors.brandRose,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No Properties Found',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: primaryText,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isOwner
                            ? 'Add your first PG, hostel, or co-living property to get started.'
                            : 'Ask the property owner to assign you access to a property.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13.5, color: secondaryText),
                      ),
                      if (isOwner) ...[
                        const SizedBox(height: 16),
                        IosG2Button(
                          label: 'Add Property',
                          leadingIcon: CupertinoIcons.plus,
                          onPressed: () => _openPropertyEditor(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: AppPageLayout.pagePadding,
              sliver: SliverList.separated(
                itemCount: state.properties.length,
                separatorBuilder: (_, _) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final prop = state.properties[index];
                  final isActive = prop.propertyId == activePropertyId;
                  final subType = PropertySubType.fromString(
                    prop.propertyTypeName,
                  );
                  final featureConfig = PropertyFeatureConfig.defaultsForSubType(
                    subType,
                  );

                  return IosG2Card(
                    padding: const EdgeInsets.all(16),
                    borderColor: isActive ? AppColors.brandRose : null,
                    onTap: () async {
                      if (isActive) return;
                      HapticFeedback.selectionClick();
                      await ref
                          .read(activePropertyIdProvider.notifier)
                          .selectProperty(prop.propertyId);
                      _showSnack('Switched to ${prop.propertyName}');
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Property3DThumb.forSubType(
                              subType,
                              size: 56,
                              radius: 14,
                              isSelected: isActive,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          prop.propertyName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 16.5,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: -0.3,
                                            color: primaryText,
                                          ),
                                        ),
                                      ),
                                      if (isActive) ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 2,
                                          ),
                                          decoration: AppShapes.decoration(
                                            color: AppColors.brandRose
                                                .withValues(
                                                  alpha: isDark ? 0.22 : 0.12,
                                                ),
                                            radius: 7,
                                          ),
                                          child: const Text(
                                            'Active',
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.brandRose,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    [
                                      subType.displayLabel,
                                      if (prop.city != null &&
                                          prop.city!.isNotEmpty)
                                        prop.city!,
                                      if (PropertyType.fromString(
                                            prop.propertyTypeName,
                                          ).usesMonthlyRentFlow)
                                        'Notice ${prop.defaultNoticePeriodDays}d',
                                    ].join(' · '),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: secondaryText,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    featureConfig.enabledModuleLabels
                                        .take(4)
                                        .join(' · '),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: secondaryText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isOwner)
                              IconButton(
                                tooltip: 'Edit Property',
                                icon: Icon(
                                  CupertinoIcons.pencil,
                                  size: 19,
                                  color: primaryText,
                                ),
                                onPressed: () {
                                  HapticFeedback.lightImpact();
                                  _openPropertyEditor(existing: prop);
                                },
                              ),
                          ],
                        ),
                        if (prop.address != null &&
                            prop.address!.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          AppPageLayout.hairlineDivider(context),
                          const SizedBox(height: 10),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                CupertinoIcons.location,
                                size: 14,
                                color: secondaryText,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  prop.address!,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: secondaryText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                        if (prop.gstin != null && prop.gstin!.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            'GSTIN: ${prop.gstin}',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: secondaryText,
                            ),
                          ),
                        ],
                        if (canManageRooms) ...[
                          const SizedBox(height: 12),
                          AppPageLayout.hairlineDivider(context),
                          const SizedBox(height: 10),
                          IosG2Button(
                            key: Key('property_manage_rooms_${prop.propertyId}'),
                            label: 'Manage Rooms & Beds',
                            variant: IosG2ButtonVariant.secondary,
                            height: 42,
                            leadingIcon: CupertinoIcons.bed_double_fill,
                            onPressed: () async {
                              HapticFeedback.lightImpact();
                              if (!isActive) {
                                await ref
                                    .read(activePropertyIdProvider.notifier)
                                    .selectProperty(prop.propertyId);
                              }
                              if (context.mounted) {
                                context.push(
                                  '/properties/${prop.propertyId}/rooms',
                                );
                              }
                            },
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _PropertyEditorSheetBody extends StatefulWidget {
  final PropertyItemDto? existing;
  final List<PropertyTypeDto> types;
  final Future<String?> Function(
    UpdatePropertyPayload? updatePayload,
    CreatePropertyPayload? createPayload,
  )
  onSave;
  final ValueChanged<String> onSuccessMessage;

  const _PropertyEditorSheetBody({
    this.existing,
    required this.types,
    required this.onSave,
    required this.onSuccessMessage,
  });

  @override
  State<_PropertyEditorSheetBody> createState() =>
      _PropertyEditorSheetBodyState();
}

class _PropertyEditorSheetBodyState extends State<_PropertyEditorSheetBody> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _stateCtrl;
  late final TextEditingController _contactCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _rulesCtrl;
  late final TextEditingController _noticeCtrl;
  late final TextEditingController _gstinCtrl;

  int? _selectedTypeId;
  bool _isSaving = false;
  String? _formError;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _nameCtrl = TextEditingController(text: existing?.propertyName ?? '');
    _addressCtrl = TextEditingController(text: existing?.address ?? '');
    _cityCtrl = TextEditingController(text: existing?.city ?? '');
    _stateCtrl = TextEditingController(text: existing?.state ?? '');
    _contactCtrl = TextEditingController(text: existing?.contactNumber ?? '');
    _emailCtrl = TextEditingController(text: existing?.email ?? '');
    _rulesCtrl = TextEditingController(text: existing?.houseRules ?? '');
    _noticeCtrl = TextEditingController(
      text: '${existing?.defaultNoticePeriodDays ?? 30}',
    );
    _gstinCtrl = TextEditingController(text: existing?.gstin ?? '');
    _selectedTypeId =
        existing?.propertyTypeId ??
        (widget.types.isNotEmpty ? widget.types.first.propertyTypeId : null);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _contactCtrl.dispose();
    _emailCtrl.dispose();
    _rulesCtrl.dispose();
    _noticeCtrl.dispose();
    _gstinCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IosG2TextField(
            controller: _nameCtrl,
            label: 'Property Name',
            hintText: 'e.g. DormIn Koramangala Residency',
            prefixIcon: CupertinoIcons.building_2_fill,
            maxLength: FormValidators.maxNameLength,
          ),

          if (widget.types.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              'Property Type',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: secondaryText,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: widget.types.map((t) {
                final selected = _selectedTypeId == t.propertyTypeId;
                final subType = PropertySubType.fromString(t.propertyTypeName);
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedTypeId = t.propertyTypeId);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
                    decoration: AppShapes.decoration(
                      color: selected
                          ? AppColors.brandRose.withValues(
                              alpha: isDark ? 0.20 : 0.08,
                            )
                          : (isDark
                                ? AppColors.darkElevatedSurface
                                : AppColors.lightBackground),
                      radius: 14,
                      borderColor: selected
                          ? AppColors.brandRose
                          : (isDark
                                ? AppColors.darkBorder
                                : AppColors.lightBorder),
                      borderWidth: selected ? 1.5 : 1,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Property3DThumb.forSubType(
                          subType,
                          size: 34,
                          radius: 9,
                          isSelected: selected,
                        ),
                        const SizedBox(width: 9),
                        Text(
                          t.propertyTypeName,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: selected
                                ? AppColors.brandRose
                                : (isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.lightTextPrimary),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],

          const SizedBox(height: 14),
          IosG2TextField(
            controller: _addressCtrl,
            label: 'Street Address',
            hintText: 'Plot, Road, Landmark...',
            prefixIcon: CupertinoIcons.location_solid,
            maxLines: 2,
            maxLength: FormValidators.maxAddressLength,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: IosG2TextField(
                  controller: _cityCtrl,
                  label: 'City',
                  hintText: 'Bengaluru',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: IosG2TextField(
                  controller: _stateCtrl,
                  label: 'State',
                  hintText: 'Karnataka',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: IosG2TextField(
                  controller: _noticeCtrl,
                  label: 'Default Notice (Days)',
                  hintText: '30',
                  prefixIcon: CupertinoIcons.calendar,
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: IosG2TextField(
                  controller: _gstinCtrl,
                  label: 'GSTIN (Optional)',
                  hintText: '29ABCDE1234F1Z5',
                  maxLength: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: IosG2TextField(
                  controller: _contactCtrl,
                  label: 'Contact Number',
                  hintText: '+91 9876543210',
                  keyboardType: TextInputType.phone,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: IosG2TextField(
                  controller: _emailCtrl,
                  label: 'Email',
                  hintText: 'desk@property.in',
                  keyboardType: TextInputType.emailAddress,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          IosG2TextField(
            controller: _rulesCtrl,
            label: 'House Rules',
            hintText: 'Quiet hours after 10 PM, visitors allowed till 8 PM...',
            maxLines: 3,
            maxLength: 1000,
          ),

          if (_formError != null) ...[
            const SizedBox(height: 12),
            Text(
              _formError!,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.appleRed,
              ),
            ),
          ],

          const SizedBox(height: 18),
          IosG2Button(
            label: _isEdit ? 'Save Property' : 'Create Property',
            isLoading: _isSaving,
            leadingIcon: _isEdit
                ? CupertinoIcons.checkmark_alt
                : CupertinoIcons.plus,
            onPressed: () async {
              final name = _nameCtrl.text.trim();
              if (name.isEmpty) {
                setState(() => _formError = 'Please enter a property name.');
                return;
              }
              final noticeError = FormValidators.integerInRange(
                _noticeCtrl.text,
                label: 'Default notice period (days)',
                min: 0,
                max: 365,
                required: false,
              );
              if (noticeError != null) {
                setState(() => _formError = noticeError);
                return;
              }
              final noticeDays = int.tryParse(_noticeCtrl.text.trim()) ?? 30;
              final fieldError = FormValidators.firstError([
                () => FormValidators.maxLength(
                  name,
                  FormValidators.maxNameLength,
                  label: 'Property name',
                ),
                () => FormValidators.maxLength(
                  _addressCtrl.text,
                  FormValidators.maxAddressLength,
                  label: 'Address',
                ),
                () => FormValidators.mobile(_contactCtrl.text, required: false),
                () => FormValidators.email(_emailCtrl.text),
                () => FormValidators.gstin(_gstinCtrl.text),
                () => FormValidators.maxLength(
                  _rulesCtrl.text,
                  1000,
                  label: 'House rules',
                ),
              ]);
              if (fieldError != null) {
                setState(() => _formError = fieldError);
                return;
              }

              setState(() {
                _isSaving = true;
                _formError = null;
              });

              final String? err = _isEdit
                  ? await widget.onSave(
                      UpdatePropertyPayload(
                        propertyId: widget.existing!.propertyId,
                        propertyName: name,
                        propertyTypeId: _selectedTypeId,
                        address: _addressCtrl.text.trim(),
                        city: _cityCtrl.text.trim(),
                        state: _stateCtrl.text.trim(),
                        contactNumber: _contactCtrl.text.trim(),
                        email: _emailCtrl.text.trim(),
                        houseRules: _rulesCtrl.text.trim(),
                        defaultNoticePeriodDays: noticeDays,
                        gstin: _gstinCtrl.text.trim().toUpperCase(),
                      ),
                      null,
                    )
                  : await widget.onSave(
                      null,
                      CreatePropertyPayload(
                        propertyName: name,
                        propertyTypeId: _selectedTypeId,
                        address: _addressCtrl.text.trim(),
                        city: _cityCtrl.text.trim(),
                        state: _stateCtrl.text.trim(),
                        contactNumber: _contactCtrl.text.trim(),
                        email: _emailCtrl.text.trim(),
                        houseRules: _rulesCtrl.text.trim(),
                        defaultNoticePeriodDays: noticeDays,
                        gstin: _gstinCtrl.text.trim().toUpperCase(),
                      ),
                    );

              if (!mounted) return;
              if (err == null) {
                if (context.mounted) Navigator.of(context).pop();
                widget.onSuccessMessage(
                  _isEdit ? '$name updated.' : '$name created successfully.',
                );
              } else {
                setState(() {
                  _isSaving = false;
                  _formError = err;
                });
              }
            },
          ),
        ],
      ),
    );
  }
}
