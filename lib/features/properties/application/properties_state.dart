import 'package:equatable/equatable.dart';

import '../infrastructure/dtos/property_dtos.dart';

class PropertiesState extends Equatable {
  final List<PropertyItemDto> properties;
  final List<PropertyTypeDto> propertyTypes;
  final bool isLoading;
  final bool isMutating;
  final bool hasLoaded;
  final String? errorMessage;

  const PropertiesState({
    this.properties = const <PropertyItemDto>[],
    this.propertyTypes = const <PropertyTypeDto>[],
    this.isLoading = false,
    this.isMutating = false,
    this.hasLoaded = false,
    this.errorMessage,
  });

  PropertiesState copyWith({
    List<PropertyItemDto>? properties,
    List<PropertyTypeDto>? propertyTypes,
    bool? isLoading,
    bool? isMutating,
    bool? hasLoaded,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PropertiesState(
      properties: properties ?? this.properties,
      propertyTypes: propertyTypes ?? this.propertyTypes,
      isLoading: isLoading ?? this.isLoading,
      isMutating: isMutating ?? this.isMutating,
      hasLoaded: hasLoaded ?? this.hasLoaded,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    properties,
    propertyTypes,
    isLoading,
    isMutating,
    hasLoaded,
    errorMessage,
  ];
}
