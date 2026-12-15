import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/connectivity/connectivity_guard.dart';
import '../../../../core/design/design.dart';
import '../../../../core/security/permissions/permission_gate.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../../../core/security/permissions/user_permissions_model.dart';
import '../../../properties/application/properties_notifier.dart';
import '../../application/bookings_notifier.dart';
import '../../infrastructure/dtos/booking_dtos.dart';
import '../../infrastructure/services/booking_pdf_service.dart';
import '../widgets/booking_status_style.dart';
import '../widgets/checkout_settlement_sheet.dart';
import '../widgets/extend_stay_sheet.dart';
import '../widgets/signed_kyc_viewer_sheet.dart';

/// Canonical Booking Details Screen (`/bookings/:bookingId`)
/// featuring 120s Signed KYC Document Viewer, Role-Gated Access Restricted
/// handling (403 Accountant-only), Branded PDF Invoice export, Extend Stay,
/// and 1-Tap Check-Out Settlement.
class BookingDetailsPage extends ConsumerStatefulWidget {
  final int bookingId;

  const BookingDetailsPage({super.key, required this.bookingId});

  @override
  ConsumerState<BookingDetailsPage> createState() => _BookingDetailsPageState();
}

class _BookingDetailsPageState extends ConsumerState<BookingDetailsPage> {
  String _activePropertyName(int propertyId) {
    final props = ref.read(propertiesNotifierProvider).properties;
    for (final p in props) {
      if (p.propertyId == propertyId) return p.propertyName;
    }
    return 'DormIn Property';
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    final c = context.designColors;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? c.danger.accent : c.success.accent,
      ),
    );
  }

  Future<void> _reload() {
    return ref
        .read(bookingDetailsNotifierProvider(widget.bookingId).notifier)
        .loadDetails();
  }

  Future<void> _openSignedKycViewer(int propertyId) async {
    HapticFeedback.lightImpact();
    final outcome = await ref
        .read(bookingDetailsNotifierProvider(widget.bookingId).notifier)
        .loadSignedKycUrl();
    if (!mounted) return;

    if (!outcome.isSuccess || outcome.data == null) {
      return;
    }

    final signed = outcome.data!;
    try {
      await showDesignBottomSheet<void>(
        context: context,
        title: 'Private KYC Document',
        subtitle: 'In-app only · time-limited signed access (DPDP Act 2023)',
        bodyBuilder: (sheetCtx) => SignedKycViewerSheet(signedKyc: signed),
      );
    } finally {
      // Evict the signed URL from provider state once the viewer closes.
      if (mounted) {
        ref
            .read(bookingDetailsNotifierProvider(widget.bookingId).notifier)
            .clearSignedKyc();
      }
    }
  }

  Future<void> _generateInvoicePdf(
    BookingItemDto booking,
    int propertyId,
  ) async {
    HapticFeedback.lightImpact();
    final outcome = await ref
        .read(bookingDetailsNotifierProvider(widget.bookingId).notifier)
        .fetchInvoice();
    if (!mounted) return;
    final bill =
        outcome.data ??
        BookingFullBillDto(
          bookingId: booking.bookingId,
          invoiceNumber: 'INV-${booking.bookingId}',
        );
    final bytes = await BookingPdfService.buildBookingInvoicePdf(
      propertyName: _activePropertyName(propertyId),
      booking: booking,
      bill: bill,
    );
    await BookingPdfService.previewOrPrintPdf(
      bytes: bytes,
      name: 'DormIn_Invoice_BK${booking.bookingId}.pdf',
    );
  }

  Future<void> _openExtendSheet(BookingItemDto booking, int propertyId) async {
    final extended = await showExtendStaySheet(
      context: context,
      booking: booking,
      propertyId: propertyId,
      onConfirmExtend: (payload) {
        return ref
            .read(bookingDetailsNotifierProvider(widget.bookingId).notifier)
            .extendStay(payload);
      },
    );
    if (extended == true) {
      _showSnack('Stay extended successfully.');
    }
  }

  Future<void> _openCheckoutSheet(
    BookingItemDto booking,
    int propertyId,
  ) async {
    await showCheckoutSettlementSheet(
      context: context,
      booking: booking,
      propertyId: propertyId,
      propertyName: _activePropertyName(propertyId),
      onConfirmCheckout: (payload) {
        return ref
            .read(bookingDetailsNotifierProvider(widget.bookingId).notifier)
            .checkOut(payload);
      },
    );
  }

  Future<void> _confirmCancel(BookingItemDto booking) async {
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (dialogCtx) => CupertinoAlertDialog(
        title: const Text('Cancel Booking?'),
        content: Padding(
          padding: const EdgeInsets.only(top: DesignSpacing.s8),
          child: Text(
            'Cancel ${booking.tenantName}\'s reservation on ${booking.roomBedLabel}?',
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Keep Booking'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: const Text('Cancel Booking'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final outcome = await ref
        .read(bookingDetailsNotifierProvider(widget.bookingId).notifier)
        .cancel(reason: 'Cancelled by property admin');
    if (outcome.isSuccess) {
      _showSnack('Booking cancelled.');
    } else if (outcome.errorMessage != null) {
      _showSnack(outcome.errorMessage!, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final propertyId = ref.watch(activePropertyIdProvider) ?? 0;
    final permissionsAsync = ref.watch(permissionsProvider);
    final state = ref.watch(bookingDetailsNotifierProvider(widget.bookingId));
    final booking = state.booking;

    return ConnectivityGuard(
      customSkeleton: SingleChildScrollView(
        child: MaxWidthContainer.data(
          padding: const EdgeInsets.all(DesignSpacing.s16),
          child: Column(
            children: [
              OfflineState(onRetry: _reload),
              const SizedBox(height: DesignSpacing.s16),
              const SkeletonPulseScope(
                child: Column(
                  children: [
                    SkeletonLoader.card(lines: 3),
                    SizedBox(height: DesignSpacing.s12),
                    SkeletonLoader.card(lines: 3),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      child: Scaffold(
        backgroundColor: c.background,
        appBar: DrillDownHeader(
          title: 'Booking Details',
          subtitle: booking != null
              ? booking.bookingCode
              : '#BK-${widget.bookingId}',
          fallbackRoute: '/bookings',
          actions: [
            if (booking != null)
              Semantics(
                button: true,
                label: 'Invoice PDF',
                child: IconButton(
                  icon: Icon(
                    CupertinoIcons.doc_text_fill,
                    size: 20,
                    color: c.brandText,
                  ),
                  tooltip: 'Invoice PDF',
                  constraints: const BoxConstraints(
                    minWidth: DesignSpacing.minTouchTarget,
                    minHeight: DesignSpacing.minTouchTarget,
                  ),
                  onPressed: () => _generateInvoicePdf(booking, propertyId),
                ),
              ),
          ],
        ),
        body: permissionsAsync.hasError
            ? MaxWidthContainer.data(
                padding: const EdgeInsets.all(DesignSpacing.s16),
                child: PermissionDeniedState(
                  title: 'Access Restricted',
                  message:
                      'Unable to verify your permissions for booking details.',
                  onRetry: () => ref.invalidate(permissionsProvider),
                ),
              )
            : state.isLoading && booking == null
            ? const SingleChildScrollView(
                padding: EdgeInsets.symmetric(vertical: DesignSpacing.s16),
                child: MaxWidthContainer.data(
                  child: SkeletonPulseScope(
                    child: Column(
                      children: [
                        SkeletonLoader.card(lines: 3),
                        SizedBox(height: DesignSpacing.s12),
                        SkeletonLoader.card(lines: 4),
                        SizedBox(height: DesignSpacing.s12),
                        SkeletonLoader.card(lines: 2),
                      ],
                    ),
                  ),
                ),
              )
            : booking == null
            ? MaxWidthContainer.data(
                padding: const EdgeInsets.all(DesignSpacing.s24),
                child: state.errorMessage != null
                    ? ErrorState(
                        title: 'Could not load booking',
                        message: state.errorMessage!,
                        retryLabel: 'Reload',
                        onRetry: _reload,
                      )
                    : EmptyState(
                        icon: CupertinoIcons.doc_text_search,
                        title: 'Booking Not Found',
                        message:
                            'Booking details are unavailable for this property.',
                        actionLabel: 'Reload',
                        actionIcon: CupertinoIcons.refresh,
                        onAction: _reload,
                      ),
              )
            : CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: [
                  CupertinoSliverRefreshControl(onRefresh: _reload),
                  SliverToBoxAdapter(
                    child: MaxWidthContainer.data(
                      padding: const EdgeInsets.fromLTRB(
                        DesignSpacing.s16,
                        DesignSpacing.s16,
                        DesignSpacing.s16,
                        110,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildResidentHeaderCard(
                            context: context,
                            booking: booking,
                          ),
                          const SizedBox(height: DesignSpacing.s16),
                          _buildBillingSummaryCard(
                            context: context,
                            booking: booking,
                            bill: state.fullBill,
                          ),
                          const SizedBox(height: DesignSpacing.s16),
                          _buildKycPrivacyCard(
                            context: context,
                            booking: booking,
                            isLoadingKyc: state.isLoadingKyc,
                            kycRestrictedMessage: state.kycRestrictedMessage,
                            propertyId: propertyId,
                          ),
                          const SizedBox(height: DesignSpacing.s20),
                          AppButton(
                            label: 'Generate Branded Invoice PDF',
                            leadingIcon: CupertinoIcons.doc_text_fill,
                            expand: true,
                            onPressed: () =>
                                _generateInvoicePdf(booking, propertyId),
                          ),
                          if (booking.status == BookingStatus.active ||
                              booking.status == BookingStatus.notice) ...[
                            const SizedBox(height: DesignSpacing.s12),
                            PermissionGate(
                              menuKey: 'booking',
                              action: PermissionActionType.edit,
                              hideWhenLocked: true,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: AppButton(
                                      label: 'Extend Stay',
                                      variant: AppButtonVariant.secondary,
                                      leadingIcon:
                                          CupertinoIcons.calendar_badge_plus,
                                      expand: true,
                                      onPressed: () => _openExtendSheet(
                                        booking,
                                        propertyId,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: DesignSpacing.s12),
                                  Expanded(
                                    child: AppButton(
                                      label: 'Check-Out',
                                      variant: AppButtonVariant.destructive,
                                      leadingIcon: CupertinoIcons
                                          .arrow_right_square_fill,
                                      expand: true,
                                      onPressed: () => _openCheckoutSheet(
                                        booking,
                                        propertyId,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          if (booking.status == BookingStatus.upcoming) ...[
                            const SizedBox(height: DesignSpacing.s12),
                            PermissionGate(
                              menuKey: 'booking',
                              action: PermissionActionType.delete,
                              hideWhenLocked: true,
                              child: AppButton(
                                label: 'Cancel Reservation',
                                variant: AppButtonVariant.destructive,
                                leadingIcon: CupertinoIcons.xmark_circle_fill,
                                expand: true,
                                onPressed: () => _confirmCancel(booking),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildResidentHeaderCard({
    required BuildContext context,
    required BookingItemDto booking,
  }) {
    final c = context.designColors;
    final t = context.designText;
    final style = BookingStatusStyle.fromTokens(booking.status, c);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: DesignRadii.decoration(
                  color: style.surfaceTint,
                  radius: DesignRadii.tile,
                  borderColor: style.borderTint,
                ),
                child: Icon(style.icon, color: style.foreground, size: 22),
              ),
              const SizedBox(width: DesignSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.tenantName,
                      style: t.title.copyWith(color: c.textPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      booking.roomBedLabel,
                      style: t.labelCompact.copyWith(color: c.brandText),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: DesignSpacing.s8),
              StatusChip(
                status: style.dormInStatus,
                label: style.label,
                compact: true,
                showDot: false,
              ),
            ],
          ),
          const SizedBox(height: DesignSpacing.s16),
          Divider(height: 1, color: c.divider),
          const SizedBox(height: DesignSpacing.s12),
          _DetailInfoRow(
            icon: CupertinoIcons.calendar,
            label: 'Stay Period',
            value:
                '${booking.formattedCheckInDate} -> ${booking.formattedCheckOutDate}',
          ),
          if (booking.tenantPhone.isNotEmpty)
            _DetailInfoRow(
              icon: CupertinoIcons.phone_fill,
              label: 'Mobile',
              value: booking.tenantPhone,
            ),
          if (booking.tenantEmail != null)
            _DetailInfoRow(
              icon: CupertinoIcons.mail_solid,
              label: 'Email',
              value: booking.tenantEmail!,
            ),
          if (booking.emergencyContact != null)
            _DetailInfoRow(
              icon: CupertinoIcons.person_2_fill,
              label: 'Emergency Contact',
              value: booking.emergencyContact!,
            ),
        ],
      ),
    );
  }

  Widget _buildBillingSummaryCard({
    required BuildContext context,
    required BookingItemDto booking,
    required BookingFullBillDto? bill,
  }) {
    final c = context.designColors;
    final t = context.designText;
    final pendingAmount = bill != null && bill.totalAmount > 0
        ? bill.balanceDue
        : booking.pendingDues;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tariff & Deposit Ledger',
            style: t.titleSmall.copyWith(
              color: c.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: DesignSpacing.s12),
          _AmountRow(label: 'Monthly Rent', amount: booking.monthlyRent),
          _AmountRow(
            label: 'Security Deposit Held',
            amount: booking.securityDeposit,
            valueColor: c.info.foreground,
          ),
          _AmountRow(
            label: 'Total Paid',
            amount: bill != null && bill.paidAmount > 0
                ? bill.paidAmount
                : booking.advancePaid,
            valueColor: c.success.foreground,
          ),
          Divider(height: DesignSpacing.s20, color: c.divider),
          _AmountRow(
            label: 'Pending Dues',
            amount: pendingAmount,
            valueColor: booking.pendingDues > 0
                ? c.danger.foreground
                : c.success.foreground,
            bold: true,
          ),
        ],
      ),
    );
  }

  Widget _buildKycPrivacyCard({
    required BuildContext context,
    required BookingItemDto booking,
    required bool isLoadingKyc,
    required String? kycRestrictedMessage,
    required int propertyId,
  }) {
    final c = context.designColors;
    final t = context.designText;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                CupertinoIcons.lock_shield_fill,
                color: c.brandText,
                size: 18,
              ),
              const SizedBox(width: DesignSpacing.s8),
              Expanded(
                child: Text(
                  'KYC & Privacy (DPDP Act 2023)',
                  style: t.titleSmall.copyWith(
                    color: c.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: DesignSpacing.s12),
          _DetailInfoRow(
            icon: CupertinoIcons.doc_person_fill,
            label: '${booking.kycDocumentType} (Masked)',
            value: booking.maskedAadhaar ?? 'Not Recorded',
          ),
          const SizedBox(height: DesignSpacing.s12),
          if (kycRestrictedMessage != null) ...[
            Container(
              key: const Key('kyc_access_restricted_card'),
              padding: const EdgeInsets.all(DesignSpacing.s12),
              decoration: DesignRadii.decoration(
                color: c.warning.background,
                radius: DesignRadii.chip,
                borderColor: c.warning.border,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    CupertinoIcons.lock_fill,
                    color: c.warning.foreground,
                    size: 18,
                  ),
                  const SizedBox(width: DesignSpacing.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'KYC Access Restricted',
                          style: t.bodyStrong.copyWith(color: c.textPrimary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          kycRestrictedMessage,
                          style: t.caption.copyWith(color: c.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: DesignSpacing.s12),
          ],
          PermissionGate(
            menuKey: 'assets.occupants',
            action: PermissionActionType.view,
            hideWhenLocked: true,
            child: AppButton(
              key: const Key('view_kyc_document_button'),
              label: 'View KYC Document (120s Signed URL)',
              variant: AppButtonVariant.secondary,
              leadingIcon: CupertinoIcons.eye_fill,
              isLoading: isLoadingKyc,
              expand: true,
              onPressed: isLoadingKyc
                  ? null
                  : () => _openSignedKycViewer(propertyId),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DesignSpacing.s4),
      child: Row(
        children: [
          Icon(icon, size: 15, color: c.textSecondary),
          const SizedBox(width: DesignSpacing.s8),
          Text(label, style: t.body.copyWith(color: c.textSecondary)),
          const SizedBox(width: DesignSpacing.s12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: t.bodyStrong.copyWith(color: c.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  final String label;
  final double amount;
  final Color? valueColor;
  final bool bold;

  const _AmountRow({
    required this.label,
    required this.amount,
    this.valueColor,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DesignSpacing.s4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: (bold ? t.bodyStrong : t.body).copyWith(
                color: bold ? c.textPrimary : c.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: DesignSpacing.s8),
          AmountText(
            amount: amount,
            size: bold ? AmountTextSize.title : AmountTextSize.body,
            color: valueColor ?? c.textPrimary,
          ),
        ],
      ),
    );
  }
}
