import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../bookings/infrastructure/services/booking_pdf_service.dart';
import '../dtos/finance_dtos.dart';

/// Formats currency for built-in Helvetica PDF font using ASCII-safe `Rs. `
/// so zero missing Unicode glyph warnings occur.
String _pdfInr(double amount) {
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

/// Generates crisp, branded DormIn payment receipts and immutable reversal
/// credit-note PDFs for the Unified Finance Hub.
abstract final class FinancePdfService {
  static const PdfColor _brandRose = PdfColor.fromInt(0xFFC8436A);
  static const PdfColor _inkPrimary = PdfColor.fromInt(0xFF1C1C1E);
  static const PdfColor _inkMuted = PdfColor.fromInt(0xFF636366);
  static const PdfColor _border = PdfColor.fromInt(0xFFE5E5EA);
  static const PdfColor _surfaceTint = PdfColor.fromInt(0xFFF2F2F7);
  static const PdfColor _appleGreen = PdfColor.fromInt(0xFF248A3D);
  static const PdfColor _appleRed = PdfColor.fromInt(0xFFD70015);

  static pw.Widget _header({
    required String documentTitle,
    required String documentNumber,
    required String propertyName,
    required String dateLabel,
    PdfColor badgeColor = _brandRose,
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
                    decoration: pw.BoxDecoration(
                      color: badgeColor,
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
                  color: badgeColor,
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
                'Date: $dateLabel',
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
          'Immutable DormIn Financial Ledger - Computer-generated receipt. Settled entries are never deleted; adjustments are recorded via sequential Credit Notes.',
          style: const pw.TextStyle(fontSize: 8.5, color: _inkMuted),
        ),
      ],
    );
  }

  /// Generates a branded DormIn Payment Receipt PDF (supports optional
  /// sequential invoice number and GSTIN/GST breakdown).
  static Future<Uint8List> buildPaymentReceiptPdf({
    required String propertyName,
    required PaymentLedgerItemDto payment,
  }) async {
    final docNo = payment.invoiceNumber.isNotEmpty
        ? payment.invoiceNumber
        : (payment.receiptNumber.isNotEmpty
              ? payment.receiptNumber
              : 'RCP-${payment.paymentId}');
    final dateStr = payment.paymentDate != null
        ? formatFinanceDate(payment.paymentDate)
        : formatFinanceDate(DateTime.now());
    final doc = pw.Document(
      title: 'DormIn Payment Receipt $docNo',
      author: 'DormIn',
    );

    final baseAmount = payment.gstAmount > 0
        ? (payment.amount - payment.gstAmount).clamp(0.0, double.infinity)
        : payment.amount;

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            _header(
              documentTitle: payment.isExpense
                  ? 'Expense Voucher'
                  : (payment.gstNumber.isNotEmpty
                        ? 'Tax Invoice & Receipt'
                        : 'Payment Receipt'),
              documentNumber: docNo,
              propertyName: propertyName,
              dateLabel: dateStr,
            ),
            pw.SizedBox(height: 20),
            pw.Text(
              'Transaction Details',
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
                    payment.isExpense ? 'Payee / Description' : 'Received From',
                    payment.displayTitle,
                    bold: true,
                  ),
                  if (payment.unitLabel.isNotEmpty)
                    _kvRow('Room / Bed', payment.unitLabel),
                  if (payment.bookingId != null)
                    _kvRow('Booking Reference', 'BK-${payment.bookingId}'),
                  _kvRow('Category', payment.category),
                  _kvRow('Payment Mode', payment.paymentMode, bold: true),
                  if (payment.transactionRef.isNotEmpty)
                    _kvRow('UTR / Reference', payment.transactionRef),
                  if (payment.invoiceNumber.isNotEmpty)
                    _kvRow('Sequential Invoice No.', payment.invoiceNumber),
                  if (payment.gstNumber.isNotEmpty)
                    _kvRow('Property GSTIN', payment.gstNumber),
                  _kvRow('Status', payment.status.toUpperCase()),
                ],
              ),
            ),
            pw.SizedBox(height: 20),
            pw.Container(
              padding: const pw.EdgeInsets.all(14),
              decoration: pw.BoxDecoration(
                color: _surfaceTint,
                borderRadius: pw.BorderRadius.circular(10),
                border: pw.Border.all(color: _border, width: 0.75),
              ),
              child: pw.Column(
                children: [
                  if (payment.gstAmount > 0) ...[
                    _kvRow('Taxable Subtotal', _pdfInr(baseAmount)),
                    _kvRow('GST / Tax', _pdfInr(payment.gstAmount)),
                    pw.Divider(color: _border),
                  ],
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        payment.isExpense
                            ? 'Total Expense Recorded'
                            : 'Total Amount Received',
                        style: pw.TextStyle(
                          fontSize: 12,
                          fontWeight: pw.FontWeight.bold,
                          color: _inkPrimary,
                        ),
                      ),
                      pw.Text(
                        _pdfInr(payment.amount),
                        style: pw.TextStyle(
                          fontSize: 15,
                          fontWeight: pw.FontWeight.bold,
                          color: payment.isExpense ? _brandRose : _appleGreen,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (payment.notes.isNotEmpty) ...[
              pw.SizedBox(height: 14),
              pw.Text(
                'Notes: ${payment.notes}',
                style: const pw.TextStyle(fontSize: 10, color: _inkMuted),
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

  /// Generates a branded DormIn Reversal Credit Note PDF referencing the
  /// original payment and mandatory reversal reason.
  static Future<Uint8List> buildReversalCreditNotePdf({
    required String propertyName,
    required PaymentLedgerItemDto originalPayment,
    required ReversePaymentResultDto reversal,
  }) async {
    final cnNo = 'CN-${reversal.reversalPaymentId > 0 ? reversal.reversalPaymentId : originalPayment.paymentId}';
    final doc = pw.Document(
      title: 'DormIn Credit Note $cnNo',
      author: 'DormIn',
    );
    final reversedAmount = reversal.reversedAmount > 0
        ? reversal.reversedAmount
        : originalPayment.amount;

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            _header(
              documentTitle: 'Credit Note / Reversal',
              documentNumber: cnNo,
              propertyName: propertyName,
              dateLabel: formatFinanceDate(DateTime.now()),
              badgeColor: _appleRed,
            ),
            pw.SizedBox(height: 20),
            pw.Container(
              padding: const pw.EdgeInsets.all(14),
              decoration: pw.BoxDecoration(
                borderRadius: pw.BorderRadius.circular(10),
                border: pw.Border.all(color: _border, width: 0.75),
              ),
              child: pw.Column(
                children: [
                  _kvRow(
                    'Original Receipt',
                    originalPayment.receiptNumber.isNotEmpty
                        ? originalPayment.receiptNumber
                        : 'RCP-${originalPayment.paymentId}',
                    bold: true,
                  ),
                  _kvRow(
                    'Original Payment ID',
                    '#${originalPayment.paymentId}',
                  ),
                  if (reversal.reversalPaymentId > 0)
                    _kvRow(
                      'Reversal Entry ID',
                      '#${reversal.reversalPaymentId}',
                    ),
                  _kvRow('Party / Resident', originalPayment.displayTitle),
                  if (originalPayment.unitLabel.isNotEmpty)
                    _kvRow('Room / Bed', originalPayment.unitLabel),
                  _kvRow('Original Mode', originalPayment.paymentMode),
                  _kvRow('Reversal Reason', reversal.reason, bold: true),
                  if (reversal.referenceNo.isNotEmpty)
                    _kvRow('Reference No.', reversal.referenceNo),
                ],
              ),
            ),
            pw.SizedBox(height: 20),
            pw.Container(
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                color: _surfaceTint,
                borderRadius: pw.BorderRadius.circular(10),
                border: pw.Border.all(color: _border, width: 0.75),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Credited / Reversed Amount',
                    style: pw.TextStyle(
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                      color: _inkPrimary,
                    ),
                  ),
                  pw.Text(
                    '- ${_pdfInr(reversedAmount)}',
                    style: pw.TextStyle(
                      fontSize: 15,
                      fontWeight: pw.FontWeight.bold,
                      color: _appleRed,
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

  static Future<void> previewOrPrintPdf({
    required Uint8List bytes,
    required String name,
  }) async {
    await Printing.layoutPdf(name: name, onLayout: (_) async => bytes);
  }

  static Future<void> sharePdf({
    required Uint8List bytes,
    required String fileName,
  }) async {
    await Printing.sharePdf(bytes: bytes, filename: fileName);
  }
}

/// 1-Tap WhatsApp helpers for Rent Reminders & Payment Receipts via `url_launcher`
/// (zero SMS permissions).
abstract final class WhatsAppFinanceHelper {
  static String buildRentReminderMessage({
    required String tenantName,
    required String propertyName,
    required double dueAmount,
    String? roomBedLabel,
    String? dueDateLabel,
  }) {
    final prop = propertyName.trim().isEmpty
        ? 'DormIn Property'
        : propertyName.trim();
    final unit = (roomBedLabel != null && roomBedLabel.trim().isNotEmpty)
        ? ' ($roomBedLabel)'
        : '';
    final dueClause =
        (dueDateLabel != null && dueDateLabel.trim().isNotEmpty && dueDateLabel != '-')
        ? ' (due $dueDateLabel)'
        : '';
    return 'Hi $tenantName, gentle rent reminder from $prop$unit: '
        'your pending rent balance of ${_pdfInr(dueAmount)}$dueClause is due. '
        'Please share the payment screenshot or UTR once completed. Thank you!';
  }

  static String buildReceiptMessage({
    required String tenantName,
    required String propertyName,
    required PaymentLedgerItemDto payment,
  }) {
    final prop = propertyName.trim().isEmpty
        ? 'DormIn Property'
        : propertyName.trim();
    final refLine = payment.transactionRef.isNotEmpty
        ? ' Ref: ${payment.transactionRef}.'
        : '';
    return 'Hi $tenantName, thank you for your payment of '
        '${_pdfInr(payment.amount)} via ${payment.paymentMode} at $prop. '
        'Receipt: ${payment.receiptNumber}.$refLine';
  }

  static Future<bool> sendRentReminder({
    required PendingRentItemDto item,
    required String propertyName,
  }) {
    final message = buildRentReminderMessage(
      tenantName: item.tenantName,
      propertyName: propertyName,
      dueAmount: item.dueAmount,
      roomBedLabel: item.unitLabel,
      dueDateLabel: item.formattedDueDate,
    );
    return WhatsAppShareService.shareReceipt(
      phone: item.tenantPhone,
      message: message,
    );
  }

  static Future<bool> sendPaymentReceipt({
    required PaymentLedgerItemDto payment,
    required String propertyName,
    String? overridePhone,
  }) {
    final message = buildReceiptMessage(
      tenantName: payment.tenantName.isNotEmpty
          ? payment.tenantName
          : 'Resident',
      propertyName: propertyName,
      payment: payment,
    );
    return WhatsAppShareService.shareReceipt(
      phone: overridePhone ?? payment.tenantPhone,
      message: message,
    );
  }
}
