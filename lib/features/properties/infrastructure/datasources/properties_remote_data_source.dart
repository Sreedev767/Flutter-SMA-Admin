import 'dart:convert';
import 'package:dio/dio.dart';

import '../../../../core/network/sp_result_parser.dart';
import '../dtos/property_dtos.dart';

abstract class IPropertiesRemoteDataSource {
  Future<List<PropertyItemDto>> getProperties({int? propertyId});
  Future<List<PropertyTypeDto>> getPropertyTypes();
  Future<void> insertProperty(CreatePropertyPayload payload);
  Future<void> updateProperty(UpdatePropertyPayload payload);
}

/// Live `.NET C#` Property Management data source matching:
/// - `POST /api/Property/GetProperties`
/// - `POST /api/Property/InsertProperty`
/// - `PUT /api/Property/UpdateProperty` (direct JSON `UpdatePropertyRequest`)
/// - `GET /api/Property/GetPropertyTypes`
class PropertiesRemoteDataSource implements IPropertiesRemoteDataSource {
  final Dio dio;

  PropertiesRemoteDataSource({required this.dio});

  Map<String, dynamic> _buildPayload(Map<String, dynamic> params) {
    return <String, dynamic>{
      'BusinessUnit': 'DormIn',
      'Parameter': jsonEncode(params),
    };
  }

  @override
  Future<List<PropertyItemDto>> getProperties({int? propertyId}) async {
    final response = await dio.post(
      '/api/Property/GetProperties',
      data: _buildPayload({
        if (propertyId != null && propertyId > 0) 'propertyId': propertyId,
      }),
    );
    return SpResultParser.extractMapList(response.data)
        .map(PropertyItemDto.fromApiMap)
        .where((p) => p.propertyId > 0)
        .toList();
  }

  @override
  Future<List<PropertyTypeDto>> getPropertyTypes() async {
    try {
      final response = await dio.get('/api/Property/GetPropertyTypes');
      return SpResultParser.extractMapList(response.data)
          .map(PropertyTypeDto.fromApiMap)
          .where((t) => t.propertyTypeId > 0)
          .toList();
    } on DioException catch (e) {
      if (e.response?.statusCode == 405) {
        final response = await dio.post(
          '/api/Property/GetPropertyTypes',
          data: _buildPayload(const <String, dynamic>{}),
        );
        return SpResultParser.extractMapList(response.data)
            .map(PropertyTypeDto.fromApiMap)
            .where((t) => t.propertyTypeId > 0)
            .toList();
      }
      rethrow;
    }
  }

  @override
  Future<void> insertProperty(CreatePropertyPayload payload) async {
    final response = await dio.post(
      '/api/Property/InsertProperty',
      data: _buildPayload(payload.toApiMap()),
    );
    SpResultParser.assertMutationSuccess(
      response.data,
      fallbackMessage: 'Unable to create property.',
    );
  }

  @override
  Future<void> updateProperty(UpdatePropertyPayload payload) async {
    final response = await dio.put(
      '/api/Property/UpdateProperty',
      data: payload.toRequestJson(),
    );
    SpResultParser.assertMutationSuccess(
      response.data,
      fallbackMessage: 'Unable to update property.',
    );
  }
}
