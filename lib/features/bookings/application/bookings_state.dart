import 'package:equatable/equatable.dart';

import '../infrastructure/dtos/booking_dtos.dart';

class BookingsState extends Equatable {
  final int? propertyId;
  final List<BookingItemDto> bookings;
  final BookingStatus selectedStatus;
  final String searchQuery;
  final bool isLoading;
  final bool isRefreshing;
  final bool isMutating;
  final bool hasLoaded;
  final String? errorMessage;

  /// Non-null when an ACID HTTP 409 `BED_ALREADY_OCCUPIED` conflict occurs.
  final String? conflictAlertMessage;

  const BookingsState({
    this.propertyId,
    this.bookings = const <BookingItemDto>[],
    this.selectedStatus = BookingStatus.active,
    this.searchQuery = '',
    this.isLoading = false,
    this.isRefreshing = false,
    this.isMutating = false,
    this.hasLoaded = false,
    this.errorMessage,
    this.conflictAlertMessage,
  });

  int countForStatus(BookingStatus status) =>
      bookings.where((b) => b.status == status).length;

  List<BookingItemDto> get filteredBookings {
    final query = searchQuery.trim().toLowerCase();
    return bookings.where((b) {
      if (b.status != selectedStatus) return false;
      if (query.isEmpty) return true;
      return b.tenantName.toLowerCase().contains(query) ||
          b.tenantPhone.toLowerCase().contains(query) ||
          b.roomNumber.toLowerCase().contains(query) ||
          b.bedNumber.toLowerCase().contains(query) ||
          b.bookingCode.toLowerCase().contains(query);
    }).toList();
  }

  /// Locates an active/notice booking matching a given `roomId` / `bedId`
  /// (used for deep-linking 1-tap Check-Out from Visual Bed Map).
  BookingItemDto? findActiveBookingForBed({int? roomId, int? bedId}) {
    for (final b in bookings) {
      final isLive =
          b.status == BookingStatus.active || b.status == BookingStatus.notice;
      if (!isLive) continue;
      if (bedId != null && bedId > 0 && b.bedId == bedId) return b;
      if (roomId != null &&
          roomId > 0 &&
          b.roomId == roomId &&
          (bedId == null || bedId <= 0)) {
        return b;
      }
    }
    return null;
  }

  BookingsState copyWith({
    int? propertyId,
    List<BookingItemDto>? bookings,
    BookingStatus? selectedStatus,
    String? searchQuery,
    bool? isLoading,
    bool? isRefreshing,
    bool? isMutating,
    bool? hasLoaded,
    String? errorMessage,
    bool clearError = false,
    String? conflictAlertMessage,
    bool clearConflictAlert = false,
  }) {
    return BookingsState(
      propertyId: propertyId ?? this.propertyId,
      bookings: bookings ?? this.bookings,
      selectedStatus: selectedStatus ?? this.selectedStatus,
      searchQuery: searchQuery ?? this.searchQuery,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isMutating: isMutating ?? this.isMutating,
      hasLoaded: hasLoaded ?? this.hasLoaded,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      conflictAlertMessage: clearConflictAlert
          ? null
          : (conflictAlertMessage ?? this.conflictAlertMessage),
    );
  }

  @override
  List<Object?> get props => [
    propertyId,
    bookings,
    selectedStatus,
    searchQuery,
    isLoading,
    isRefreshing,
    isMutating,
    hasLoaded,
    errorMessage,
    conflictAlertMessage,
  ];
}

class BookingDetailsState extends Equatable {
  final int bookingId;
  final BookingItemDto? booking;
  final BookingFullBillDto? fullBill;
  final SignedKycUrlDto? signedKyc;
  final bool isLoading;
  final bool isLoadingKyc;
  final bool isMutating;
  final String? errorMessage;
  final String? kycRestrictedMessage;

  const BookingDetailsState({
    required this.bookingId,
    this.booking,
    this.fullBill,
    this.signedKyc,
    this.isLoading = false,
    this.isLoadingKyc = false,
    this.isMutating = false,
    this.errorMessage,
    this.kycRestrictedMessage,
  });

  BookingDetailsState copyWith({
    BookingItemDto? booking,
    BookingFullBillDto? fullBill,
    SignedKycUrlDto? signedKyc,
    bool clearSignedKyc = false,
    bool? isLoading,
    bool? isLoadingKyc,
    bool? isMutating,
    String? errorMessage,
    bool clearError = false,
    String? kycRestrictedMessage,
    bool clearKycRestricted = false,
  }) {
    return BookingDetailsState(
      bookingId: bookingId,
      booking: booking ?? this.booking,
      fullBill: fullBill ?? this.fullBill,
      signedKyc: clearSignedKyc ? null : (signedKyc ?? this.signedKyc),
      isLoading: isLoading ?? this.isLoading,
      isLoadingKyc: isLoadingKyc ?? this.isLoadingKyc,
      isMutating: isMutating ?? this.isMutating,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      kycRestrictedMessage: clearKycRestricted
          ? null
          : (kycRestrictedMessage ?? this.kycRestrictedMessage),
    );
  }

  @override
  List<Object?> get props => [
    bookingId,
    booking,
    fullBill,
    signedKyc,
    isLoading,
    isLoadingKyc,
    isMutating,
    errorMessage,
    kycRestrictedMessage,
  ];
}
