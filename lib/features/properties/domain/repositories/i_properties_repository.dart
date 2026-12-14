import '../../infrastructure/dtos/property_dtos.dart';

abstract class IPropertiesRepository {
  Future<List<PropertyItemDto>> getProperties({int? propertyId});

  Future<List<PropertyTypeDto>> getPropertyTypes();

  Future<void> insertProperty(CreatePropertyPayload payload);

  Future<void> updateProperty(UpdatePropertyPayload payload);
}
