import '../../domain/repositories/i_residents_repository.dart';
import '../datasources/residents_remote_data_source.dart';
import '../dtos/resident_dtos.dart';

class ResidentsRepositoryImpl implements IResidentsRepository {
  final IResidentsRemoteDataSource remoteDataSource;

  ResidentsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<ResidentItemDto>> getResidents({
    required int propertyId,
    int page = 1,
    int pageSize = 100,
  }) async {
    final residents = await remoteDataSource.getOccupants(
      propertyId: propertyId,
      page: page,
      pageSize: pageSize,
    );
    return residents;
  }

  @override
  Future<List<ActiveLeaveDto>> getActiveLeaves({
    required int propertyId,
    int page = 1,
    int pageSize = 100,
  }) {
    return remoteDataSource.getActiveLeaves(
      propertyId: propertyId,
      page: page,
      pageSize: pageSize,
    );
  }

  @override
  Future<String> admitResident(CreateResidentPayload payload) {
    return remoteDataSource.insertOccupant(payload);
  }

  @override
  Future<String> updateResident(UpdateResidentPayload payload) {
    return remoteDataSource.updateOccupant(payload);
  }

  @override
  Future<String> checkoutResident(CheckoutResidentPayload payload) {
    return remoteDataSource.checkoutOccupant(payload);
  }

  @override
  Future<String> createLeaveRequest(LeaveRequestPayload payload) {
    return remoteDataSource.createLeaveRequest(payload);
  }

  @override
  Future<String> markLeaveReturn({
    required int propertyId,
    required int occupantId,
    int? leaveId,
  }) {
    return remoteDataSource.markLeaveReturn(
      propertyId: propertyId,
      occupantId: occupantId,
      leaveId: leaveId,
    );
  }

  @override
  Future<String> sendFeeReminder({
    required int propertyId,
    required int occupantId,
    double? dueAmount,
  }) {
    return remoteDataSource.sendFeeReminder(
      propertyId: propertyId,
      occupantId: occupantId,
      dueAmount: dueAmount,
    );
  }

  @override
  Future<void> sendWhatsAppReminder({
    required String mobile,
    required String message,
  }) {
    return remoteDataSource.sendWhatsAppToOccupant(
      mobile: mobile,
      message: message,
    );
  }

  @override
  Future<String> markFeeAsPaid(MarkFeePaidPayload payload) {
    return remoteDataSource.markFeeAsPaid(payload);
  }

  @override
  Future<String> deleteResident(int occupantId) {
    return remoteDataSource.deleteOccupant(occupantId);
  }
}
