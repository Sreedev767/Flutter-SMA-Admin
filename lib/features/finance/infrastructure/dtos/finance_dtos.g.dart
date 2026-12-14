// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'finance_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FinanceSummaryDto _$FinanceSummaryDtoFromJson(Map<String, dynamic> json) =>
    _FinanceSummaryDto(
      totalCollected: (json['totalCollected'] as num?)?.toDouble() ?? 0.0,
      pendingDues: (json['pendingDues'] as num?)?.toDouble() ?? 0.0,
      totalExpenses: (json['totalExpenses'] as num?)?.toDouble() ?? 0.0,
      netProfit: (json['netProfit'] as num?)?.toDouble() ?? 0.0,
      cashTotal: (json['cashTotal'] as num?)?.toDouble() ?? 0.0,
      upiTotal: (json['upiTotal'] as num?)?.toDouble() ?? 0.0,
      bankTotal: (json['bankTotal'] as num?)?.toDouble() ?? 0.0,
      cardTotal: (json['cardTotal'] as num?)?.toDouble() ?? 0.0,
      periodLabel: json['periodLabel'] as String? ?? '',
    );

Map<String, dynamic> _$FinanceSummaryDtoToJson(_FinanceSummaryDto instance) =>
    <String, dynamic>{
      'totalCollected': instance.totalCollected,
      'pendingDues': instance.pendingDues,
      'totalExpenses': instance.totalExpenses,
      'netProfit': instance.netProfit,
      'cashTotal': instance.cashTotal,
      'upiTotal': instance.upiTotal,
      'bankTotal': instance.bankTotal,
      'cardTotal': instance.cardTotal,
      'periodLabel': instance.periodLabel,
    };

_MonthlyProfitLossPointDto _$MonthlyProfitLossPointDtoFromJson(
  Map<String, dynamic> json,
) => _MonthlyProfitLossPointDto(
  monthLabel: json['monthLabel'] as String,
  income: (json['income'] as num?)?.toDouble() ?? 0.0,
  expense: (json['expense'] as num?)?.toDouble() ?? 0.0,
  netProfit: (json['netProfit'] as num?)?.toDouble() ?? 0.0,
);

Map<String, dynamic> _$MonthlyProfitLossPointDtoToJson(
  _MonthlyProfitLossPointDto instance,
) => <String, dynamic>{
  'monthLabel': instance.monthLabel,
  'income': instance.income,
  'expense': instance.expense,
  'netProfit': instance.netProfit,
};

_PaymentCategorySummaryDto _$PaymentCategorySummaryDtoFromJson(
  Map<String, dynamic> json,
) => _PaymentCategorySummaryDto(
  category: json['category'] as String,
  amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
  percentage: (json['percentage'] as num?)?.toDouble() ?? 0.0,
  transactionCount: (json['transactionCount'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$PaymentCategorySummaryDtoToJson(
  _PaymentCategorySummaryDto instance,
) => <String, dynamic>{
  'category': instance.category,
  'amount': instance.amount,
  'percentage': instance.percentage,
  'transactionCount': instance.transactionCount,
};

_PaymentLedgerItemDto _$PaymentLedgerItemDtoFromJson(
  Map<String, dynamic> json,
) => _PaymentLedgerItemDto(
  paymentId: (json['paymentId'] as num).toInt(),
  receiptNumber: json['receiptNumber'] as String? ?? '',
  propertyId: (json['propertyId'] as num?)?.toInt() ?? 0,
  bookingId: (json['bookingId'] as num?)?.toInt(),
  tenantName: json['tenantName'] as String? ?? '',
  tenantPhone: json['tenantPhone'] as String? ?? '',
  roomNumber: json['roomNumber'] as String? ?? '',
  bedNumber: json['bedNumber'] as String? ?? '',
  amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
  paymentMode: json['paymentMode'] as String? ?? 'UPI',
  paymentType: json['paymentType'] as String? ?? 'Income',
  category: json['category'] as String? ?? 'Rent',
  status: json['status'] as String? ?? 'Paid',
  transactionRef: json['transactionRef'] as String? ?? '',
  paymentDate: json['paymentDate'] == null
      ? null
      : DateTime.parse(json['paymentDate'] as String),
  notes: json['notes'] as String? ?? '',
  isReversed: json['isReversed'] as bool? ?? false,
  originalPaymentId: (json['originalPaymentId'] as num?)?.toInt(),
  invoiceNumber: json['invoiceNumber'] as String? ?? '',
  gstNumber: json['gstNumber'] as String? ?? '',
  gstAmount: (json['gstAmount'] as num?)?.toDouble() ?? 0.0,
  queuedOffline: json['queuedOffline'] as bool? ?? false,
);

Map<String, dynamic> _$PaymentLedgerItemDtoToJson(
  _PaymentLedgerItemDto instance,
) => <String, dynamic>{
  'paymentId': instance.paymentId,
  'receiptNumber': instance.receiptNumber,
  'propertyId': instance.propertyId,
  'bookingId': instance.bookingId,
  'tenantName': instance.tenantName,
  'tenantPhone': instance.tenantPhone,
  'roomNumber': instance.roomNumber,
  'bedNumber': instance.bedNumber,
  'amount': instance.amount,
  'paymentMode': instance.paymentMode,
  'paymentType': instance.paymentType,
  'category': instance.category,
  'status': instance.status,
  'transactionRef': instance.transactionRef,
  'paymentDate': instance.paymentDate?.toIso8601String(),
  'notes': instance.notes,
  'isReversed': instance.isReversed,
  'originalPaymentId': instance.originalPaymentId,
  'invoiceNumber': instance.invoiceNumber,
  'gstNumber': instance.gstNumber,
  'gstAmount': instance.gstAmount,
  'queuedOffline': instance.queuedOffline,
};

_PendingRentItemDto _$PendingRentItemDtoFromJson(Map<String, dynamic> json) =>
    _PendingRentItemDto(
      paymentId: (json['paymentId'] as num?)?.toInt() ?? 0,
      bookingId: (json['bookingId'] as num?)?.toInt() ?? 0,
      propertyId: (json['propertyId'] as num?)?.toInt() ?? 0,
      tenantName: json['tenantName'] as String,
      tenantPhone: json['tenantPhone'] as String? ?? '',
      roomNumber: json['roomNumber'] as String? ?? '',
      bedNumber: json['bedNumber'] as String? ?? '',
      dueAmount: (json['dueAmount'] as num?)?.toDouble() ?? 0.0,
      paidAmount: (json['paidAmount'] as num?)?.toDouble() ?? 0.0,
      totalRent: (json['totalRent'] as num?)?.toDouble() ?? 0.0,
      dueDate: json['dueDate'] == null
          ? null
          : DateTime.parse(json['dueDate'] as String),
      daysOverdue: (json['daysOverdue'] as num?)?.toInt() ?? 0,
      billingPeriod: json['billingPeriod'] as String? ?? '',
    );

Map<String, dynamic> _$PendingRentItemDtoToJson(_PendingRentItemDto instance) =>
    <String, dynamic>{
      'paymentId': instance.paymentId,
      'bookingId': instance.bookingId,
      'propertyId': instance.propertyId,
      'tenantName': instance.tenantName,
      'tenantPhone': instance.tenantPhone,
      'roomNumber': instance.roomNumber,
      'bedNumber': instance.bedNumber,
      'dueAmount': instance.dueAmount,
      'paidAmount': instance.paidAmount,
      'totalRent': instance.totalRent,
      'dueDate': instance.dueDate?.toIso8601String(),
      'daysOverdue': instance.daysOverdue,
      'billingPeriod': instance.billingPeriod,
    };

_ReversePaymentResultDto _$ReversePaymentResultDtoFromJson(
  Map<String, dynamic> json,
) => _ReversePaymentResultDto(
  success: json['success'] as bool? ?? true,
  reversalPaymentId: (json['reversalPaymentId'] as num?)?.toInt() ?? 0,
  originalPaymentId: (json['originalPaymentId'] as num?)?.toInt() ?? 0,
  propertyId: (json['propertyId'] as num?)?.toInt() ?? 0,
  reversedAmount: (json['reversedAmount'] as num?)?.toDouble() ?? 0.0,
  reason: json['reason'] as String? ?? '',
  referenceNo: json['referenceNo'] as String? ?? '',
);

Map<String, dynamic> _$ReversePaymentResultDtoToJson(
  _ReversePaymentResultDto instance,
) => <String, dynamic>{
  'success': instance.success,
  'reversalPaymentId': instance.reversalPaymentId,
  'originalPaymentId': instance.originalPaymentId,
  'propertyId': instance.propertyId,
  'reversedAmount': instance.reversedAmount,
  'reason': instance.reason,
  'referenceNo': instance.referenceNo,
};
