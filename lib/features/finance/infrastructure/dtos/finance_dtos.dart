import 'package:freezed_annotation/freezed_annotation.dart';

part 'finance_dtos.freezed.dart';
part 'finance_dtos.g.dart';

int _readInt(Map<String, dynamic> json, List<String> keys, {int fallback = 0}) {
  for (final key in keys) {
    final val = json[key];
    if (val is int) return val;
    if (val is num) return val.toInt();
    if (val is String) {
      final parsed = int.tryParse(val.trim());
      if (parsed != null) return parsed;
    }
  }
  return fallback;
}

double _readDouble(
  Map<String, dynamic> json,
  List<String> keys, {
  double fallback = 0.0,
}) {
  for (final key in keys) {
    final val = json[key];
    if (val is double) return val;
    if (val is num) return val.toDouble();
    if (val is String) {
      final parsed = double.tryParse(val.trim().replaceAll(',', ''));
      if (parsed != null) return parsed;
    }
  }
  return fallback;
}

String _readString(
  Map<String, dynamic> json,
  List<String> keys, {
  String fallback = '',
}) {
  for (final key in keys) {
    final val = json[key];
    if (val != null) {
      final s = val.toString().trim();
      if (s.isNotEmpty) return s;
    }
  }
  return fallback;
}

bool _readBool(
  Map<String, dynamic> json,
  List<String> keys, {
  bool fallback = false,
}) {
  for (final key in keys) {
    final val = json[key];
    if (val is bool) return val;
    if (val is num) return val != 0;
    if (val is String) {
      final lower = val.trim().toLowerCase();
      if (lower == 'true' || lower == '1' || lower == 'yes') return true;
      if (lower == 'false' || lower == '0' || lower == 'no') return false;
    }
  }
  return fallback;
}

DateTime? _readDate(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final val = json[key];
    if (val is DateTime) return val;
    if (val is String && val.trim().isNotEmpty) {
      final parsed = DateTime.tryParse(val.trim());
      if (parsed != null) return parsed;
    }
  }
  return null;
}

String formatFinanceDate(DateTime? dt) {
  if (dt == null) return '-';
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

/// Canonical expense categories supported in Quick Expense Logger.
abstract final class FinanceExpenseCategories {
  static const List<String> all = [
    'EB/Electricity',
    'Water',
    'Groceries/Mess',
    'Staff Salary',
    'Repairs/Maintenance',
    'Misc',
  ];

  static String normalize(String raw) {
    final lower = raw.trim().toLowerCase();
    if (lower.isEmpty) return 'Misc';
    if (lower.contains('eb') ||
        lower.contains('electric') ||
        lower.contains('power')) {
      return 'EB/Electricity';
    }
    if (lower.contains('water') || lower.contains('tanker')) {
      return 'Water';
    }
    if (lower.contains('grocer') ||
        lower.contains('mess') ||
        lower.contains('food') ||
        lower.contains('kitchen')) {
      return 'Groceries/Mess';
    }
    if (lower.contains('salary') ||
        lower.contains('staff') ||
        lower.contains('payroll') ||
        lower.contains('wage')) {
      return 'Staff Salary';
    }
    if (lower.contains('repair') ||
        lower.contains('maint') ||
        lower.contains('plumb') ||
        lower.contains('clean')) {
      return 'Repairs/Maintenance';
    }
    return 'Misc';
  }
}

/// Supported payment collection modes.
abstract final class FinancePaymentModes {
  static const List<String> all = [
    'UPI',
    'Cash',
    'Bank Transfer',
    'Card',
  ];
}

/// Live P&L summary hydrated from `POST /api/Payment/ListPaymentSummary`.
@freezed
abstract class FinanceSummaryDto with _$FinanceSummaryDto {
  const FinanceSummaryDto._();

  const factory FinanceSummaryDto({
    @Default(0.0) double totalCollected,
    @Default(0.0) double pendingDues,
    @Default(0.0) double totalExpenses,
    @Default(0.0) double netProfit,
    @Default(0.0) double cashTotal,
    @Default(0.0) double upiTotal,
    @Default(0.0) double bankTotal,
    @Default(0.0) double cardTotal,
    @Default('') String periodLabel,
  }) = _FinanceSummaryDto;

  factory FinanceSummaryDto.fromJson(Map<String, dynamic> json) =>
      _$FinanceSummaryDtoFromJson(json);

  factory FinanceSummaryDto.fromApiMap(Map<String, dynamic> raw) {
    final collected = _readDouble(raw, [
      'TotalCollected',
      'totalCollected',
      'TotalReceived',
      'totalReceived',
      'TotalIncome',
      'totalIncome',
      'CollectedAmount',
      'collectedAmount',
      'GrossRevenue',
      'grossRevenue',
    ]);
    final pending = _readDouble(raw, [
      'PendingDues',
      'pendingDues',
      'TotalPending',
      'totalPending',
      'Outstanding',
      'outstanding',
      'PendingAmount',
      'pendingAmount',
    ]);
    final expenses = _readDouble(raw, [
      'TotalExpenses',
      'totalExpenses',
      'TotalExpense',
      'totalExpense',
      'MiscExpenses',
      'miscExpenses',
      'ExpenseAmount',
      'expenseAmount',
    ]);
    final explicitProfit = _readDouble(raw, [
      'NetProfit',
      'netProfit',
      'ProfitLoss',
      'profitLoss',
    ], fallback: double.nan);
    final netProfit = explicitProfit.isNaN
        ? (collected - expenses)
        : explicitProfit;

    final cash = _readDouble(raw, [
      'CashTotal',
      'cashTotal',
      'CashAmount',
      'cashAmount',
      'Cash',
      'cash',
    ]);
    final upi = _readDouble(raw, [
      'UpiTotal',
      'upiTotal',
      'UPITotal',
      'UpiAmount',
      'upiAmount',
      'UPI',
      'upi',
    ]);
    final bank = _readDouble(raw, [
      'BankTotal',
      'bankTotal',
      'BankTransferTotal',
      'bankTransferTotal',
      'BankAmount',
      'bankAmount',
      'Bank',
      'bank',
    ]);
    final card = _readDouble(raw, [
      'CardTotal',
      'cardTotal',
      'CardAmount',
      'cardAmount',
      'Card',
      'card',
    ]);

    return FinanceSummaryDto(
      totalCollected: collected,
      pendingDues: pending,
      totalExpenses: expenses,
      netProfit: netProfit,
      cashTotal: cash,
      upiTotal: upi,
      bankTotal: bank,
      cardTotal: card,
      periodLabel: _readString(raw, [
        'PeriodLabel',
        'periodLabel',
        'MonthName',
        'monthName',
      ]),
    );
  }

  double get digitalTotal => upiTotal + bankTotal + cardTotal;

  double get modeTotal => cashTotal + digitalTotal;

  double get cashRatio =>
      modeTotal > 0 ? (cashTotal / modeTotal).clamp(0.0, 1.0) : 0.0;

  double get digitalRatio =>
      modeTotal > 0 ? (digitalTotal / modeTotal).clamp(0.0, 1.0) : 0.0;
}

/// Monthly Income vs. Expense bar point hydrated from
/// `POST /api/Payment/ListMonthlyProfitLoss`.
@freezed
abstract class MonthlyProfitLossPointDto with _$MonthlyProfitLossPointDto {
  const MonthlyProfitLossPointDto._();

  const factory MonthlyProfitLossPointDto({
    required String monthLabel,
    @Default(0.0) double income,
    @Default(0.0) double expense,
    @Default(0.0) double netProfit,
  }) = _MonthlyProfitLossPointDto;

  factory MonthlyProfitLossPointDto.fromJson(Map<String, dynamic> json) =>
      _$MonthlyProfitLossPointDtoFromJson(json);

  factory MonthlyProfitLossPointDto.fromApiMap(Map<String, dynamic> raw) {
    final income = _readDouble(raw, [
      'Income',
      'income',
      'TotalIncome',
      'totalIncome',
      'Revenue',
      'revenue',
      'Collected',
      'collected',
    ]);
    final expense = _readDouble(raw, [
      'Expense',
      'expense',
      'TotalExpense',
      'totalExpense',
      'Expenses',
      'expenses',
    ]);
    final net = _readDouble(raw, [
      'NetProfit',
      'netProfit',
      'Profit',
      'profit',
    ], fallback: income - expense);

    var label = _readString(raw, [
      'MonthLabel',
      'monthLabel',
      'MonthName',
      'monthName',
      'Month',
      'month',
      'Period',
      'period',
    ]);
    if (label.length > 3 && !label.contains(' ')) {
      label = label.substring(0, 3);
    }

    return MonthlyProfitLossPointDto(
      monthLabel: label.isEmpty ? 'M' : label,
      income: income,
      expense: expense,
      netProfit: net,
    );
  }
}

/// Category summary point from `POST /api/Payment/ListPaymentCategorySummary`.
@freezed
abstract class PaymentCategorySummaryDto with _$PaymentCategorySummaryDto {
  const factory PaymentCategorySummaryDto({
    required String category,
    @Default(0.0) double amount,
    @Default(0.0) double percentage,
    @Default(0) int transactionCount,
  }) = _PaymentCategorySummaryDto;

  factory PaymentCategorySummaryDto.fromJson(Map<String, dynamic> json) =>
      _$PaymentCategorySummaryDtoFromJson(json);

  factory PaymentCategorySummaryDto.fromApiMap(Map<String, dynamic> raw) {
    return PaymentCategorySummaryDto(
      category: _readString(raw, [
        'Category',
        'category',
        'CategoryName',
        'categoryName',
        'PaymentCategory',
        'paymentCategory',
      ], fallback: 'General'),
      amount: _readDouble(raw, [
        'Amount',
        'amount',
        'TotalAmount',
        'totalAmount',
      ]),
      percentage: _readDouble(raw, [
        'Percentage',
        'percentage',
        'SharePercent',
        'sharePercent',
      ]),
      transactionCount: _readInt(raw, [
        'TransactionCount',
        'transactionCount',
        'Count',
        'count',
      ]),
    );
  }
}

/// Immutable financial ledger entry hydrated from `ListPayment` / `GetPaymentDetails`.
@freezed
abstract class PaymentLedgerItemDto with _$PaymentLedgerItemDto {
  const PaymentLedgerItemDto._();

  const factory PaymentLedgerItemDto({
    required int paymentId,
    @Default('') String receiptNumber,
    @Default(0) int propertyId,
    int? bookingId,
    @Default('') String tenantName,
    @Default('') String tenantPhone,
    @Default('') String roomNumber,
    @Default('') String bedNumber,
    @Default(0.0) double amount,
    @Default('UPI') String paymentMode,
    @Default('Income') String paymentType,
    @Default('Rent') String category,
    @Default('Paid') String status,
    @Default('') String transactionRef,
    DateTime? paymentDate,
    @Default('') String notes,
    @Default(false) bool isReversed,
    int? originalPaymentId,
    @Default('') String invoiceNumber,
    @Default('') String gstNumber,
    @Default(0.0) double gstAmount,
    @Default(false) bool queuedOffline,
  }) = _PaymentLedgerItemDto;

  factory PaymentLedgerItemDto.fromJson(Map<String, dynamic> json) =>
      _$PaymentLedgerItemDtoFromJson(json);

  factory PaymentLedgerItemDto.fromApiMap(Map<String, dynamic> raw) {
    final paymentId = _readInt(raw, [
      'PaymentId',
      'paymentId',
      'PaymentID',
      'Id',
      'id',
      'PaymentLogId',
      'paymentLogId',
    ]);
    final rawType = _readString(raw, [
      'PaymentType',
      'paymentType',
      'TransactionType',
      'transactionType',
      'EntryType',
      'entryType',
    ]);
    final rawCategory = _readString(raw, [
      'Category',
      'category',
      'ExpenseCategory',
      'expenseCategory',
      'PaymentCategory',
      'paymentCategory',
      'FeeType',
      'feeType',
    ]);
    final rawStatus = _readString(raw, [
      'Status',
      'status',
      'PaymentStatus',
      'paymentStatus',
    ], fallback: 'Paid');
    final amount = _readDouble(raw, [
      'Amount',
      'amount',
      'PaidAmount',
      'paidAmount',
      'PaymentAmount',
      'paymentAmount',
      'TotalAmount',
      'totalAmount',
    ]);
    final originalId = _readInt(raw, [
      'OriginalPaymentId',
      'originalPaymentId',
      'ReversedPaymentId',
      'reversedPaymentId',
    ]);

    final isReversalEntry =
        rawType.toLowerCase().contains('revers') ||
        rawType.toLowerCase().contains('credit') ||
        rawStatus.toLowerCase() == 'reversal' ||
        amount < 0 ||
        originalId > 0;
    final isExpenseEntry =
        !isReversalEntry &&
        (rawType.toLowerCase().contains('expense') ||
            rawType.toLowerCase().contains('debit') ||
            rawType.toLowerCase().contains('outflow') ||
            _isExpenseCategory(rawCategory));

    final normalizedType = isReversalEntry
        ? 'Reversal'
        : (isExpenseEntry ? 'Expense' : 'Income');

    final isReversed =
        _readBool(raw, ['IsReversed', 'isReversed']) ||
        rawStatus.toLowerCase() == 'reversed';

    final receipt = _readString(raw, [
      'ReceiptNumber',
      'receiptNumber',
      'ReceiptNo',
      'receiptNo',
    ]);

    return PaymentLedgerItemDto(
      paymentId: paymentId,
      receiptNumber: receipt.isNotEmpty
          ? receipt
          : (paymentId > 0 ? 'RCP-$paymentId' : 'RCP-PENDING'),
      propertyId: _readInt(raw, ['PropertyId', 'propertyId', 'PropertyID']),
      bookingId: _readInt(raw, ['BookingId', 'bookingId', 'BookingID']) > 0
          ? _readInt(raw, ['BookingId', 'bookingId', 'BookingID'])
          : null,
      tenantName: _readString(raw, [
        'TenantName',
        'tenantName',
        'OccupantName',
        'occupantName',
        'GuestName',
        'guestName',
        'CustomerName',
        'customerName',
        'VendorName',
        'vendorName',
        'PaidBy',
        'paidBy',
      ]),
      tenantPhone: _readString(raw, [
        'TenantPhone',
        'tenantPhone',
        'Mobile',
        'mobile',
        'PhoneNumber',
        'phoneNumber',
      ]),
      roomNumber: _readString(raw, [
        'RoomNumber',
        'roomNumber',
        'RoomNo',
        'roomNo',
      ]),
      bedNumber: _readString(raw, [
        'BedNumber',
        'bedNumber',
        'BedNo',
        'bedNo',
        'BedName',
        'bedName',
      ]),
      amount: amount.abs(),
      paymentMode: _readString(raw, [
        'PaymentMode',
        'paymentMode',
        'PaymentMethod',
        'paymentMethod',
        'Mode',
        'mode',
      ], fallback: 'UPI'),
      paymentType: normalizedType,
      category: normalizedType == 'Expense'
          ? FinanceExpenseCategories.normalize(rawCategory)
          : (rawCategory.isEmpty ? 'Rent' : rawCategory),
      status: isReversed ? 'Reversed' : rawStatus,
      transactionRef: _readString(raw, [
        'TransactionRef',
        'transactionRef',
        'ReferenceNo',
        'referenceNo',
        'UtrNumber',
        'utrNumber',
        'TransactionId',
        'transactionId',
      ]),
      paymentDate: _readDate(raw, [
        'PaymentDate',
        'paymentDate',
        'PaidOn',
        'paidOn',
        'CreatedDate',
        'createdDate',
        'CreatedAtUtc',
        'createdAtUtc',
      ]),
      notes: _readString(raw, [
        'Notes',
        'notes',
        'Description',
        'description',
        'Remarks',
        'remarks',
        'Reason',
        'reason',
      ]),
      isReversed: isReversed,
      originalPaymentId: originalId > 0 ? originalId : null,
      invoiceNumber: _readString(raw, [
        'InvoiceNumber',
        'invoiceNumber',
        'InvoiceNo',
        'invoiceNo',
      ]),
      gstNumber: _readString(raw, [
        'Gstin',
        'gstin',
        'GstNumber',
        'gstNumber',
      ]),
      gstAmount: _readDouble(raw, [
        'GstAmount',
        'gstAmount',
        'TaxAmount',
        'taxAmount',
      ]),
      queuedOffline: _readBool(raw, ['QueuedOffline', 'queuedOffline']),
    );
  }

  static bool _isExpenseCategory(String cat) {
    final l = cat.trim().toLowerCase();
    return l.contains('electric') ||
        l.contains('eb/') ||
        l.contains('water') ||
        l.contains('grocer') ||
        l.contains('mess') ||
        l.contains('salary') ||
        l.contains('repair') ||
        l.contains('maint') ||
        l.contains('expense') ||
        l == 'misc';
  }

  bool get isExpense => paymentType.toLowerCase() == 'expense';
  bool get isReversal => paymentType.toLowerCase() == 'reversal';
  bool get isIncome => !isExpense && !isReversal;

  bool get isSettled {
    final s = status.toLowerCase();
    return s == 'paid' || s == 'completed' || s == 'success' || s == 'settled';
  }

  /// Immutable ledger rule: settled non-reversed entries may only be reversed
  /// via `POST /api/Payment/ReversePayment` (Credit Note), never deleted.
  bool get canReverse =>
      paymentId > 0 && isSettled && !isReversed && !isReversal && !queuedOffline;

  String get formattedDate => formatFinanceDate(paymentDate);

  String get unitLabel {
    if (roomNumber.isNotEmpty && bedNumber.isNotEmpty) {
      return 'Room $roomNumber / Bed $bedNumber';
    }
    if (roomNumber.isNotEmpty) return 'Room $roomNumber';
    return '';
  }

  String get displayTitle {
    if (isExpense) {
      return notes.isNotEmpty ? notes : category;
    }
    if (tenantName.isNotEmpty) return tenantName;
    if (bookingId != null) return 'Booking #$bookingId';
    return category;
  }
}

/// Pending / Overdue tenant rent due item from `POST /api/Payment/ListPendingPayments`.
@freezed
abstract class PendingRentItemDto with _$PendingRentItemDto {
  const PendingRentItemDto._();

  const factory PendingRentItemDto({
    @Default(0) int paymentId,
    @Default(0) int bookingId,
    @Default(0) int propertyId,
    required String tenantName,
    @Default('') String tenantPhone,
    @Default('') String roomNumber,
    @Default('') String bedNumber,
    @Default(0.0) double dueAmount,
    @Default(0.0) double paidAmount,
    @Default(0.0) double totalRent,
    DateTime? dueDate,
    @Default(0) int daysOverdue,
    @Default('') String billingPeriod,
  }) = _PendingRentItemDto;

  factory PendingRentItemDto.fromJson(Map<String, dynamic> json) =>
      _$PendingRentItemDtoFromJson(json);

  factory PendingRentItemDto.fromApiMap(Map<String, dynamic> raw) {
    final dueDate = _readDate(raw, [
      'DueDate',
      'dueDate',
      'PaymentDueDate',
      'paymentDueDate',
      'BillingDueDate',
      'billingDueDate',
    ]);
    final explicitOverdue = _readInt(raw, [
      'DaysOverdue',
      'daysOverdue',
      'OverdueDays',
      'overdueDays',
    ], fallback: -1);
    final computedOverdue = explicitOverdue >= 0
        ? explicitOverdue
        : (dueDate != null && dueDate.isBefore(DateTime.now())
              ? DateTime.now().difference(dueDate).inDays
              : 0);

    final totalRent = _readDouble(raw, [
      'TotalRent',
      'totalRent',
      'MonthlyRent',
      'monthlyRent',
      'TotalAmount',
      'totalAmount',
    ]);
    final paidAmount = _readDouble(raw, [
      'PaidAmount',
      'paidAmount',
      'AmountPaid',
      'amountPaid',
    ]);
    final dueAmount = _readDouble(raw, [
      'DueAmount',
      'dueAmount',
      'PendingAmount',
      'pendingAmount',
      'BalanceAmount',
      'balanceAmount',
      'OutstandingAmount',
      'outstandingAmount',
      'Amount',
      'amount',
    ], fallback: (totalRent - paidAmount).clamp(0.0, double.infinity));

    return PendingRentItemDto(
      paymentId: _readInt(raw, ['PaymentId', 'paymentId', 'PaymentID']),
      bookingId: _readInt(raw, ['BookingId', 'bookingId', 'BookingID']),
      propertyId: _readInt(raw, ['PropertyId', 'propertyId', 'PropertyID']),
      tenantName: _readString(raw, [
        'TenantName',
        'tenantName',
        'OccupantName',
        'occupantName',
        'GuestName',
        'guestName',
        'FullName',
        'fullName',
      ], fallback: 'Resident'),
      tenantPhone: _readString(raw, [
        'TenantPhone',
        'tenantPhone',
        'Mobile',
        'mobile',
        'PhoneNumber',
        'phoneNumber',
        'ContactNumber',
        'contactNumber',
      ]),
      roomNumber: _readString(raw, [
        'RoomNumber',
        'roomNumber',
        'RoomNo',
        'roomNo',
      ]),
      bedNumber: _readString(raw, [
        'BedNumber',
        'bedNumber',
        'BedNo',
        'bedNo',
        'BedName',
        'bedName',
      ]),
      dueAmount: dueAmount,
      paidAmount: paidAmount,
      totalRent: totalRent > 0 ? totalRent : dueAmount + paidAmount,
      dueDate: dueDate,
      daysOverdue: computedOverdue,
      billingPeriod: _readString(raw, [
        'BillingPeriod',
        'billingPeriod',
        'RentMonth',
        'rentMonth',
        'MonthName',
        'monthName',
      ]),
    );
  }

  bool get isOverdue => daysOverdue > 0;

  String get formattedDueDate => formatFinanceDate(dueDate);

  String get unitLabel {
    if (roomNumber.isNotEmpty && bedNumber.isNotEmpty) {
      return 'Room $roomNumber / Bed $bedNumber';
    }
    if (roomNumber.isNotEmpty) return 'Room $roomNumber';
    return 'Booking #$bookingId';
  }
}

/// Response payload returned by `POST /api/Payment/ReversePayment`.
@freezed
abstract class ReversePaymentResultDto with _$ReversePaymentResultDto {
  const factory ReversePaymentResultDto({
    @Default(true) bool success,
    @Default(0) int reversalPaymentId,
    @Default(0) int originalPaymentId,
    @Default(0) int propertyId,
    @Default(0.0) double reversedAmount,
    @Default('') String reason,
    @Default('') String referenceNo,
  }) = _ReversePaymentResultDto;

  factory ReversePaymentResultDto.fromJson(Map<String, dynamic> json) =>
      _$ReversePaymentResultDtoFromJson(json);

  factory ReversePaymentResultDto.fromApiMap(Map<String, dynamic> raw) {
    return ReversePaymentResultDto(
      success: _readBool(raw, ['success', 'Success'], fallback: true),
      reversalPaymentId: _readInt(raw, [
        'reversalPaymentId',
        'ReversalPaymentId',
      ]),
      originalPaymentId: _readInt(raw, [
        'originalPaymentId',
        'OriginalPaymentId',
      ]),
      propertyId: _readInt(raw, ['propertyId', 'PropertyId']),
      reversedAmount: _readDouble(raw, ['reversedAmount', 'ReversedAmount']),
      reason: _readString(raw, ['reason', 'Reason']),
      referenceNo: _readString(raw, ['referenceNo', 'ReferenceNo']),
    );
  }
}

/// Typed payload for recording a tenant rent payment via `POST /api/Payment/AddPayment`.
class RecordRentPaymentPayload {
  final int propertyId;
  final int? bookingId;
  final int? pendingPaymentId;
  final String tenantName;
  final String tenantPhone;
  final String roomNumber;
  final String bedNumber;
  final double amount;
  final String paymentMode;
  final String? transactionRef;
  final String? notes;
  final DateTime paymentDate;
  final String category;

  const RecordRentPaymentPayload({
    required this.propertyId,
    this.bookingId,
    this.pendingPaymentId,
    required this.tenantName,
    this.tenantPhone = '',
    this.roomNumber = '',
    this.bedNumber = '',
    required this.amount,
    required this.paymentMode,
    this.transactionRef,
    this.notes,
    required this.paymentDate,
    this.category = 'Rent',
  });

  /// Exact SQL Server `OPENJSON` keys matching `dbo.App_AddPayment`.
  Map<String, dynamic> toSpParameterMap() {
    final dateOnly =
        '${paymentDate.year.toString().padLeft(4, '0')}-${paymentDate.month.toString().padLeft(2, '0')}-${paymentDate.day.toString().padLeft(2, '0')}';
    final resolvedCategory =
        category.trim().toLowerCase() == 'rent' ? 'RoomRent' : category;
    final ref = transactionRef?.trim();
    final note = notes?.trim();
    return {
      'propertyId': propertyId,
      if (bookingId != null && bookingId! > 0) 'bookingId': bookingId,
      if (pendingPaymentId != null && pendingPaymentId! > 0)
        'pendingPaymentId': pendingPaymentId,
      'tenantName': tenantName,
      'amount': amount,
      'paymentMode': paymentMode,
      'paymentType': 'Revenue',
      'category': resolvedCategory,
      'paymentStatus': 'Paid',
      'paymentDate': dateOnly,
      'createdBy': 'Admin',
      if (ref != null && ref.isNotEmpty) 'referenceNo': ref,
      if (note != null && note.isNotEmpty)
        'description': note
      else if (tenantName.trim().isNotEmpty)
        'description': 'Rent payment from ${tenantName.trim()}',
    };
  }
}

/// Typed payload for logging an operational expense via `POST /api/Payment/AddPayment`
/// (or queued offline via `PrioritizedOfflineRequestQueue`).
class LogExpensePayload {
  final int propertyId;
  final String category;
  final double amount;
  final String paymentMode;
  final String description;
  final String? vendorName;
  final String? referenceNo;
  final DateTime expenseDate;

  const LogExpensePayload({
    required this.propertyId,
    required this.category,
    required this.amount,
    required this.paymentMode,
    required this.description,
    this.vendorName,
    this.referenceNo,
    required this.expenseDate,
  });

  /// Exact SQL Server `OPENJSON` keys matching `dbo.App_AddPayment`.
  Map<String, dynamic> toSpParameterMap() {
    final dateOnly =
        '${expenseDate.year.toString().padLeft(4, '0')}-${expenseDate.month.toString().padLeft(2, '0')}-${expenseDate.day.toString().padLeft(2, '0')}';
    final ref = referenceNo?.trim();
    final vendor = vendorName?.trim();
    return {
      'propertyId': propertyId,
      'paymentType': 'Expense',
      'category': FinanceExpenseCategories.normalize(category),
      'amount': amount,
      'paymentMode': paymentMode,
      'paymentStatus': 'Paid',
      'paymentDate': dateOnly,
      'description': description.trim(),
      'createdBy': 'Admin',
      if (vendor != null && vendor.isNotEmpty) 'vendorName': vendor,
      if (ref != null && ref.isNotEmpty) 'referenceNo': ref,
    };
  }
}

/// Typed request body for `POST /api/Payment/ReversePayment`.
class ReversePaymentPayload {
  final int paymentId;
  final int propertyId;
  final String reason;
  final String? referenceNo;

  const ReversePaymentPayload({
    required this.paymentId,
    required this.propertyId,
    required this.reason,
    this.referenceNo,
  });

  Map<String, dynamic> toJson() => {
    'paymentId': paymentId,
    'propertyId': propertyId,
    'reason': reason.trim(),
    if (referenceNo != null && referenceNo!.trim().isNotEmpty)
      'referenceNo': referenceNo!.trim(),
  };
}

/// Outcome of recording a payment or expense (supports offline-safe expense queueing).
class FinanceWriteResult {
  final int paymentId;
  final bool queuedOffline;
  final String? idempotencyKey;
  final String message;
  final PaymentLedgerItemDto receiptItem;

  const FinanceWriteResult({
    required this.paymentId,
    required this.queuedOffline,
    this.idempotencyKey,
    required this.message,
    required this.receiptItem,
  });
}
