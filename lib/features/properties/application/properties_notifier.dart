import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/security/permissions/permissions_provider.dart';
import '../../authentication/application/auth_notifier.dart';
import '../domain/repositories/i_properties_repository.dart';
import '../infrastructure/datasources/properties_remote_data_source.dart';
import '../infrastructure/dtos/property_dtos.dart';
import '../infrastructure/repositories/properties_repository_impl.dart';
import 'properties_state.dart';

final Provider<IPropertiesRemoteDataSource> propertiesRemoteDataSourceProvider =
    Provider<IPropertiesRemoteDataSource>((ref) {
      return PropertiesRemoteDataSource(dio: ref.watch(dioProvider));
    });

final Provider<IPropertiesRepository> propertiesRepositoryProvider =
    Provider<IPropertiesRepository>((ref) {
      return PropertiesRepositoryImpl(
        remoteDataSource: ref.watch(propertiesRemoteDataSourceProvider),
      );
    });

final StateNotifierProvider<PropertiesNotifier, PropertiesState>
propertiesNotifierProvider =
    StateNotifierProvider<PropertiesNotifier, PropertiesState>((ref) {
      final repository = ref.watch(propertiesRepositoryProvider);
      final notifier = PropertiesNotifier(
        repository: repository,
        onPermissionsRefresh: () async {
          ref.invalidate(permissionsProvider);
          await ref.read(permissionsProvider.future).catchError((_) => null);
        },
      );
      Future.microtask(notifier.loadAll);
      return notifier;
    });

String _friendlyPropError(Object error) {
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map) {
      final msg =
          data['message'] ?? data['detail'] ?? data['title'] ?? data['error'];
      if (msg != null && msg.toString().trim().isNotEmpty) {
        return msg.toString().trim();
      }
    }
    if (error.response?.statusCode == 403) {
      return 'Only the property owner can create or modify properties.';
    }
    return error.message ?? 'Could not complete property request.';
  }
  return error.toString().replaceFirst('Exception: ', '');
}

class PropertiesNotifier extends StateNotifier<PropertiesState> {
  final IPropertiesRepository repository;
  final Future<void> Function()? onPermissionsRefresh;

  PropertiesNotifier({
    required this.repository,
    this.onPermissionsRefresh,
  }) : super(const PropertiesState());

  Future<void> loadAll({bool isRefresh = false}) async {
    state = state.copyWith(isLoading: !isRefresh, clearError: true);
    try {
      final results = await Future.wait<dynamic>([
        repository.getProperties(),
        repository
            .getPropertyTypes()
            .catchError((_) => const <PropertyTypeDto>[]),
      ]);
      if (!mounted) return;
      final props = results[0] as List<PropertyItemDto>;
      final types = results[1] as List<PropertyTypeDto>;
      final typeMap = <int, String>{
        for (final t in types) t.propertyTypeId: t.propertyTypeName,
      };
      final enriched = props
          .map(
            (p) => (p.propertyTypeId != null &&
                    typeMap.containsKey(p.propertyTypeId))
                ? p.copyWith(propertyTypeName: typeMap[p.propertyTypeId]!)
                : p,
          )
          .toList();

      state = state.copyWith(
        properties: enriched,
        propertyTypes: types,
        isLoading: false,
        hasLoaded: true,
        clearError: true,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: _friendlyPropError(e),
      );
    }
  }

  Future<String?> createProperty(CreatePropertyPayload payload) async {
    state = state.copyWith(isMutating: true, clearError: true);
    try {
      await repository.insertProperty(payload);
      if (!mounted) return null;
      state = state.copyWith(isMutating: false);
      await loadAll(isRefresh: true);
      await onPermissionsRefresh?.call();
      return null;
    } catch (e) {
      final msg = _friendlyPropError(e);
      if (mounted) {
        state = state.copyWith(isMutating: false, errorMessage: msg);
      }
      return msg;
    }
  }

  Future<String?> updateProperty(UpdatePropertyPayload payload) async {
    state = state.copyWith(isMutating: true, clearError: true);
    try {
      await repository.updateProperty(payload);
      if (!mounted) return null;
      state = state.copyWith(isMutating: false);
      await loadAll(isRefresh: true);
      await onPermissionsRefresh?.call();
      return null;
    } catch (e) {
      final msg = _friendlyPropError(e);
      if (mounted) {
        state = state.copyWith(isMutating: false, errorMessage: msg);
      }
      return msg;
    }
  }
}
