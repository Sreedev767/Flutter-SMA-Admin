import '../../domain/repositories/i_properties_repository.dart';
import '../datasources/properties_remote_data_source.dart';
import '../dtos/property_dtos.dart';

class PropertiesRepositoryImpl implements IPropertiesRepository {
  final IPropertiesRemoteDataSource remoteDataSource;

  PropertiesRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<PropertyItemDto>> getProperties({int? propertyId}) {
    return remoteDataSource.getProperties(propertyId: propertyId);
  }

  @override
  Future<List<PropertyTypeDto>> getPropertyTypes() {
    return remoteDataSource.getPropertyTypes();
  }

  @override
  Future<void> insertProperty(CreatePropertyPayload payload) {
    return remoteDataSource.insertProperty(payload);
  }

  @override
  Future<void> updateProperty(UpdatePropertyPayload payload) {
    return remoteDataSource.updateProperty(payload);
  }
}
