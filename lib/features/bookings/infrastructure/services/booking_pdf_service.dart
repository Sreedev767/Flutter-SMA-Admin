import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../domain/services/deposit_settlement_calculator.dart';
import '../dtos/booking_dtos.dart';

/// Formats currency for built-in PDF Helvetica font without missing Rupee glyphs.
String _pdfCurrency(double amount) {
  final rounded = amount.round();
  final digits = rounded.abs().toString();
  if (digits.length <= 3) {
    return '${rounded < 0 ? '-' : ''}Rs. $digits';
  }
  final lastThree = digits.substring(digits.length - 3);
  final remaining = digits.substring(0, digits.length - 3);
  final buffer = StringBuffer();
  for (int i = 0; i < remaining.length; i++) {
    final posFromRight = remaining.length - i;
    buffer.write(remaining[i]);
    if (posFromRight > 1 && posFromRight.isOdd) {
      buffer.write(',');
    }
  }
  return '${rounded < 0 ? '-' : ''}Rs. $buffer,$lastThree';
}

String _formatPdfDate(DateTime dt) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
}

/// Generates crisp, branded DormIn Apple-clean PDF receipts, invoices, and
/// deposit settlement statements with DPDP-compliant masked Aadhaar.
abstract final class BookingPdfService {
  static const PdfColor _brandRose = PdfColor.fromInt(0xFFC8436A);
  static const PdfColor _inkPrimary = PdfColor.fromInt(0xFF1C1C1E);
  static const PdfColor _inkMuted = PdfColor.fromInt(0xFF636366);
  static const PdfColor _border = PdfColor.fromInt(0xFFE5E5EA);
  static const PdfColor _surfaceTint = PdfColor.fromInt(0xFFF2F2F7);
  static const PdfColor _appleGreen = PdfColor.fromInt(0xFF248A3D);
  static const PdfColor _appleRed = PdfColor.fromInt(0xFFD70015);

  static pw.Widget _buildHeader({
    required String documentTitle,
    required String documentNumber,
    required String propertyName,
    String? issuedDate,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(20),
      decoration: pw.BoxDecoration(
        color: _surfaceTint,
        borderRadius: pw.BorderRadius.circular(12),
        border: pw.Border.all(color: _border, width: 0.75),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                children: [
                  pw.Container(
                    width: 10,
                    height: 10,
                    decoration: const pw.BoxDecoration(
                      color: _brandRose,
                      shape: pw.BoxShape.circle,
                    ),
                  ),
                  pw.SizedBox(width: 8),
                  pw.Text(
                    'DormIn',
                    style: pw.TextStyle(
                      fontSize: 20,
                      fontWeight: pw.FontWeight.bold,
                      color: _inkPrimary,
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                propertyName.isEmpty ? 'DormIn Managed Property' : propertyName,
                style: const pw.TextStyle(fontSize: 11, color: _inkMuted),
              ),
            ],
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(
                documentTitle.toUpperCase(),
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                  color: _brandRose,
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                documentNumber,
                style: pw.TextStyle(
                  fontSize: 11,
                  fontWeight: pw.FontWeight.bold,
                  color: _inkPrimary,
                ),
              ),
              pw.SizedBox(height: 2),
              pw.Text(
                'Issued: ${issuedDate ?? _formatPdfDate(DateTime.now())}',
                style: const pw.TextStyle(fontSize: 9.5, color: _inkMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _kvRow(String label, String value, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: const pw.TextStyle(fontSize: 10.5, color: _inkMuted),
          ),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 10.5,
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
              color: _inkPrimary,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _footer() {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Divider(color: _border, thickness: 0.75),
        pw.SizedBox(height: 6),
        pw.Text(
          'DPDP Act 2023 Compliance: Aadhaar and identity identifiers are masked in all receipts and exports. Computer-generated document - no physical signature required.',
          style: const pw.TextStyle(fontSize: 8.5, color: _inkMuted),
        ),
      ],
    );
  }

  /// Generates a branded Check-In Confirmation Receipt PDF.
  static Future<Uint8List> buildCheckInReceiptPdf({
    required String propertyName,
    required int bookingId,
    required String tenantName,
    required String tenantPhone,
    required String roomNumber,
    required String bedNumber,
    required DateTime checkInDate,
    required double monthlyRent,
    required double securityDeposit,
    required double advancePaid,
    String? maskedAadhaar,
  }) async {
    final doc = pw.Document(
      title: 'DormIn Check-In Receipt #BK-$bookingId',
      author: 'DormIn',
    );
    final totalInitial = monthlyRent + securityDeposit;
    final balanceDue = (totalInitial - advancePaid).clamp(0.0, double.infinity);

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            _buildHeader(
              documentTitle: 'Check-In Receipt',
              documentNumber: 'BK-$bookingId',
              propertyName: propertyName,
            ),
            pw.SizedBox(height: 20),
            pw.Text(
              'Resident & Allocation Details',
              style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: _inkPrimary,
              ),
            ),
            pw.SizedBox(height: 8),
            pw.Container(
              padding: const pw.EdgeInsets.all(14),
              decoration: pw.BoxDecoration(
                borderRadius: pw.BorderRadius.circular(10),
                border: pw.Border.all(color: _border, width: 0.75),
              ),
              child: pw.Column(
                children: [
                  _kvRow('Tenant Name', tenantName, bold: true),
                  _kvRow('Mobile Number', tenantPhone),
                  _kvRow('Room / Bed', 'Room $roomNumber / Bed $bedNumber', bold: true),
                  _kvRow('Check-In Date', _formatPdfDate(checkInDate)),
                  if (maskedAadhaar != null && maskedAadhaar.isNotEmpty)
                    _kvRow(
                      'Aadhaar KYC (Masked)',
                      AadhaarPrivacyHelper.mask(maskedAadhaar),
                    ),
                  _kvRow('DPDP KYC Consent', 'Verified & Accepted'),
                ],
              ),
            ),
            pw.SizedBox(height: 20),
            pw.Text(
              'Tariff & Deposit Summary',
              style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: _inkPrimary,
              ),
            ),
            pw.SizedBox(height: 8),
            pw.Container(
              padding: const pw.EdgeInsets.all(14),
              decoration: pw.BoxDecoration(
                borderRadius: pw.BorderRadius.circular(10),
                border: pw.Border.all(color: _border, width: 0.75),
              ),
              child: pw.Column(
                children: [
                  _kvRow('Monthly Rent', _pdfCurrency(monthlyRent)),
                  _kvRow('Refundable Security Deposit', _pdfCurrency(securityDeposit)),
                  pw.Divider(color: _border),
                  _kvRow('Total Initial Charges', _pdfCurrency(totalInitial), bold: true),
                  _kvRow('Advance / Initial Paid', _pdfCurrency(advancePaid)),
                  pw.SizedBox(height: 6),
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: pw.BoxDecoration(
                      color: _surfaceTint,
                      borderRadius: pw.BorderRadius.circular(8),
                    ),
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          'Remaining Balance Due',
                          style: pw.TextStyle(
                            fontSize: 11,
                            fontWeight: pw.FontWeight.bold,
                            color: _inkPrimary,
                          ),
                        ),
                        pw.Text(
                          _pdfCurrency(balanceDue),
                          style: pw.TextStyle(
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                            color: balanceDue <= 0 ? _appleGreen : _brandRose,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            pw.Spacer(),
            _footer(),
          ],
        ),
      ),
    );

    return doc.save();
  }

  /// Generates a branded Tax / Booking Invoice PDF from live `BookingInvoice`
  /// / `GetBookingFullBill` DTOs.
  static Future<Uint8List> buildBookingInvoicePdf({
    required String propertyName,
    required BookingItemDto booking,
    required BookingFullBillDto bill,
  }) async {
    final doc = pw.Document(
      title: 'DormIn Invoice ${bill.invoiceNumber}',
      author: 'DormIn',
    );
    final unitAscii = booking.roomBedLabel.replaceAll('·', '/');

    final items = bill.lineItems.isNotEmpty
        ? bill.lineItems
        : <BookingBillLineDto>[
            BookingBillLineDto(
              label: 'Monthly Bed Tariff ($unitAscii)',
              category: 'Tariff',
              amount: booking.monthlyRent,
            ),
            if (booking.securityDeposit > 0)
              BookingBillLineDto(
                label: 'Security Deposit (Refundable)',
                category: 'Deposit',
                amount: booking.securityDeposit,
              ),
          ];

    final effectiveTotal =
        bill.totalAmount > 0 ? bill.totalAmount : booking.totalAmount;
    final effectivePaid =
        bill.paidAmount > 0 ? bill.paidAmount : booking.advancePaid;
    final effectiveBalance = bill.balanceDue > 0 || bill.totalAmount > 0
        ? bill.balanceDue
        : booking.pendingDues;

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            _buildHeader(
              documentTitle: 'Booking Invoice',
              documentNumber: bill.invoiceNumber.isNotEmpty
                  ? bill.invoiceNumber
                  : 'INV-${booking.bookingId}',
              propertyName: propertyName,
            ),
            pw.SizedBox(height: 18),
            pw.Container(
              padding: const pw.EdgeInsets.all(14),
              decoration: pw.BoxDecoration(
                borderRadius: pw.BorderRadius.circular(10),
                border: pw.Border.all(color: _border, width: 0.75),
              ),
              child: pw.Column(
                children: [
                  _kvRow('Billed To', booking.tenantName, bold: true),
                  if (booking.tenantPhone.isNotEmpty)
                    _kvRow('Phone', booking.tenantPhone),
                  _kvRow('Accommodation', unitAscii),
                  _kvRow(
                    'Stay Period',
                    '${booking.formattedCheckInDate} -> ${booking.formattedCheckOutDate}',
                  ),
                  if (booking.maskedAadhaar != null &&
                      booking.maskedAadhaar!.isNotEmpty)
                    _kvRow(
                      'Aadhaar KYC',
                      AadhaarPrivacyHelper.mask(booking.maskedAadhaar),
                    ),
                ],
              ),
            ),
            pw.SizedBox(height: 18),
            pw.Text(
              'Itemized Charges',
              style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: _inkPrimary,
              ),
            ),
            pw.SizedBox(height: 8),
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                fontSize: 10,
                fontWeight: pw.FontWeight.bold,
                color: _inkPrimary,
              ),
              headerDecoration: const pw.BoxDecoration(color: _surfaceTint),
              cellStyle: const pw.TextStyle(fontSize: 10, color: _inkPrimary),
              cellPadding: const pw.EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 8,
              ),
              border: pw.TableBorder.all(color: _border, width: 0.6),
              headers: const ['Particulars', 'Category', 'Amount'],
              data: items
                  .map(
                    (i) => [
                      i.label,
                      i.category,
                      _pdfCurrency(i.amount),
                    ],
                  )
                  .toList(),
            ),
            pw.SizedBox(height: 14),
            pw.Container(
              padding: const pw.EdgeInsets.all(14),
              decoration: pw.BoxDecoration(
                color: _surfaceTint,
                borderRadius: pw.BorderRadius.circular(10),
              ),
              child: pw.Column(
                children: [
                  if (bill.taxAmount > 0)
                    _kvRow('Taxes / GST', _pdfCurrency(bill.taxAmount)),
                  _kvRow('Grand Total', _pdfCurrency(effectiveTotal), bold: true),
                  _kvRow('Amount Paid', _pdfCurrency(effectivePaid)),
                  pw.Divider(color: _border),
                  _kvRow(
                    'Balance Payable',
                    _pdfCurrency(effectiveBalance),
                    bold: true,
                  ),
                ],
              ),
            ),
            pw.Spacer(),
            _footer(),
          ],
        ),
      ),
    );

    return doc.save();
  }

  /// Generates a branded Check-Out Security Deposit Settlement Receipt PDF.
  static Future<Uint8List> buildCheckoutSettlementPdf({
    required String propertyName,
    required BookingItemDto booking,
    required CheckoutBookingPayload checkoutPayload,
  }) async {
    final s = checkoutPayload.settlement;
    final doc = pw.Document(
      title: 'DormIn Settlement Receipt #BK-${booking.bookingId}',
      author: 'DormIn',
    );
    final unitAscii = booking.roomBedLabel.replaceAll('·', '/');

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            _buildHeader(
              documentTitle: checkoutPayload.isEmergencyCheckout
                  ? 'Emergency Check-Out Settlement'
                  : 'Check-Out Settlement Receipt',
              documentNumber: 'SET-${booking.bookingId}',
              propertyName: propertyName,
              issuedDate: _formatPdfDate(checkoutPayload.checkOutDate),
            ),
            pw.SizedBox(height: 18),
            pw.Container(
              padding: const pw.EdgeInsets.all(14),
              decoration: pw.BoxDecoration(
                borderRadius: pw.BorderRadius.circular(10),
                border: pw.Border.all(color: _border, width: 0.75),
              ),
              child: pw.Column(
                children: [
                  _kvRow('Tenant Name', booking.tenantName, bold: true),
                  _kvRow('Room / Bed', unitAscii),
                  _kvRow('Check-In Date', booking.formattedCheckInDate),
                  _kvRow(
                    'Check-Out Date',
                    _formatPdfDate(checkoutPayload.checkOutDate),
                  ),
                  if (booking.maskedAadhaar != null &&
                      booking.maskedAadhaar!.isNotEmpty)
                    _kvRow(
                      'Aadhaar KYC',
                      AadhaarPrivacyHelper.mask(booking.maskedAadhaar),
                    ),
                ],
              ),
            ),
            pw.SizedBox(height: 18),
            pw.Text(
              'Security Deposit Settlement Breakdown',
              style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: _inkPrimary,
              ),
            ),
            pw.SizedBox(height: 8),
            pw.Container(
              padding: const pw.EdgeInsets.all(14),
              decoration: pw.BoxDecoration(
                borderRadius: pw.BorderRadius.circular(10),
                border: pw.Border.all(color: _border, width: 0.75),
              ),
              child: pw.Column(
                children: [
                  _kvRow(
                    'Security Deposit Held',
                    _pdfCurrency(s.securityDepositHeld),
                    bold: true,
                  ),
                  _kvRow(
                    'Less: Pending Rent / Dues',
                    '- ${_pdfCurrency(s.pendingRentDues)}',
                  ),
                  _kvRow(
                    'Less: Electricity / Extra Charges',
                    '- ${_pdfCurrency(s.electricityExtraCharges)}',
                  ),
                  _kvRow(
                    'Less: Damages / Deductions',
                    '- ${_pdfCurrency(s.damagesDeductions)}',
                  ),
                  pw.Divider(color: _border),
                  _kvRow(
                    'Total Deductions',
                    _pdfCurrency(s.totalDeductions),
                    bold: true,
                  ),
                  pw.SizedBox(height: 10),
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: pw.BoxDecoration(
                      color: _surfaceTint,
                      borderRadius: pw.BorderRadius.circular(8),
                    ),
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          s.isRefundToTenant
                              ? 'Net Refundable to Tenant'
                              : 'Balance Payable by Tenant',
                          style: pw.TextStyle(
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                            color: _inkPrimary,
                          ),
                        ),
                        pw.Text(
                          _pdfCurrency(
                            s.isRefundToTenant
                                ? s.refundableAmount
                                : s.payableByTenantAmount,
                          ),
                          style: pw.TextStyle(
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold,
                            color: s.isRefundToTenant ? _appleGreen : _appleRed,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (checkoutPayload.deductionNotes != null &&
                checkoutPayload.deductionNotes!.trim().isNotEmpty) ...[
              pw.SizedBox(height: 12),
              pw.Text(
                'Deduction Notes: ${checkoutPayload.deductionNotes!.trim()}',
                style: const pw.TextStyle(fontSize: 10, color: _inkMuted),
              ),
            ],
            if (checkoutPayload.isEmergencyCheckout &&
                checkoutPayload.emergencyReason != null &&
                checkoutPayload.emergencyReason!.trim().isNotEmpty) ...[
              pw.SizedBox(height: 8),
              pw.Text(
                'Emergency Reason: ${checkoutPayload.emergencyReason!.trim()}',
                style: const pw.TextStyle(fontSize: 10, color: _appleRed),
              ),
            ],
            pw.Spacer(),
            _footer(),
          ],
        ),
      ),
    );

    return doc.save();
  }

  static Future<void> previewOrPrintPdf({
    required Uint8List bytes,
    required String name,
  }) async {
    await Printing.layoutPdf(
      name: name,
      onLayout: (_) async => bytes,
    );
  }

  static Future<void> sharePdf({
    required Uint8List bytes,
    required String fileName,
  }) async {
    await Printing.sharePdf(bytes: bytes, filename: fileName);
  }
}

/// Opens WhatsApp with a pre-formatted receipt summary; gracefully copies to
/// clipboard if WhatsApp cannot be launched on the device.
abstract final class WhatsAppShareService {
  static String normalizePhone(String rawPhone) {
    final digits = rawPhone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length == 10) return '91$digits';
    return digits;
  }

  static Future<bool> shareReceipt({
    required String phone,
    required String message,
  }) async {
    final normalized = normalizePhone(phone);
    final encoded = Uri.encodeComponent(message);
    final uri = Uri.parse(
      normalized.isNotEmpty
          ? 'https://wa.me/$normalized?text=$encoded'
          : 'https://wa.me/?text=$encoded',
    );
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (launched) return true;
    } catch (_) {
      // Fallback below
    }
    await Clipboard.setData(ClipboardData(text: message));
    return false;
  }
}
