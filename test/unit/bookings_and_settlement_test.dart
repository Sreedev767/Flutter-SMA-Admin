import 'dart:convert';

import 'package:admin_app/core/connectivity/connectivity_status.dart';
import 'package:admin_app/core/connectivity/i_connectivity_service.dart';
import 'package:admin_app/features/bookings/application/bookings_notifier.dart';
import 'package:admin_app/features/bookings/domain/exceptions/booking_exceptions.dart';
import 'package:admin_app/features/bookings/domain/repositories/i_bookings_repository.dart';
import 'package:admin_app/features/bookings/domain/services/deposit_settlement_calculator.dart';
import 'package:admin_app/features/bookings/infrastructure/datasources/bookings_remote_data_source.dart';
import 'package:admin_app/features/bookings/infrastructure/dtos/booking_dtos.dart';
import 'package:admin_app/features/bookings/infrastructure/repositories/bookings_repository_impl.dart';
import 'package:admin_app/features/bookings/infrastructure/services/booking_pdf_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockDio extends Mock implements Dio {}

class _MockBookingsRepository extends Mock implements IBookingsRepository {}

class _StubConnectivityService implements IConnectivityService {
  bool online;

  _StubConnectivityService({this.online = true});

  @override
  Future<ConnectivityStatus> checkStatus() async =>
      online ? ConnectivityStatus.online : ConnectivityStatus.offline;

  @override
  Future<bool> hasInternetConnection() async => online;

  @override
  Stream<ConnectivityStatus> get onConnectivityChanged => Stream.value(
    online ? ConnectivityStatus.online : ConnectivityStatus.offline,
  );

  @override
  void dispose() {}
}

void main() {
  setUpAll(() {
    registerFallbackValue(
      CreateCheckInBookingPayload(
        propertyId: 7,
        roomId: 101,
        bedId: 1,
        checkInDate: DateTime(2026, 7, 1),
        monthlyRent: 9000,
        securityDeposit: 9000,
        advancePaid: 5000,
        tenantName: 'Aarav Sharma',
        tenantPhone: '9876543210',
      ),
    );
    registerFallbackValue(
      CheckoutBookingPayload(
        propertyId: 7,
        bookingId: 501,
        checkOutDate: DateTime(2026, 8, 1),
        securityDepositHeld: 10000,
        pendingRentDues: 2000,
      ),
    );
  });

  group('DepositSettlementCalculator', () {
    test('computes net refund to tenant when deposit exceeds deductions', () {
      final summary = DepositSettlementCalculator.calculate(
        securityDepositHeld: 10000,
        pendingRentDues: 2000,
        electricityExtraCharges: 500,
        damagesDeductions: 1000,
      );

      expect(summary.totalDeductions, 3500);
      expect(summary.netAmount, 6500);
      expect(summary.isRefundToTenant, isTrue);
      expect(summary.refundableAmount, 6500);
      expect(summary.payableByTenantAmount, 0);
    });

    test('computes zero balance cleanly when deposit equals deductions', () {
      final summary = DepositSettlementCalculator.calculate(
        securityDepositHeld: 5000,
        pendingRentDues: 3500,
        electricityExtraCharges: 1000,
        damagesDeductions: 500,
      );

      expect(summary.totalDeductions, 5000);
      expect(summary.netAmount, 0);
      expect(summary.isRefundToTenant, isTrue);
      expect(summary.refundableAmount, 0);
      expect(summary.payableByTenantAmount, 0);
    });

    test('computes balance payable by tenant when deductions exceed deposit', () {
      final summary = DepositSettlementCalculator.calculate(
        securityDepositHeld: 5000,
        pendingRentDues: 4000,
        electricityExtraCharges: 1500,
        damagesDeductions: 2000,
      );

      expect(summary.totalDeductions, 7500);
      expect(summary.netAmount, -2500);
      expect(summary.isRefundToTenant, isFalse);
      expect(summary.refundableAmount, 0);
      expect(summary.payableByTenantAmount, 2500);
    });

    test('clamps negative and NaN values safely to zero', () {
      final summary = DepositSettlementCalculator.calculate(
        securityDepositHeld: 8000,
        pendingRentDues: -500,
        electricityExtraCharges: double.nan,
        damagesDeductions: -200,
      );

      expect(summary.totalDeductions, 0);
      expect(summary.refundableAmount, 8000);
    });
  });

  group('AadhaarPrivacyHelper & KYC file validation', () {
    test('validates 12-digit Aadhaar and masks strictly as XXXX-XXXX-1234', () {
      expect(AadhaarPrivacyHelper.isValidAadhaar('2345 6789 1234'), isTrue);
      expect(AadhaarPrivacyHelper.isValidAadhaar('23456789123'), isFalse);
      expect(AadhaarPrivacyHelper.mask('234567891234'), 'XXXX-XXXX-1234');
      expect(AadhaarPrivacyHelper.mask('XXXX-XXXX-9876'), 'XXXX-XXXX-9876');
    });

    test('enforces 5 MB limit and JPEG/PNG/WebP/PDF MIME types for KYC', () {
      expect(
        validateKycDocumentFile(
          fileName: 'aadhaar.pdf',
          byteLength: 1024 * 500,
        ).isValid,
        isTrue,
      );
      expect(
        validateKycDocumentFile(
          fileName: 'id_front.webp',
          byteLength: 200000,
        ).isValid,
        isTrue,
      );
      expect(
        validateKycDocumentFile(
          fileName: 'huge.jpg',
          byteLength: kMaxKycDocumentBytes + 1,
        ).isValid,
        isFalse,
      );
      expect(
        validateKycDocumentFile(
          fileName: 'archive.zip',
          byteLength: 4096,
        ).isValid,
        isFalse,
      );
    });
  });

  group('BookingsRemoteDataSource & BookingsRepositoryImpl', () {
    late _MockDio dio;
    late BookingsRemoteDataSource dataSource;
    late _StubConnectivityService connectivity;
    late BookingsRepositoryImpl repository;

    setUp(() {
      dio = _MockDio();
      dataSource = BookingsRemoteDataSource(dio: dio);
      connectivity = _StubConnectivityService(online: true);
      repository = BookingsRepositoryImpl(
        remoteDataSource: dataSource,
        connectivityService: connectivity,
      );
    });

    test('parses ListBookings ResultEntity and masks raw Aadhaar PII', () async {
      final innerJson = jsonEncode([
        {
          'bookingId': 501,
          'propertyId': 7,
          'roomId': 101,
          'roomNumber': '101',
          'bedId': 1,
          'bedNumber': '101-A',
          'tenantName': 'Aarav Sharma',
          'contactPhone': '9876543210',
          'aadhaarNumber': '234567891234',
          'bookingStatus': 'CheckedIn',
          'monthlyRent': 9500,
          'securityDeposit': 10000,
          'pendingDues': 1500,
        },
      ]);

      when(
        () => dio.post('/api/Booking/ListBookings', data: any(named: 'data')),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/api/Booking/ListBookings'),
          statusCode: 200,
          data: [
            {'rowNo': 1, 'result': innerJson},
          ],
        ),
      );

      final list = await repository.listBookings(propertyId: 7);
      expect(list, hasLength(1));
      expect(list.first.tenantName, 'Aarav Sharma');
      expect(list.first.status, BookingStatus.active);
      expect(list.first.maskedAadhaar, 'XXXX-XXXX-1234');
    });

    test(
      'translates HTTP 409 BED_ALREADY_OCCUPIED into BedAlreadyOccupiedException',
      () async {
        final req = RequestOptions(path: '/api/Booking/InsertBooking');
        when(
          () => dio.post('/api/Booking/InsertBooking', data: any(named: 'data')),
        ).thenThrow(
          DioException(
            requestOptions: req,
            response: Response(
              requestOptions: req,
              statusCode: 409,
              data: {
                'success': false,
                'errorCode': 'BED_ALREADY_OCCUPIED',
                'message': 'Bed 101-A was just booked by another user.',
              },
            ),
            type: DioExceptionType.badResponse,
          ),
        );

        await expectLater(
          () => repository.createBookingAndCheckIn(
            CreateCheckInBookingPayload(
              propertyId: 7,
              roomId: 101,
              bedId: 1,
              checkInDate: DateTime(2026, 7, 1),
              monthlyRent: 9500,
              securityDeposit: 10000,
              advancePaid: 5000,
              tenantName: 'Aarav Sharma',
              tenantPhone: '9876543210',
            ),
          ),
          throwsA(
            isA<BedAlreadyOccupiedException>().having(
              (e) => e.message,
              'message',
              contains('Bed 101-A'),
            ),
          ),
        );
      },
    );

    test(
      'translates HTTP 403 KYC_ACCESS_DENIED on SignedKycUrl into KycAccessRestrictedException',
      () async {
        final req = RequestOptions(path: '/api/Media/SignedKycUrl');
        when(
          () => dio.get(
            '/api/Media/SignedKycUrl',
            queryParameters: any(named: 'queryParameters'),
          ),
        ).thenThrow(
          DioException(
            requestOptions: req,
            response: Response(
              requestOptions: req,
              statusCode: 403,
              data: {
                'success': false,
                'errorCode': 'KYC_ACCESS_DENIED',
                'message': 'Accountant role cannot view private KYC documents.',
              },
            ),
            type: DioExceptionType.badResponse,
          ),
        );

        await expectLater(
          () => repository.getSignedKycUrl(
            publicId: 'kyc/tenant_501',
            propertyId: 7,
          ),
          throwsA(
            isA<KycAccessRestrictedException>().having(
              (e) => e.errorCode,
              'errorCode',
              'KYC_ACCESS_DENIED',
            ),
          ),
        );
      },
    );

    test(
      'blocks Check-In and Check-Out when offline (never queues ACID mutations)',
      () async {
        connectivity.online = false;

        await expectLater(
          () => repository.createBookingAndCheckIn(
            CreateCheckInBookingPayload(
              propertyId: 7,
              roomId: 101,
              bedId: 1,
              checkInDate: DateTime(2026, 7, 1),
              monthlyRent: 9500,
              securityDeposit: 10000,
              advancePaid: 5000,
              tenantName: 'Aarav Sharma',
              tenantPhone: '9876543210',
            ),
          ),
          throwsA(isA<OfflineOperationBlockedException>()),
        );

        await expectLater(
          () => repository.checkOutBooking(
            CheckoutBookingPayload(
              propertyId: 7,
              bookingId: 501,
              checkOutDate: DateTime(2026, 8, 1),
              securityDepositHeld: 10000,
              pendingRentDues: 0,
            ),
          ),
          throwsA(isA<OfflineOperationBlockedException>()),
        );

        verifyNever(() => dio.post(any(), data: any(named: 'data')));
      },
    );
  });

  group('BookingsNotifier & Branded PDF Generation', () {
    test(
      'sets conflictAlertMessage and refreshes rooms immediately on 409 BedAlreadyOccupiedException',
      () async {
        final repo = _MockBookingsRepository();
        int? refreshedRoomsPropertyId;

        when(() => repo.createBookingAndCheckIn(any())).thenThrow(
          const BedAlreadyOccupiedException('Bed 101-A is already occupied.'),
        );

        final notifier = BookingsNotifier(
          repository: repo,
          onRoomsRefreshNeeded: (propId) => refreshedRoomsPropertyId = propId,
        );

        final outcome = await notifier.createAndCheckIn(
          CreateCheckInBookingPayload(
            propertyId: 7,
            roomId: 101,
            bedId: 1,
            checkInDate: DateTime(2026, 7, 1),
            monthlyRent: 9500,
            securityDeposit: 10000,
            advancePaid: 5000,
            tenantName: 'Aarav Sharma',
            tenantPhone: '9876543210',
          ),
        );

        expect(outcome.isSuccess, isFalse);
        expect(outcome.isBedConflict, isTrue);
        expect(notifier.state.conflictAlertMessage, contains('Bed 101-A'));
        expect(refreshedRoomsPropertyId, 7);
      },
    );

    test(
      'generates valid branded PDF bytes for check-in, invoice, and settlement',
      () async {
        const booking = BookingItemDto(
          bookingId: 501,
          propertyId: 7,
          roomNumber: '101',
          bedNumber: '101-A',
          tenantName: 'Aarav Sharma',
          tenantPhone: '9876543210',
          maskedAadhaar: 'XXXX-XXXX-1234',
          checkInDate: '2026-07-01',
          monthlyRent: 9500,
          securityDeposit: 10000,
          advancePaid: 5000,
          pendingDues: 1500,
          status: BookingStatus.active,
        );

        final checkInPdf = await BookingPdfService.buildCheckInReceiptPdf(
          propertyName: 'DormIn Koramangala',
          bookingId: 501,
          tenantName: booking.tenantName,
          tenantPhone: booking.tenantPhone,
          roomNumber: booking.roomNumber,
          bedNumber: booking.bedNumber,
          checkInDate: DateTime(2026, 7, 1),
          monthlyRent: booking.monthlyRent,
          securityDeposit: booking.securityDeposit,
          advancePaid: booking.advancePaid,
          maskedAadhaar: '234567891234',
        );
        expect(String.fromCharCodes(checkInPdf.take(5)), '%PDF-');

        final invoicePdf = await BookingPdfService.buildBookingInvoicePdf(
          propertyName: 'DormIn Koramangala',
          booking: booking,
          bill: const BookingFullBillDto(
            bookingId: 501,
            invoiceNumber: 'INV-501',
            totalAmount: 19500,
            paidAmount: 18000,
            balanceDue: 1500,
          ),
        );
        expect(String.fromCharCodes(invoicePdf.take(5)), '%PDF-');

        final settlementPdf =
            await BookingPdfService.buildCheckoutSettlementPdf(
              propertyName: 'DormIn Koramangala',
              booking: booking,
              checkoutPayload: CheckoutBookingPayload(
                propertyId: 7,
                bookingId: 501,
                checkOutDate: DateTime(2026, 8, 1),
                securityDepositHeld: 10000,
                pendingRentDues: 1500,
                electricityExtraCharges: 500,
                damagesDeductions: 1000,
              ),
            );
        expect(String.fromCharCodes(settlementPdf.take(5)), '%PDF-');
      },
    );
  });
}
