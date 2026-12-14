import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/connectivity/connectivity_notifier.dart';
import '../../../core/security/permissions/permissions_provider.dart';
import '../../authentication/application/auth_notifier.dart';
import '../../rooms/application/rooms_notifier.dart';
import '../domain/exceptions/booking_exceptions.dart';
import '../domain/repositories/i_bookings_repository.dart';
import '../infrastructure/datasources/bookings_remote_data_source.dart';
import '../infrastructure/dtos/booking_dtos.dart';
import '../infrastructure/repositories/bookings_repository_impl.dart';
import 'bookings_state.dart';

final Provider<IBookingsRemoteDataSource> bookingsRemoteDataSourceProvider =
    Provider<IBookingsRemoteDataSource>((ref) {
      return BookingsRemoteDataSource(dio: ref.watch(dioProvider));
    });

final Provider<IBookingsRepository> bookingsRepositoryProvider =
    Provider<IBookingsRepository>((ref) {
      return BookingsRepositoryImpl(
        remoteDataSource: ref.watch(bookingsRemoteDataSourceProvider),
        connectivityService: ref.watch(connectivityServiceProvider),
      );
    });

final StateNotifierProvider<BookingsNotifier, BookingsState>
bookingsNotifierProvider = StateNotifierProvider<BookingsNotifier, BookingsState>((
  ref,
) {
  final repository = ref.watch(bookingsRepositoryProvider);
  final activePropId = ref.watch(activePropertyIdProvider);
  final notifier = BookingsNotifier(
    repository: repository,
    onRoomsRefreshNeeded: (propertyId) {
      if (propertyId > 0) {
        ref
            .read(roomsNotifierProvider.notifier)
            .loadBoard(propertyId: propertyId, isRefresh: true);
      }
    },
  );
  if (activePropId != null && activePropId > 0) {
    Future.microtask(() => notifier.loadBookings(propertyId: activePropId));
  }
  return notifier;
});

final AutoDisposeStateNotifierProviderFamily<
  BookingDetailsNotifier,
  BookingDetailsState,
  int
>
bookingDetailsNotifierProvider =
    StateNotifierProvider.autoDispose.family<
      BookingDetailsNotifier,
      BookingDetailsState,
      int
    >((ref, bookingId) {
      final repository = ref.watch(bookingsRepositoryProvider);
      final propertyId = ref.watch(activePropertyIdProvider) ?? 0;

      BookingItemDto? cachedBooking;
      for (final b in ref.read(bookingsNotifierProvider).bookings) {
        if (b.bookingId == bookingId) {
          cachedBooking = b;
          break;
        }
      }

      final notifier = BookingDetailsNotifier(
        repository: repository,
        bookingId: bookingId,
        propertyId: propertyId,
        initialBooking: cachedBooking,
        onBookingsAndRoomsChanged: () {
          if (propertyId > 0) {
            ref
                .read(bookingsNotifierProvider.notifier)
                .loadBookings(propertyId: propertyId, isRefresh: true);
            ref
                .read(roomsNotifierProvider.notifier)
                .loadBoard(propertyId: propertyId, isRefresh: true);
          }
        },
      );
      if (propertyId > 0) {
        Future.microtask(notifier.loadDetails);
      }
      return notifier;
    });

class BookingActionOutcome<T> {
  final bool isSuccess;
  final T? data;
  final String? errorMessage;
  final bool isBedConflict;
  final BookingCreateResultDto? partialResult;
  final bool partialKycUploaded;
  final bool partialCheckedIn;

  const BookingActionOutcome.success([this.data])
    : isSuccess = true,
      errorMessage = null,
      isBedConflict = false,
      partialResult = null,
      partialKycUploaded = false,
      partialCheckedIn = false;

  const BookingActionOutcome.failure(
    this.errorMessage, {
    this.isBedConflict = false,
    this.partialResult,
    this.partialKycUploaded = false,
    this.partialCheckedIn = false,
  }) : isSuccess = false,
       data = null;
}

String extractBookingError(Object error) {
  if (error is PartialBookingCheckInException) return error.message;
  if (error is BedAlreadyOccupiedException) return error.message;
  if (error is KycAccessRestrictedException) return error.message;
  if (error is OfflineOperationBlockedException) return error.message;
  if (error is FormatException) return error.message;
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
      return 'You do not have permission to perform this booking action.';
    }
    if (error.response?.statusCode == 409) {
      return 'This bed is already occupied or booked. Refreshing live availability.';
    }
    return error.message ?? 'Network error while processing booking request.';
  }
  return error.toString().replaceFirst('Exception: ', '');
}

class BookingsNotifier extends StateNotifier<BookingsState> {
  final IBookingsRepository repository;
  final void Function(int propertyId)? onRoomsRefreshNeeded;

  BookingsNotifier({
    required this.repository,
    this.onRoomsRefreshNeeded,
  }) : super(const BookingsState());

  Future<void> loadBookings({
    required int propertyId,
    bool isRefresh = false,
  }) async {
    if (propertyId <= 0) return;
    final propertyChanged =
        state.propertyId != null && state.propertyId != propertyId;

    state = state.copyWith(
      propertyId: propertyId,
      isLoading: !isRefresh || propertyChanged,
      isRefreshing: isRefresh && !propertyChanged,
      searchQuery: propertyChanged ? '' : state.searchQuery,
      clearError: true,
    );

    try {
      final items = await repository.listBookings(propertyId: propertyId);
      if (!mounted) return;
      state = state.copyWith(
        propertyId: propertyId,
        bookings: items,
        isLoading: false,
        isRefreshing: false,
        hasLoaded: true,
        clearError: true,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        isRefreshing: false,
        errorMessage: extractBookingError(e),
      );
    }
  }

  void selectStatus(BookingStatus status) {
    if (state.selectedStatus == status) return;
    state = state.copyWith(selectedStatus: status);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void dismissConflictAlert() {
    state = state.copyWith(clearConflictAlert: true);
  }

  Future<BookingActionOutcome<BookingCreateResultDto>> createAndCheckIn(
    CreateCheckInBookingPayload payload,
  ) async {
    state = state.copyWith(
      isMutating: true,
      clearError: true,
      clearConflictAlert: true,
    );
    try {
      final result = await repository.createBookingAndCheckIn(payload);
      if (!mounted) return BookingActionOutcome.success(result);
      state = state.copyWith(isMutating: false);
      await loadBookings(propertyId: payload.propertyId, isRefresh: true);
      onRoomsRefreshNeeded?.call(payload.propertyId);
      return BookingActionOutcome.success(result);
    } on PartialBookingCheckInException catch (e) {
      final partial = BookingCreateResultDto(
        bookingId: e.bookingId,
        sessionId: e.sessionId,
        bookingStatus: e.checkedIn ? 'CheckedIn' : 'Confirmed',
      );
      if (mounted) {
        state = state.copyWith(isMutating: false, errorMessage: e.message);
      }
      onRoomsRefreshNeeded?.call(payload.propertyId);
      return BookingActionOutcome.failure(
        e.message,
        partialResult: partial,
        partialKycUploaded: e.kycUploaded,
        partialCheckedIn: e.checkedIn,
      );
    } on BedAlreadyOccupiedException catch (e) {
      if (mounted) {
        state = state.copyWith(
          isMutating: false,
          conflictAlertMessage: e.message,
        );
      }
      onRoomsRefreshNeeded?.call(payload.propertyId);
      return BookingActionOutcome.failure(e.message, isBedConflict: true);
    } catch (e) {
      final msg = extractBookingError(e);
      if (mounted) {
        state = state.copyWith(isMutating: false, errorMessage: msg);
      }
      return BookingActionOutcome.failure(msg);
    }
  }

  Future<BookingActionOutcome<void>> checkInExisting({
    required int propertyId,
    required int bookingId,
    int? roomId,
    int? bedId,
  }) async {
    state = state.copyWith(
      isMutating: true,
      clearError: true,
      clearConflictAlert: true,
    );
    try {
      await repository.checkInBooking(
        propertyId: propertyId,
        bookingId: bookingId,
        roomId: roomId,
        bedId: bedId,
      );
      if (!mounted) return const BookingActionOutcome.success();
      state = state.copyWith(isMutating: false);
      await loadBookings(propertyId: propertyId, isRefresh: true);
      onRoomsRefreshNeeded?.call(propertyId);
      return const BookingActionOutcome.success();
    } on BedAlreadyOccupiedException catch (e) {
      if (mounted) {
        state = state.copyWith(
          isMutating: false,
          conflictAlertMessage: e.message,
        );
      }
      onRoomsRefreshNeeded?.call(propertyId);
      return BookingActionOutcome.failure(e.message, isBedConflict: true);
    } catch (e) {
      final msg = extractBookingError(e);
      if (mounted) {
        state = state.copyWith(isMutating: false, errorMessage: msg);
      }
      return BookingActionOutcome.failure(msg);
    }
  }

  Future<BookingActionOutcome<void>> checkOutBooking(
    CheckoutBookingPayload payload,
  ) async {
    state = state.copyWith(isMutating: true, clearError: true);
    try {
      await repository.checkOutBooking(payload);
      if (!mounted) return const BookingActionOutcome.success();
      state = state.copyWith(isMutating: false);
      await loadBookings(propertyId: payload.propertyId, isRefresh: true);
      onRoomsRefreshNeeded?.call(payload.propertyId);
      return const BookingActionOutcome.success();
    } catch (e) {
      final msg = extractBookingError(e);
      if (mounted) {
        state = state.copyWith(isMutating: false, errorMessage: msg);
      }
      return BookingActionOutcome.failure(msg);
    }
  }

  Future<BookingActionOutcome<void>> extendBooking(
    ExtendBookingPayload payload,
  ) async {
    state = state.copyWith(isMutating: true, clearError: true);
    try {
      await repository.extendBooking(payload);
      if (!mounted) return const BookingActionOutcome.success();
      state = state.copyWith(isMutating: false);
      await loadBookings(propertyId: payload.propertyId, isRefresh: true);
      onRoomsRefreshNeeded?.call(payload.propertyId);
      return const BookingActionOutcome.success();
    } on BedAlreadyOccupiedException catch (e) {
      if (mounted) {
        state = state.copyWith(
          isMutating: false,
          conflictAlertMessage: e.message,
        );
      }
      onRoomsRefreshNeeded?.call(payload.propertyId);
      return BookingActionOutcome.failure(e.message, isBedConflict: true);
    } catch (e) {
      final msg = extractBookingError(e);
      if (mounted) {
        state = state.copyWith(isMutating: false, errorMessage: msg);
      }
      return BookingActionOutcome.failure(msg);
    }
  }

  Future<BookingActionOutcome<void>> cancelBooking({
    required int propertyId,
    required int bookingId,
    String? reason,
  }) async {
    state = state.copyWith(isMutating: true, clearError: true);
    try {
      await repository.cancelBooking(
        propertyId: propertyId,
        bookingId: bookingId,
        reason: reason,
      );
      if (!mounted) return const BookingActionOutcome.success();
      state = state.copyWith(isMutating: false);
      await loadBookings(propertyId: propertyId, isRefresh: true);
      onRoomsRefreshNeeded?.call(propertyId);
      return const BookingActionOutcome.success();
    } catch (e) {
      final msg = extractBookingError(e);
      if (mounted) {
        state = state.copyWith(isMutating: false, errorMessage: msg);
      }
      return BookingActionOutcome.failure(msg);
    }
  }

  Future<BookingFullBillDto> fetchInvoice({
    required int propertyId,
    required int bookingId,
  }) async {
    try {
      return await repository.getBookingInvoice(
        propertyId: propertyId,
        bookingId: bookingId,
      );
    } catch (_) {
      return repository.getBookingFullBill(
        propertyId: propertyId,
        bookingId: bookingId,
      );
    }
  }
}

class BookingDetailsNotifier extends StateNotifier<BookingDetailsState> {
  final IBookingsRepository repository;
  final int bookingId;
  final int propertyId;
  final void Function()? onBookingsAndRoomsChanged;

  BookingDetailsNotifier({
    required this.repository,
    required this.bookingId,
    required this.propertyId,
    BookingItemDto? initialBooking,
    this.onBookingsAndRoomsChanged,
  }) : super(
         BookingDetailsState(bookingId: bookingId, booking: initialBooking),
       );

  Future<void> loadDetails() async {
    if (propertyId <= 0 || bookingId <= 0) return;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final results = await Future.wait<dynamic>([
        repository
            .getBookingDetails(propertyId: propertyId, bookingId: bookingId)
            .catchError((_) => state.booking),
        repository
            .getBookingFullBill(propertyId: propertyId, bookingId: bookingId)
            .then<BookingFullBillDto?>((v) => v)
            .catchError((_) => state.fullBill),
      ]);
      if (!mounted) return;
      state = state.copyWith(
        booking: (results[0] as BookingItemDto?) ?? state.booking,
        fullBill: (results[1] as BookingFullBillDto?) ?? state.fullBill,
        isLoading: false,
        clearError: true,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: extractBookingError(e),
      );
    }
  }

  /// Drops the signed KYC URL from provider state (`SEC-08`) so it can't be
  /// re-read after the in-app viewer is dismissed or the page is left.
  void clearSignedKyc() {
    if (!mounted) return;
    if (state.signedKyc == null) return;
    state = state.copyWith(clearSignedKyc: true);
  }

  Future<BookingActionOutcome<SignedKycUrlDto>> loadSignedKycUrl() async {
    final publicId = state.booking?.kycPublicId;
    if (publicId == null || publicId.trim().isEmpty) {
      const msg = 'No KYC document has been uploaded for this booking yet.';
      state = state.copyWith(kycRestrictedMessage: msg);
      return const BookingActionOutcome.failure(msg);
    }

    state = state.copyWith(
      isLoadingKyc: true,
      clearKycRestricted: true,
      clearSignedKyc: true,
    );
    try {
      final dto = await repository.getSignedKycUrl(
        publicId: publicId,
        propertyId: propertyId,
      );
      if (!mounted) return BookingActionOutcome.success(dto);
      state = state.copyWith(
        signedKyc: dto,
        isLoadingKyc: false,
        clearKycRestricted: true,
      );
      return BookingActionOutcome.success(dto);
    } on KycAccessRestrictedException catch (e) {
      if (mounted) {
        state = state.copyWith(
          isLoadingKyc: false,
          kycRestrictedMessage: e.message,
        );
      }
      return BookingActionOutcome.failure(e.message);
    } catch (e) {
      final msg = extractBookingError(e);
      if (mounted) {
        state = state.copyWith(isLoadingKyc: false, kycRestrictedMessage: msg);
      }
      return BookingActionOutcome.failure(msg);
    }
  }

  Future<BookingActionOutcome<BookingFullBillDto>> fetchInvoice() async {
    try {
      final invoice = await repository.getBookingInvoice(
        propertyId: propertyId,
        bookingId: bookingId,
      );
      if (mounted) {
        state = state.copyWith(fullBill: invoice);
      }
      return BookingActionOutcome.success(invoice);
    } catch (_) {
      final fallback =
          state.fullBill ??
          BookingFullBillDto(
            bookingId: bookingId,
            invoiceNumber: 'INV-$bookingId',
          );
      return BookingActionOutcome.success(fallback);
    }
  }

  Future<BookingActionOutcome<void>> extendStay(
    ExtendBookingPayload payload,
  ) async {
    state = state.copyWith(isMutating: true, clearError: true);
    try {
      await repository.extendBooking(payload);
      if (!mounted) return const BookingActionOutcome.success();
      state = state.copyWith(isMutating: false);
      await loadDetails();
      onBookingsAndRoomsChanged?.call();
      return const BookingActionOutcome.success();
    } on BedAlreadyOccupiedException catch (e) {
      if (mounted) {
        state = state.copyWith(isMutating: false, errorMessage: e.message);
      }
      return BookingActionOutcome.failure(e.message, isBedConflict: true);
    } catch (e) {
      final msg = extractBookingError(e);
      if (mounted) {
        state = state.copyWith(isMutating: false, errorMessage: msg);
      }
      return BookingActionOutcome.failure(msg);
    }
  }

  Future<BookingActionOutcome<void>> checkOut(
    CheckoutBookingPayload payload,
  ) async {
    state = state.copyWith(isMutating: true, clearError: true);
    try {
      await repository.checkOutBooking(payload);
      if (!mounted) return const BookingActionOutcome.success();
      state = state.copyWith(isMutating: false);
      await loadDetails();
      onBookingsAndRoomsChanged?.call();
      return const BookingActionOutcome.success();
    } catch (e) {
      final msg = extractBookingError(e);
      if (mounted) {
        state = state.copyWith(isMutating: false, errorMessage: msg);
      }
      return BookingActionOutcome.failure(msg);
    }
  }

  Future<BookingActionOutcome<void>> addPayment(
    AddBookingPaymentPayload payload,
  ) async {
    state = state.copyWith(isMutating: true, clearError: true);
    try {
      await repository.addBookingPayment(payload);
      if (!mounted) return const BookingActionOutcome.success();
      state = state.copyWith(isMutating: false);
      await loadDetails();
      onBookingsAndRoomsChanged?.call();
      return const BookingActionOutcome.success();
    } catch (e) {
      final msg = extractBookingError(e);
      if (mounted) {
        state = state.copyWith(isMutating: false, errorMessage: msg);
      }
      return BookingActionOutcome.failure(msg);
    }
  }

  Future<BookingActionOutcome<void>> cancel({String? reason}) async {
    state = state.copyWith(isMutating: true, clearError: true);
    try {
      await repository.cancelBooking(
        propertyId: propertyId,
        bookingId: bookingId,
        reason: reason,
      );
      if (!mounted) return const BookingActionOutcome.success();
      state = state.copyWith(isMutating: false);
      await loadDetails();
      onBookingsAndRoomsChanged?.call();
      return const BookingActionOutcome.success();
    } catch (e) {
      final msg = extractBookingError(e);
      if (mounted) {
        state = state.copyWith(isMutating: false, errorMessage: msg);
      }
      return BookingActionOutcome.failure(msg);
    }
  }
}
