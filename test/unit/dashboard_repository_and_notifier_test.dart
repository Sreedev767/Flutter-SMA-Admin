import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:admin_app/core/security/permissions/user_permissions_model.dart';
import 'package:admin_app/features/dashboard/application/dashboard_notifier.dart';
import 'package:admin_app/features/dashboard/domain/entities/dashboard_section_result.dart';
import 'package:admin_app/features/dashboard/domain/repositories/i_dashboard_repository.dart';
import 'package:admin_app/features/dashboard/infrastructure/datasources/dashboard_remote_data_source.dart';
import 'package:admin_app/features/dashboard/infrastructure/dtos/dashboard_dtos.dart';
import 'package:admin_app/features/dashboard/infrastructure/repositories/dashboard_repository_impl.dart';

class _MockDio extends Mock implements Dio {}

class _MockDashboardRepository extends Mock implements IDashboardRepository {}

void main() {
  group('DashboardRemoteDataSource & DashboardRepositoryImpl', () {
    late _MockDio mockDio;
    late DashboardRemoteDataSource remoteDataSource;
    late DashboardRepositoryImpl repository;

    setUp(() {
      mockDio = _MockDio();
      remoteDataSource = DashboardRemoteDataSource(dio: mockDio);
      repository = DashboardRepositoryImpl(remoteDataSource: remoteDataSource);
    });

    Response<dynamic> okResultEntity(String path, Object payload) {
      return Response<dynamic>(
        requestOptions: RequestOptions(path: path),
        statusCode: 200,
        data: [
          {'rowNo': 1, 'result': jsonEncode(payload)},
        ],
      );
    }

    test('parses all 6 live .NET Dashboard endpoints from ResultEntity envelopes', () async {
      when(
        () => mockDio.post(
          '/api/Dashboard/GetDashboardOverview',
          data: any(named: 'data'),
        ),
      ).thenAnswer(
        (_) async => okResultEntity('/api/Dashboard/GetDashboardOverview', {
          'TotalBeds': 80,
          'OccupiedBeds': 64,
          'VacantBeds': 12,
          'NoticeBeds': 4,
          'TodayRevenue': 42500.0,
          'PendingDues': 18000.0,
          'ActiveBookings': 60,
          'ActiveGuests': 64,
        }),
      );

      when(
        () => mockDio.post(
          '/api/Dashboard/GetDashboardRevenueTrends',
          data: any(named: 'data'),
        ),
      ).thenAnswer(
        (_) async => okResultEntity('/api/Dashboard/GetDashboardRevenueTrends', [
          {'Month': 'Jan', 'Revenue': 180000, 'Collected': 170000},
          {'Month': 'Feb', 'Revenue': 215000, 'Collected': 200000},
        ]),
      );

      when(
        () => mockDio.post(
          '/api/Dashboard/GetDashboardOccupancyAnalytics',
          data: any(named: 'data'),
        ),
      ).thenAnswer(
        (_) async =>
            okResultEntity('/api/Dashboard/GetDashboardOccupancyAnalytics', {
              'OverallOccupancyRate': 80.0,
              'TotalBeds': 80,
              'OccupiedBeds': 64,
              'VacantBeds': 16,
              'RoomTypeBreakdown': [
                {'RoomType': '2-Sharing', 'Total': 40, 'Occupied': 36},
                {'RoomType': '3-Sharing', 'Total': 40, 'Occupied': 28},
              ],
            }),
      );

      when(
        () => mockDio.post(
          '/api/Dashboard/GetDashboardGuestAnalytics',
          data: any(named: 'data'),
        ),
      ).thenAnswer(
        (_) async => okResultEntity('/api/Dashboard/GetDashboardGuestAnalytics', {
          'TotalGuests': 64,
          'NewGuestsThisMonth': 9,
          'ReturningGuests': 55,
          'AverageStayDays': 142,
          'NoticePeriodGuests': 4,
        }),
      );

      when(
        () => mockDio.post(
          '/api/Dashboard/GetDashboardOperations',
          data: any(named: 'data'),
        ),
      ).thenAnswer(
        (_) async => okResultEntity('/api/Dashboard/GetDashboardOperations', {
          'TodayCheckInsCount': 3,
          'TodayCheckOutsCount': 2,
          'PendingCleaningTasks': 5,
          'Activities': [
            {
              'Id': 'act-1',
              'Title': 'Arjun Check-In',
              'Subtitle': 'Room 204 · Bed B',
              'Category': 'checkin',
              'Status': 'Confirmed',
            },
          ],
          'UpcomingBookings': [
            {
              'BookingId': 901,
              'GuestName': 'Arjun Nair',
              'RoomNumber': '204',
              'BedNumber': 'B',
              'Status': 'Confirmed',
              'DueAmount': 4500.0,
            },
          ],
        }),
      );

      when(
        () => mockDio.post(
          '/api/Dashboard/GetDashboardAlerts',
          data: any(named: 'data'),
        ),
      ).thenAnswer(
        (_) async => okResultEntity('/api/Dashboard/GetDashboardAlerts', [
          {
            'Id': 'al-1',
            'Title': 'Overdue Rent',
            'Message': '3 residents overdue by 5+ days',
            'Severity': 'high',
            'Category': 'overdue_rent',
            'Count': 3,
          },
        ]),
      );

      final overview = await repository.getOverview(propertyId: 7);
      final trends = await repository.getRevenueTrends(propertyId: 7);
      final occ = await repository.getOccupancyAnalytics(propertyId: 7);
      final guests = await repository.getGuestAnalytics(propertyId: 7);
      final ops = await repository.getOperations(propertyId: 7);
      final alerts = await repository.getAlerts(propertyId: 7);

      expect(overview.isLoaded, isTrue);
      expect(overview.data!.occupiedBeds, 64);
      expect(overview.data!.computedOccupancyPercent, 80.0);
      expect(overview.data!.todayRevenue, 42500.0);

      expect(trends.isLoaded, isTrue);
      expect(trends.data!.length, 2);
      expect(trends.data!.last.revenue, 215000.0);

      expect(occ.isLoaded, isTrue);
      expect(occ.data!.roomTypeBreakdown.length, 2);
      expect(occ.data!.roomTypeBreakdown.first.label, '2-Sharing');

      expect(guests.isLoaded, isTrue);
      expect(guests.data!.newGuestsThisMonth, 9);

      expect(ops.isLoaded, isTrue);
      expect(ops.data!.upcomingBookings.first.guestName, 'Arjun Nair');

      expect(alerts.isLoaded, isTrue);
      expect(alerts.data!.first.count, 3);
    });

    test('converts HTTP 403 PREMIUM_PLAN_REQUIRED into DashboardSectionResult.restricted', () async {
      final req = RequestOptions(
        path: '/api/Dashboard/GetDashboardRevenueTrends',
      );
      when(
        () => mockDio.post(
          '/api/Dashboard/GetDashboardRevenueTrends',
          data: any(named: 'data'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: req,
          type: DioExceptionType.badResponse,
          response: Response<dynamic>(
            requestOptions: req,
            statusCode: 403,
            data: {
              'success': false,
              'errorCode': 'PREMIUM_PLAN_REQUIRED',
              'message': 'Upgrade to Premium to delegate Owner Analytics.',
              'requiredFeature': 'OWNER_ANALYTICS',
            },
          ),
        ),
      );

      final res = await repository.getRevenueTrends(propertyId: 7);

      expect(res.isRestricted, isTrue);
      expect(res.restrictionCode, 'PREMIUM_PLAN_REQUIRED');
      expect(res.requiredFeature, 'OWNER_ANALYTICS');
      expect(res.restrictionMessage, contains('Premium'));
    });
  });

  group('DashboardNotifier Live Fetch, Partial 403 & Property Switching', () {
    late _MockDashboardRepository mockRepo;
    late DashboardNotifier notifier;

    setUp(() {
      mockRepo = _MockDashboardRepository();
      notifier = DashboardNotifier(repository: mockRepo);
    });

    test('loads all 6 endpoints in parallel and preserves partial 403 restriction without failing dashboard', () async {
      when(() => mockRepo.getOverview(propertyId: 10)).thenAnswer(
        (_) async => const DashboardSectionResult.loaded(
          DashboardOverviewDto(
            totalBeds: 50,
            occupiedBeds: 40,
            vacantBeds: 8,
            noticeBeds: 2,
          ),
        ),
      );
      when(() => mockRepo.getRevenueTrends(propertyId: 10)).thenAnswer(
        (_) async => const DashboardSectionResult.restricted(
          errorCode: 'PERMISSION_DENIED',
          message: 'Staff cannot view Owner Analytics.',
          requiredFeature: 'OWNER_ANALYTICS',
        ),
      );
      when(() => mockRepo.getOccupancyAnalytics(propertyId: 10)).thenAnswer(
        (_) async => const DashboardSectionResult.restricted(
          errorCode: 'PERMISSION_DENIED',
          requiredFeature: 'OWNER_ANALYTICS',
        ),
      );
      when(() => mockRepo.getGuestAnalytics(propertyId: 10)).thenAnswer(
        (_) async => const DashboardSectionResult.restricted(
          errorCode: 'PERMISSION_DENIED',
          requiredFeature: 'OWNER_ANALYTICS',
        ),
      );
      when(() => mockRepo.getOperations(propertyId: 10)).thenAnswer(
        (_) async => const DashboardSectionResult.loaded(
          DashboardOperationsDto(todayCheckInsCount: 4, todayCheckOutsCount: 1),
        ),
      );
      when(() => mockRepo.getAlerts(propertyId: 10)).thenAnswer(
        (_) async => const DashboardSectionResult.loaded([
          DashboardAlertItemDto(
            id: '1',
            title: 'Pending KYC',
            count: 2,
            severity: 'medium',
          ),
        ]),
      );

      await notifier.loadDashboard(propertyId: 10, propertyName: 'Skyline PG');

      expect(notifier.state.isLoading, isFalse);
      expect(notifier.state.errorMessage, isNull);
      expect(notifier.state.activePropertyId, 10);
      expect(notifier.state.overview?.occupiedBeds, 40);
      expect(notifier.state.operations?.todayCheckInsCount, 4);
      expect(notifier.state.liveAlertCount, 2);
      expect(notifier.state.liveData.revenueTrends.isRestricted, isTrue);
      expect(notifier.state.liveData.isOwnerAnalyticsRestricted, isTrue);
    });

    test('switches property cleanly and refreshes all endpoints for new propertyId', () async {
      void stubProperty(int propId, int occupiedBeds) {
        when(() => mockRepo.getOverview(propertyId: propId)).thenAnswer(
          (_) async => DashboardSectionResult.loaded(
            DashboardOverviewDto(totalBeds: 100, occupiedBeds: occupiedBeds),
          ),
        );
        when(() => mockRepo.getRevenueTrends(propertyId: propId)).thenAnswer(
          (_) async => const DashboardSectionResult.loaded([
            RevenueTrendPointDto(label: 'Mar', revenue: 95000),
          ]),
        );
        when(() => mockRepo.getOccupancyAnalytics(propertyId: propId)).thenAnswer(
          (_) async => DashboardSectionResult.loaded(
            OccupancyAnalyticsDto(
              overallOccupancyRate: occupiedBeds.toDouble(),
              totalBeds: 100,
              occupiedBeds: occupiedBeds,
            ),
          ),
        );
        when(() => mockRepo.getGuestAnalytics(propertyId: propId)).thenAnswer(
          (_) async => DashboardSectionResult.loaded(
            GuestAnalyticsDto(totalGuests: occupiedBeds),
          ),
        );
        when(() => mockRepo.getOperations(propertyId: propId)).thenAnswer(
          (_) async => const DashboardSectionResult.loaded(
            DashboardOperationsDto(),
          ),
        );
        when(() => mockRepo.getAlerts(propertyId: propId)).thenAnswer(
          (_) async => const DashboardSectionResult.loaded([]),
        );
      }

      stubProperty(10, 45);
      stubProperty(22, 88);

      const ownerPerms = UserPermissionsSummary(
        userId: 1,
        role: 'Owner',
        isOwner: true,
      );

      await notifier.loadDashboard(
        propertyId: 10,
        permissions: ownerPerms,
        propertyName: 'Koramangala PG',
      );
      expect(notifier.state.activePropertyId, 10);
      expect(notifier.state.overview?.occupiedBeds, 45);

      await notifier.loadDashboard(
        propertyId: 22,
        permissions: ownerPerms,
        propertyName: 'HSR Residency',
      );
      expect(notifier.state.activePropertyId, 22);
      expect(notifier.state.propertyName, 'HSR Residency');
      expect(notifier.state.overview?.occupiedBeds, 88);

      verify(() => mockRepo.getOverview(propertyId: 10)).called(1);
      verify(() => mockRepo.getOverview(propertyId: 22)).called(1);
    });
  });
}
