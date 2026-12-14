import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/security/permissions/permission_gate.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../../../core/security/permissions/user_permissions_model.dart';
import '../../../properties/application/properties_notifier.dart';
import '../../../rooms/presentation/widgets/bed_status_style.dart';
import '../../application/bookings_notifier.dart';
import '../../infrastructure/dtos/booking_dtos.dart';
import '../../infrastructure/services/booking_pdf_service.dart';
import '../widgets/booking_status_style.dart';
import '../widgets/checkout_settlement_sheet.dart';
import '../widgets/extend_stay_sheet.dart';
import '../widgets/signed_kyc_viewer_sheet.dart';

/// Ultra-Premium Apple HIG Booking Details Screen (`/bookings/:bookingId`)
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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? AppColors.appleRed : AppColors.appleGreen,
      ),
    );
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
      await showIosG2BottomSheet<void>(
        context: context,
        title: 'Private KYC Document',
        subtitle: 'In-app only · time-limited signed access (DPDP Act 2023)',
        builder: (sheetCtx) => SignedKycViewerSheet(signedKyc: signed),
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
          padding: const EdgeInsets.only(top: 6),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canvasBg = isDark
        ? AppColors.darkBackground
        : AppColors.lightBackground;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    final propertyId = ref.watch(activePropertyIdProvider) ?? 0;
    final state = ref.watch(bookingDetailsNotifierProvider(widget.bookingId));
    final booking = state.booking;

    return Scaffold(
      backgroundColor: canvasBg,
      appBar: IosMinimalAppBar(
        title: 'Booking Details',
        subtitle:
            booking != null ? booking.bookingCode : '#BK-${widget.bookingId}',
        actions: [
          if (booking != null)
            IconButton(
              icon: const Icon(
                CupertinoIcons.doc_text_fill,
                size: 20,
                color: AppColors.brandRose,
              ),
              tooltip: 'Invoice PDF',
              onPressed: () => _generateInvoicePdf(booking, propertyId),
            ),
        ],
      ),
      body: state.isLoading && booking == null
          ? const Center(child: CupertinoActivityIndicator(radius: 14))
          : booking == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: IosG2Card(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        CupertinoIcons.doc_text_search,
                        size: 38,
                        color: AppColors.brandRose,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        state.errorMessage ?? 'Booking details not found.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14, color: textPrimary),
                      ),
                      const SizedBox(height: 14),
                      IosG2Button(
                        label: 'Reload',
                        variant: IosG2ButtonVariant.secondary,
                        expand: false,
                        height: 40,
                        onPressed: () => ref
                            .read(
                              bookingDetailsNotifierProvider(
                                widget.bookingId,
                              ).notifier,
                            )
                            .loadDetails(),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: [
                CupertinoSliverRefreshControl(
                  onRefresh: () => ref
                      .read(
                        bookingDetailsNotifierProvider(
                          widget.bookingId,
                        ).notifier,
                      )
                      .loadDetails(),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 110),
                  sliver: SliverList.list(
                    children: [
                      _buildResidentHeaderCard(
                        booking: booking,
                        isDark: isDark,
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                      ),
                      const SizedBox(height: 14),
                      _buildBillingSummaryCard(
                        booking: booking,
                        bill: state.fullBill,
                        isDark: isDark,
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                      ),
                      const SizedBox(height: 14),
                      _buildKycPrivacyCard(
                        booking: booking,
                        isLoadingKyc: state.isLoadingKyc,
                        kycRestrictedMessage: state.kycRestrictedMessage,
                        propertyId: propertyId,
                        isDark: isDark,
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                      ),
                      const SizedBox(height: 18),
                      IosG2Button(
                        label: 'Generate Branded Invoice PDF',
                        leadingIcon: CupertinoIcons.doc_text_fill,
                        onPressed: () =>
                            _generateInvoicePdf(booking, propertyId),
                      ),
                      if (booking.status == BookingStatus.active ||
                          booking.status == BookingStatus.notice) ...[
                        const SizedBox(height: 10),
                        PermissionGate(
                          menuKey: 'booking',
                          action: PermissionActionType.edit,
                          hideWhenLocked: true,
                          child: Row(
                            children: [
                              Expanded(
                                child: IosG2Button(
                                  label: 'Extend Stay',
                                  variant: IosG2ButtonVariant.secondary,
                                  leadingIcon:
                                      CupertinoIcons.calendar_badge_plus,
                                  onPressed: () =>
                                      _openExtendSheet(booking, propertyId),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: IosG2Button(
                                  label: 'Check-Out',
                                  variant: IosG2ButtonVariant.destructive,
                                  leadingIcon:
                                      CupertinoIcons.arrow_right_square_fill,
                                  onPressed: () =>
                                      _openCheckoutSheet(booking, propertyId),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (booking.status == BookingStatus.upcoming) ...[
                        const SizedBox(height: 10),
                        PermissionGate(
                          menuKey: 'booking',
                          action: PermissionActionType.delete,
                          hideWhenLocked: true,
                          child: IosG2Button(
                            label: 'Cancel Reservation',
                            variant: IosG2ButtonVariant.destructive,
                            leadingIcon: CupertinoIcons.xmark_circle_fill,
                            onPressed: () => _confirmCancel(booking),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildResidentHeaderCard({
    required BookingItemDto booking,
    required bool isDark,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    final style = BookingStatusStyle.of(booking.status, isDark: isDark);
    return IosG2Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: AppShapes.decoration(
                  color: style.surfaceTint,
                  radius: 14,
                  borderColor: style.borderTint,
                ),
                child: Icon(style.icon, color: style.accent, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.tenantName,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      booking.roomBedLabel,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.brandRose,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: AppShapes.decoration(
                  color: style.surfaceTint,
                  radius: 10,
                  borderColor: style.borderTint,
                ),
                child: Text(
                  style.label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: style.accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(
            height: 1,
            color: isDark
                ? AppColors.darkSeparator
                : AppColors.lightGroupedSeparator,
          ),
          const SizedBox(height: 12),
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
    required BookingItemDto booking,
    required BookingFullBillDto? bill,
    required bool isDark,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    return IosG2Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tariff & Deposit Ledger',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          _AmountRow(
            label: 'Monthly Rent',
            value: formatInr(booking.monthlyRent),
          ),
          _AmountRow(
            label: 'Security Deposit Held',
            value: formatInr(booking.securityDeposit),
            valueColor: AppColors.appleBlue,
          ),
          _AmountRow(
            label: 'Total Paid',
            value: formatInr(
              bill != null && bill.paidAmount > 0
                  ? bill.paidAmount
                  : booking.advancePaid,
            ),
            valueColor: AppColors.appleGreen,
          ),
          Divider(
            height: 20,
            color: isDark
                ? AppColors.darkSeparator
                : AppColors.lightGroupedSeparator,
          ),
          _AmountRow(
            label: 'Pending Dues',
            value: formatInr(
              bill != null && bill.totalAmount > 0
                  ? bill.balanceDue
                  : booking.pendingDues,
            ),
            valueColor: booking.pendingDues > 0
                ? AppColors.appleRed
                : AppColors.appleGreen,
            bold: true,
          ),
        ],
      ),
    );
  }

  Widget _buildKycPrivacyCard({
    required BookingItemDto booking,
    required bool isLoadingKyc,
    required String? kycRestrictedMessage,
    required int propertyId,
    required bool isDark,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    return IosG2Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                CupertinoIcons.lock_shield_fill,
                color: AppColors.brandRose,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'KYC & Privacy (DPDP Act 2023)',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _DetailInfoRow(
            icon: CupertinoIcons.doc_person_fill,
            label: '${booking.kycDocumentType} (Masked)',
            value: booking.maskedAadhaar ?? 'Not Recorded',
          ),
          const SizedBox(height: 12),
          if (kycRestrictedMessage != null) ...[
            Container(
              key: const Key('kyc_access_restricted_card'),
              padding: const EdgeInsets.all(12),
              decoration: AppShapes.decoration(
                color: AppColors.appleOrange.withValues(
                  alpha: isDark ? 0.18 : 0.10,
                ),
                radius: AppShapes.chipRadius,
                borderColor: AppColors.appleOrange.withValues(alpha: 0.4),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    CupertinoIcons.lock_fill,
                    color: AppColors.appleOrange,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'KYC Access Restricted',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          kycRestrictedMessage,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          PermissionGate(
            menuKey: 'assets.occupants',
            action: PermissionActionType.view,
            hideWhenLocked: true,
            child: IosG2Button(
              key: const Key('view_kyc_document_button'),
              label: 'View KYC Document (120s Signed URL)',
              variant: IosG2ButtonVariant.secondary,
              leadingIcon: CupertinoIcons.eye_fill,
              isLoading: isLoadingKyc,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, size: 15, color: textSecondary),
          const SizedBox(width: 8),
          Text(label, style: TextStyle(fontSize: 13.5, color: textSecondary)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool bold;

  const _AmountRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              color: bold ? textPrimary : textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: bold ? 17 : 14.5,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
              color: valueColor ?? textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
