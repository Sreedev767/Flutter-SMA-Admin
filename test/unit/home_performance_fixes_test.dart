import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:admin_app/core/connectivity/connectivity_notifier.dart';
import 'package:admin_app/core/connectivity/connectivity_status.dart';
import 'package:admin_app/core/connectivity/i_connectivity_service.dart';
import 'package:admin_app/core/security/permissions/permissions_provider.dart';
import 'package:admin_app/core/theme/app_theme.dart';
import 'package:admin_app/features/authentication/application/auth_notifier.dart';
import 'package:admin_app/features/authentication/application/auth_state.dart';
import 'package:admin_app/features/authentication/domain/entities/user_model.dart';
import 'package:admin_app/features/dashboard/infrastructure/dtos/dashboard_dtos.dart';
import 'package:admin_app/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:admin_app/features/rooms/application/rooms_notifier.dart';

class _OnlineConnectivityService implements IConnectivityService {
  @override
  Stream<ConnectivityStatus> get onConnectivityChanged => const Stream.empty();
  @override
  Future<bool> hasInternetConnection() async => true;
  @override
  Future<ConnectivityStatus> checkStatus() async => ConnectivityStatus.online;
  @override
  void dispose() {}
}

class _StubAuthNotifier extends StateNotifier<AuthState>
    implements AuthNotifier {
  _StubAuthNotifier(super.state);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FixedActivePropertyIdNotifier extends ActivePropertyIdNotifier {
  _FixedActivePropertyIdNotifier(int id) : super() {
    state = id;
  }
}

class _RecordingHttpAdapter implements HttpClientAdapter {
  final List<String> calls = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls.add('${options.method} ${options.path}');

    final Object body = switch (options.path) {
      '/api/Auth/me/permissions' => {
        'userId': 10,
        'role': 'Admin',
        'isOwner': true,
        'accessibleProperties': [
          {
            'propertyId': 7,
            'propertyName': 'Greenview Boys Hostel',
            'propertyType': 'Hostel',
            'city': 'Kochi',
            'isDefault': true,
          },
          {
            'propertyId': 8,
            'propertyName': 'Skyline PG',
            'propertyType': 'PG',
            'city': 'Bengaluru',
            'isDefault': false,
          },
        ],
        'menuPermissions': [
          {'menuKey': 'booking', 'canView': true, 'canCreate': true},
          {'menuKey': 'assets.rooms', 'canView': true},
          {'menuKey': 'assets.payments', 'canView': true},
          {'menuKey': 'assets.occupants', 'canView': true},
        ],
      },
      '/api/Dashboard/GetDashboardOverview' => [
        {
          'result': jsonEncode([
            {
              'totalBeds': 48,
              'occupiedBeds': 42,
              'totalRooms': 16,
              'totalFloors': 3,
              'monthlyRevenue': 342000,
              'totalExpenses': 64000,
            },
          ]),
        },
      ],
      '/api/Dashboard/GetDashboardOperations' => [
        {
          'result': jsonEncode([
            {'todayCheckInsCount': 2, 'todayCheckOutsCount': 1},
          ]),
        },
      ],
      '/api/Dashboard/GetDashboardAlerts' => [
        {'result': '[]'},
      ],
      '/api/Dashboard/GetDashboardRevenueTrends' => [
        {
          'result': jsonEncode([
            {'label': 'Nov', 'revenue': 310000},
            {'label': 'Dec', 'revenue': 342000},
          ]),
        },
      ],
      '/api/Dashboard/GetDashboardOccupancyAnalytics' => [
        {
          'result': jsonEncode([
            {'overallOccupancyRate': 87.5, 'occupiedBeds': 42, 'vacantBeds': 6},
          ]),
        },
      ],
      '/api/Dashboard/GetDashboardGuestAnalytics' => [
        {
          'result': jsonEncode([
            {'totalGuests': 42, 'newGuestsThisMonth': 4},
          ]),
        },
      ],
      _ => [
        {'result': '[]'},
      ],
    };

    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json; charset=utf-8'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const _ownerUser = UserModel(
  userId: 10,
  fullName: 'Arjun Menon',
  email: 'arjun@dormin.app',
  role: 'Admin',
  propertyId: 7,
  propertyType: 'Hostel',
  isAdmin: true,
  isStaff: false,
  isSuperAdmin: false,
  isSuperSuperAdmin: false,
  subscriptionStatus: true,
  subscriptionExpiry: false,
);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('P0-1 — Home Boot & Property Switch HTTP Discipline', () {
    test('DashboardOverviewDto.fromApiMap parses totalFloors safely', () {
      final dto = DashboardOverviewDto.fromApiMap({
        'totalRooms': 16,
        'totalFloors': 3,
      });
      expect(dto.totalRooms, 16);
      expect(dto.totalFloors, 3);

      final missing = DashboardOverviewDto.fromApiMap({'totalRooms': 16});
      expect(missing.totalFloors, 0);
    });

    testWidgets(
      'Home cold boot and property switch NEVER instantiate RoomsNotifier and fire only 7 calls each (1 permissions + 6 dashboard)',
      (tester) async {
        final adapter = _RecordingHttpAdapter();
        final dio = Dio(BaseOptions(baseUrl: 'https://test.local'))
          ..httpClientAdapter = adapter;
        var roomsNotifierInstantiated = false;
        late WidgetRef capturedRef;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              connectivityServiceProvider.overrideWithValue(
                _OnlineConnectivityService(),
              ),
              dioProvider.overrideWithValue(dio),
              activePropertyIdProvider.overrideWith(
                (_) => _FixedActivePropertyIdNotifier(7),
              ),
              authNotifierProvider.overrideWith(
                (_) => _StubAuthNotifier(
                  AuthState.authenticated(user: _ownerUser, accessToken: 'tok'),
                ),
              ),
              roomsNotifierProvider.overrideWith((_) {
                roomsNotifierInstantiated = true;
                throw StateError('Home must NEVER instantiate RoomsNotifier!');
              }),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme(),
              home: Consumer(
                builder: (context, ref, _) {
                  capturedRef = ref;
                  return const DashboardPage();
                },
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(roomsNotifierInstantiated, isFalse);
        expect(adapter.calls.length, 7);
        expect(
          adapter.calls.where(
            (c) =>
                c.contains('/Room/') ||
                c.contains('/Bed/') ||
                c.contains('/AdminConfig/'),
          ),
          isEmpty,
        );
        expect(
          adapter.calls.where((c) => c.contains('/api/Auth/me/permissions')),
          hasLength(1),
        );
        expect(
          adapter.calls.where((c) => c.contains('/api/Dashboard/')),
          hasLength(6),
        );
        // Floor count comes cleanly from DashboardOverviewDto.totalFloors
        expect(find.text('Hostel · 3F'), findsOneWidget);

        // Property switch: also strictly 7 calls (1 permissions + 6 dashboard), zero rooms calls.
        adapter.calls.clear();
        await capturedRef
            .read(activePropertyIdProvider.notifier)
            .selectProperty(8);
        await tester.pumpAndSettle();

        expect(roomsNotifierInstantiated, isFalse);
        expect(adapter.calls.length, 7);
        expect(
          adapter.calls.where(
            (c) =>
                c.contains('/Room/') ||
                c.contains('/Bed/') ||
                c.contains('/AdminConfig/'),
          ),
          isEmpty,
        );
        expect(
          adapter.calls.where((c) => c.contains('/api/Auth/me/permissions')),
          hasLength(1),
        );
        expect(
          adapter.calls.where((c) => c.contains('/api/Dashboard/')),
          hasLength(6),
        );
      },
    );
  });
}
