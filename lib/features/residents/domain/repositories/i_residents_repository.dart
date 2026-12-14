import '../../infrastructure/dtos/resident_dtos.dart';

abstract class IResidentsRepository {
  Future<List<ResidentItemDto>> getResidents({
    required int propertyId,
    int page = 1,
    int pageSize = 100,
  });

  Future<List<ActiveLeaveDto>> getActiveLeaves({
    required int propertyId,
    int page = 1,
    int pageSize = 100,
  });

  Future<String> admitResident(CreateResidentPayload payload);

  Future<String> updateResident(UpdateResidentPayload payload);

  Future<String> checkoutResident(CheckoutResidentPayload payload);

  Future<String> createLeaveRequest(LeaveRequestPayload payload);

  Future<String> markLeaveReturn({
    required int propertyId,
    required int occupantId,
    int? leaveId,
  });

  Future<String> sendFeeReminder({
    required int propertyId,
    required int occupantId,
    double? dueAmount,
  });

  Future<void> sendWhatsAppReminder({
    required String mobile,
    required String message,
  });

  Future<String> markFeeAsPaid(MarkFeePaidPayload payload);

  Future<String> deleteResident(int occupantId);
}
