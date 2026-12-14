import '../../../bookings/domain/services/deposit_settlement_calculator.dart';
import '../../domain/entities/active_booking.dart';
import '../../domain/entities/daily_checkin_checkout.dart';
import '../../domain/entities/misc_expense.dart';
import '../../domain/entities/occupant_report_item.dart';
import '../../domain/entities/outstanding_advance.dart';
import '../../domain/entities/payment_log.dart';
import '../../domain/entities/revenue_summary.dart';
import '../../domain/entities/security_deposit_report_item.dart';
import '../dto/active_booking_dto.dart';
import '../dto/daily_checkin_checkout_dto.dart';
import '../dto/misc_expense_dto.dart';
import '../dto/occupant_report_item_dto.dart';
import '../dto/outstanding_advance_dto.dart';
import '../dto/payment_log_dto.dart';
import '../dto/revenue_summary_dto.dart';
import '../dto/security_deposit_report_item_dto.dart';

class ReportMappers {
  static PaymentLog mapPaymentLog(PaymentLogDto dto) {
    return PaymentLog(
      paymentLogId: dto.paymentLogId ?? 0,
      bookingId: dto.bookingId,
      propertyId: dto.propertyId ?? 0,
      amount: dto.amount?.toDouble() ?? 0.0,
      paymentMode: dto.paymentMode,
      transactionRef: dto.transactionRef,
      paidOn: dto.paidOn != null ? DateTime.tryParse(dto.paidOn!) : null,
      paymentStatus: dto.paymentStatus ?? 'Pending',
      remarks: dto.remarks,
    );
  }

  static RevenueSummary mapRevenueSummary(RevenueSummaryDto dto) {
    return RevenueSummary(
      roomRevenue: dto.roomRevenue?.toDouble() ?? 0.0,
      foodRevenue: dto.foodRevenue?.toDouble() ?? 0.0,
      miscRevenue: dto.miscRevenue?.toDouble() ?? 0.0,
      totalReceived: dto.totalReceived?.toDouble() ?? 0.0,
      outstanding: dto.outstanding?.toDouble() ?? 0.0,
    );
  }

  static MiscExpense mapMiscExpense(MiscExpenseDto dto) {
    return MiscExpense(
      paymentId: dto.paymentId ?? 0,
      bookingId: dto.bookingId,
      propertyId: dto.propertyId ?? 0,
      paymentMode: dto.paymentMode,
      category: dto.category ?? 'Miscellaneous',
      referenceNo: dto.referenceNo,
      amount: dto.amount?.toDouble() ?? 0.0,
      description: dto.description,
      receiptImage: dto.receiptImage,
      staffId: dto.staffId,
      createdBy: dto.createdBy,
      createdDate: dto.createdDate != null ? DateTime.tryParse(dto.createdDate!) : null,
    );
  }

  static OutstandingAdvance mapOutstandingAdvance(OutstandingAdvanceDto dto) {
    return OutstandingAdvance(
      bookingId: dto.bookingId ?? 0,
      propertyId: dto.propertyId ?? 0,
      totalAmount: dto.totalAmount?.toDouble() ?? 0.0,
      paidAmount: dto.paidAmount?.toDouble() ?? 0.0,
      outstandingAmount: dto.outstandingAmount?.toDouble() ?? 0.0,
    );
  }

  static ActiveBooking mapActiveBooking(ActiveBookingDto dto) {
    return ActiveBooking(
      rowNo: dto.rowNo ?? 1,
      bookingId: dto.bookingId ?? 0,
      propertyId: dto.propertyId ?? 0,
      propertyName: dto.propertyName ?? 'Property',
      roomId: dto.roomId,
      roomNumber: dto.roomNumber,
      bedId: dto.bedId,
      bedNumber: dto.bedNumber,
      checkInDate: dto.checkInDate != null ? DateTime.tryParse(dto.checkInDate!) : null,
      checkOutDate: dto.checkOutDate != null ? DateTime.tryParse(dto.checkOutDate!) : null,
      totalAmount: dto.totalAmount?.toDouble() ?? 0.0,
      paymentStatus: dto.paymentStatus ?? 'Pending',
      bookingStatus: dto.bookingStatus ?? 'Booked',
      occupants: dto.occupants,
    );
  }

  static DailyCheckinCheckout mapDailyCheckinCheckout(DailyCheckinCheckoutDto dto) {
    return DailyCheckinCheckout(
      rowNo: dto.rowNo ?? 1,
      bookingId: dto.bookingId ?? 0,
      propertyId: dto.propertyId ?? 0,
      propertyName: dto.propertyName ?? 'Property',
      roomId: dto.roomId,
      roomNumber: dto.roomNumber,
      bedId: dto.bedId,
      bedNumber: dto.bedNumber,
      checkInDate: dto.checkInDate != null ? DateTime.tryParse(dto.checkInDate!) : null,
      checkOutDate: dto.checkOutDate != null ? DateTime.tryParse(dto.checkOutDate!) : null,
      bookingStatus: dto.bookingStatus ?? 'CheckedIn',
      occupants: dto.occupants,
    );
  }

  static OccupantReportItem mapOccupantReportItem(OccupantReportItemDto dto) {
    return OccupantReportItem(
      rowNo: dto.rowNo ?? 1,
      occupantId: dto.occupantId ?? 0,
      fullName: dto.fullName ?? 'Guest',
      mobile: dto.mobile,
      email: dto.email,
      govtId: AadhaarPrivacyHelper.forDisplay(
        dto.govtId,
        govtIdType: dto.govtIdType,
      ),
      govtIdType: dto.govtIdType,
      checkInDate: dto.checkInDate != null ? DateTime.tryParse(dto.checkInDate!) : null,
      checkOutDate: dto.checkOutDate != null ? DateTime.tryParse(dto.checkOutDate!) : null,
      isActive: dto.isActive ?? true,
      isCheckedOut: dto.isCheckedOut ?? false,
      bookingId: dto.bookingId,
      roomId: dto.roomId,
      roomNumber: dto.roomNumber,
      propertyId: dto.propertyId ?? 0,
      propertyName: dto.propertyName ?? 'Property',
      remarks: dto.remarks,
    );
  }

  static SecurityDepositReportItem mapSecurityDepositReportItem(SecurityDepositReportItemDto dto) {
    return SecurityDepositReportItem(
      bookingId: dto.bookingId ?? 0,
      bookingCode: dto.bookingCode,
      propertyName: dto.propertyName ?? 'Property',
      roomNumber: dto.roomNumber,
      checkInDate: dto.checkInDate != null ? DateTime.tryParse(dto.checkInDate!) : null,
      checkOutDate: dto.checkOutDate != null ? DateTime.tryParse(dto.checkOutDate!) : null,
      securityDeposit: dto.securityDeposit?.toDouble() ?? 0.0,
      isSDRefund: dto.isSDRefund,
      refundStatus: dto.refundStatus ?? 'Pending',
      fullName: dto.fullName ?? 'Guest',
      mobile: dto.mobile,
      email: dto.email,
      govtId: AadhaarPrivacyHelper.forDisplay(
        dto.govtId,
        govtIdType: dto.govtIdType,
      ),
      govtIdType: dto.govtIdType,
      profession: dto.profession,
      totalAmount: dto.totalAmount?.toDouble() ?? 0.0,
      advancePaid: dto.advancePaid?.toDouble(),
      remainingAmount: dto.remainingAmount?.toDouble(),
      bookingStatus: dto.bookingStatus ?? 'CheckedIn',
    );
  }
}
