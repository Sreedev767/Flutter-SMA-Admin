import 'dart:async';

import 'package:admin_app/core/adaptive/domain/entities/adaptive_enums.dart';
import 'package:admin_app/core/adaptive/domain/entities/property_feature_config.dart';
import 'package:admin_app/core/connectivity/connectivity_notifier.dart';
import 'package:admin_app/core/connectivity/connectivity_status.dart';
import 'package:admin_app/core/connectivity/i_connectivity_service.dart';
import 'package:admin_app/core/network/request_queue/prioritized_offline_request_queue.dart';
import 'package:admin_app/core/security/permissions/permissions_provider.dart';
import 'package:admin_app/core/security/permissions/user_permissions_model.dart';
import 'package:admin_app/core/security/subscription/property_subscription_model.dart';
import 'package:admin_app/core/security/subscription/property_subscription_provider.dart';
import 'package:admin_app/core/security/subscription/subscription_quota_card.dart';
import 'package:admin_app/core/theme/app_theme.dart';
import 'package:admin_app/features/account/application/account_notifier.dart';
import 'package:admin_app/features/account/application/account_state.dart';
import 'package:admin_app/features/account/domain/entities/account_info.dart';
import 'package:admin_app/features/account/domain/repositories/i_account_repository.dart';
import 'package:admin_app/features/account/presentation/pages/account_page.dart';
import 'package:admin_app/features/authentication/application/auth_notifier.dart';
import 'package:admin_app/features/authentication/application/auth_state.dart';
import 'package:admin_app/features/authentication/domain/entities/user_model.dart';
import 'package:admin_app/features/bookings/presentation/pages/bookings_page.dart';
import 'package:admin_app/features/bookings/presentation/widgets/bookings_segment_bar.dart';
import 'package:admin_app/features/dashboard/domain/entities/plan_entitlement_model.dart';
import 'package:admin_app/features/dashboard/presentation/widgets/priority/property_setup_sheet.dart';
import 'package:admin_app/features/properties/application/properties_notifier.dart';
import 'package:admin_app/features/properties/domain/repositories/i_properties_repository.dart';
import 'package:admin_app/features/properties/infrastructure/dtos/property_dtos.dart';
import 'package:admin_app/features/properties/presentation/pages/properties_page.dart';
import 'package:admin_app/features/report/application/providers/report_providers.dart';
import 'package:admin_app/features/residents/application/residents_notifier.dart';
import 'package:admin_app/features/residents/domain/repositories/i_residents_repository.dart';
import 'package:admin_app/features/residents/infrastructure/dtos/resident_dtos.dart';
import 'package:admin_app/features/residents/presentation/pages/residents_hub_page.dart';
import 'package:admin_app/features/rooms/application/rooms_notifier.dart';
import 'package:admin_app/features/rooms/domain/repositories/i_rooms_repository.dart';
import 'package:admin_app/features/rooms/infrastructure/dtos/room_bed_dtos.dart';
import 'package:admin_app/features/rooms/presentation/pages/manage_rooms_beds_page.dart';
import 'package:admin_app/features/rooms/presentation/pages/room_details_page.dart';
import 'package:admin_app/features/rooms/presentation/pages/visual_bed_map_page.dart';
import 'package:admin_app/features/staff/application/notifiers/staff_permissions_notifier.dart';
import 'package:admin_app/features/staff/application/providers/staff_providers.dart';
import 'package:admin_app/features/staff/domain/entities/cleaning_task.dart';
import 'package:admin_app/features/staff/domain/entities/staff_attendance.dart';
import 'package:admin_app/features/staff/domain/entities/staff_member.dart';
import 'package:admin_app/features/staff/domain/entities/staff_permission.dart';
import 'package:admin_app/features/staff/domain/repositories/i_staff_repository.dart';
import 'package:admin_app/features/staff/infrastructure/datasources/staff_remote_data_source.dart';
import 'package:admin_app/features/staff/infrastructure/repositories/staff_repository_impl.dart';
import 'package:admin_app/features/staff/presentation/pages/staff_attendance_page.dart';
import 'package:admin_app/features/staff/presentation/pages/staff_permissions_page.dart';
import 'package:admin_app/features/staff/presentation/pages/staff_tasks_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRoomsRepository extends Mock implements IRoomsRepository {}

class _MockPropertiesRepository extends Mock implements IPropertiesRepository {}

class _MockResidentsRepository extends Mock implements IResidentsRepository {}

class _MockStaffRepository extends Mock implements IStaffRepository {}

class _MockStaffRemoteDataSource extends Mock
    implements IStaffRemoteDataSource {}

class _MockAccountRepository extends Mock implements IAccountRepository {}

class _FixedConnectivityService implements IConnectivityService {
  final ConnectivityStatus status;
  _FixedConnectivityService(this.status);

  @override
  Future<ConnectivityStatus> checkStatus() async => status;

  @override
  Future<bool> hasInternetConnection() async =>
      status == ConnectivityStatus.online;

  @override
  Stream<ConnectivityStatus> get onConnectivityChanged =>
      Stream<ConnectivityStatus>.value(status);

  @override
  void dispose() {}
}

class _FixedActivePropertyIdNotifier extends ActivePropertyIdNotifier {
  _FixedActivePropertyIdNotifier(int initialId) : super() {
    state = initialId;
  }
}

class _FakeAuthNotifier extends StateNotifier<AuthState>
    implements AuthNotifier {
  _FakeAuthNotifier(super.initial);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAccountNotifier extends AccountNotifier {
  _FakeAccountNotifier(AccountInfo info)
    : super(_MockAccountRepository(), authenticatedUserId: info.userId) {
    state = AccountState(
      status: AccountStatus.success,
      accountInfo: info,
    );
  }

  @override
  Future<void> fetchAccountInfo(int userId) async {}
}

class _RecordingOfflineQueue implements IPrioritizedOfflineRequestQueue {
  final List<QueuedRequest> enqueued = [];

  @override
  Future<void> enqueue(QueuedRequest request) async {
    enqueued.add(request);
  }

  @override
  Future<List<QueuedRequest>> getQueuedRequests() async =>
      List.unmodifiable(enqueued);

  @override
  Future<void> removeRequest(String id) async {
    enqueued.removeWhere((e) => e.id == id);
  }

  @override
  Future<void> clearQueue() async => enqueued.clear();

  @override
  Future<void> replayQueue(
    Future<bool> Function(QueuedRequest request) executor,
  ) async {
    for (final req in List<QueuedRequest>.from(enqueued)) {
      if (await executor(req)) {
        enqueued.removeWhere((e) => e.id == req.id);
      }
    }
  }
}

AccountInfo _testAccountInfo({
  required int userId,
  required String fullName,
  required String email,
  required String role,
  required bool isAdmin,
  required bool isStaff,
}) => AccountInfo(
  userId: userId,
  username: email.split('@').first,
  role: role,
  fullName: fullName,
  email: email,
  propertyId: 7,
  isAdmin: isAdmin,
  isStaff: isStaff,
  isSuperAdmin: false,
  isActive: true,
  propertyName: 'DormIn Koramangala',
  address: '100 Feet Road',
  city: 'Bengaluru',
);

void main() {
  const ownerUser = UserModel(
    userId: 1,
    fullName: 'Owner Alice',
    email: 'owner@dormin.app',
    role: 'Owner',
    propertyType: 'Hostel',
    propertyId: 7,
    isAdmin: true,
    isStaff: false,
    isSuperSuperAdmin: false,
    isSuperAdmin: false,
    subscriptionStatus: true,
    subscriptionExpiry: false,
  );

  const managerUser = UserModel(
    userId: 2,
    fullName: 'Manager Bob',
    email: 'manager@dormin.app',
    role: 'Manager',
    propertyType: 'Hostel',
    propertyId: 7,
    isAdmin: false,
    isStaff: true,
    isSuperSuperAdmin: false,
    isSuperAdmin: false,
    subscriptionStatus: true,
    subscriptionExpiry: false,
  );

  const housekeepingUser = UserModel(
    userId: 3,
    fullName: 'Cleaner Cara',
    email: 'cleaner@dormin.app',
    role: 'HouseKeeping',
    propertyType: 'Hostel',
    propertyId: 7,
    isAdmin: false,
    isStaff: true,
    isSuperSuperAdmin: false,
    isSuperAdmin: false,
    subscriptionStatus: true,
    subscriptionExpiry: false,
  );

  const ownerPerms = UserPermissionsSummary(
    userId: 1,
    role: 'Owner',
    isOwner: true,
    accessibleProperties: [
      AccessiblePropertyItem(
        propertyId: 7,
        propertyName: 'DormIn Koramangala',
        propertyType: 'Hostel',
        isDefault: true,
      ),
    ],
  );

  const managerPerms = UserPermissionsSummary(
    userId: 2,
    role: 'Manager',
    isOwner: false,
    accessibleProperties: [
      AccessiblePropertyItem(
        propertyId: 7,
        propertyName: 'DormIn Koramangala',
        propertyType: 'Hostel',
        isDefault: true,
      ),
    ],
    menuPermissions: [
      MenuPermissionItem(
        menuKey: 'assets.rooms',
        canView: true,
        canCreate: true,
        canEdit: true,
      ),
      MenuPermissionItem(
        menuKey: 'assets.staffs',
        canView: true,
        canCreate: true,
        canEdit: true,
      ),
      MenuPermissionItem(
        menuKey: 'booking',
        canView: true,
        canCreate: true,
        canEdit: true,
      ),
      MenuPermissionItem(
        menuKey: 'assets.occupants',
        canView: true,
        canCreate: true,
        canEdit: true,
      ),
      MenuPermissionItem(
        menuKey: 'assets.payments',
        canView: true,
        canCreate: true,
      ),
    ],
  );

  const housekeepingPerms = UserPermissionsSummary(
    userId: 3,
    role: 'HouseKeeping',
    isOwner: false,
    accessibleProperties: [
      AccessiblePropertyItem(
        propertyId: 7,
        propertyName: 'DormIn Koramangala',
        propertyType: 'Hostel',
        isDefault: true,
      ),
    ],
    menuPermissions: [
      MenuPermissionItem(menuKey: 'assets.rooms', canView: true),
    ],
  );

  const sampleBundle = RoomsBoardBundle(
    lookups: RoomMasterLookupsDto(
      floors: [
        FloorDto(floorId: 1, floorName: '1st Floor', floorNumber: 1),
      ],
      roomTypes: [
        RoomTypeDto(
          roomTypeId: 2,
          roomTypeName: '2-Sharing AC',
          capacity: 2,
          defaultRent: 9500,
          isAc: true,
        ),
      ],
      bedTypes: [
        BedTypeDto(bedTypeId: 3, bedTypeName: 'Single Cot'),
      ],
    ),
    rooms: [
      RoomItemDto(
        roomId: 101,
        propertyId: 7,
        roomNumber: '101',
        floorId: 1,
        floorName: '1st Floor',
        roomTypeName: '2-Sharing AC',
        isAc: true,
        monthlyRent: 9500,
        capacity: 2,
        beds: [
          BedItemDto(
            bedId: 1,
            roomId: 101,
            propertyId: 7,
            bedNumber: '101-A',
            bedTypeName: 'Single Cot',
            monthlyRent: 9500,
            status: BedStatus.vacant,
          ),
          BedItemDto(
            bedId: 2,
            roomId: 101,
            propertyId: 7,
            bedNumber: '101-B',
            bedTypeName: 'Single Cot',
            monthlyRent: 9500,
            status: BedStatus.occupied,
            occupantName: 'Aarav Sharma',
            rentStatus: 'Paid',
          ),
        ],
      ),
    ],
  );

  const fullQuotaSnapshot = PropertySubscriptionSnapshot(
    propertyId: 7,
    propertyName: 'DormIn Koramangala',
    planId: 1,
    planName: 'Starter Plan',
    planTier: 'BASIC',
    subscriptionStatus: 'Active',
    expiryStatus: 'Active',
    hasActiveSubscription: true,
    maxRooms: 1,
    maxBeds: 2,
    isVerifiedFromServer: true,
    allPlans: [
      SubscriptionPlanOption(
        planId: 1,
        planName: 'Starter Plan',
        planTier: 'BASIC',
        monthlyCost: 499,
        maxRooms: 1,
        maxBeds: 2,
      ),
      SubscriptionPlanOption(
        planId: 2,
        planName: 'Growth Plan',
        planTier: 'MID',
        monthlyCost: 1499,
        maxRooms: 20,
        maxBeds: 60,
      ),
    ],
  );

  group('Group 2C — Board vs Manage Rooms & Beds Split + BUG-24', () {
    testWidgets(
      'ManageRoomsBedsPage has complete management parity: quota banner, plan upgrade on full room/bed limit, Floors & Setup (with Phase 0.5 lock), + Bed, and Edit/Archive Bed',
      (tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final repo = _MockRoomsRepository();
        when(
          () => repo.loadRoomsBoard(propertyId: 7),
        ).thenAnswer((_) async => sampleBundle);

        final notifier = RoomsNotifier(repository: repo);
        await notifier.loadBoard(propertyId: 7);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              connectivityServiceProvider.overrideWithValue(
                _FixedConnectivityService(ConnectivityStatus.online),
              ),
              activePropertyIdProvider.overrideWith(
                (_) => _FixedActivePropertyIdNotifier(7),
              ),
              permissionsProvider.overrideWith((_) async => ownerPerms),
              propertySubscriptionProvider.overrideWith(
                (_) async => fullQuotaSnapshot,
              ),
              roomsRepositoryProvider.overrideWithValue(repo),
              roomsNotifierProvider.overrideWith((_) => notifier),
            ],
            child: const MaterialApp(home: ManageRoomsBedsPage(propertyId: 7)),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('manage_rooms_beds_page')), findsOneWidget);
        expect(find.text('Manage Rooms & Beds'), findsOneWidget);
        expect(
          find.byKey(const Key('manage_rooms_quota_banner')),
          findsOneWidget,
        );
        expect(find.byType(SubscriptionQuotaBanner), findsOneWidget);
        expect(
          find.byKey(const Key('manage_rooms_setup_button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('manage_rooms_add_room_button')),
          findsOneWidget,
        );
        expect(find.text('Bed'), findsOneWidget); // + Bed tile in RoomFloorCard

        // 1. Tapping + Add Room when room quota is full opens Plan Comparison sheet
        await tester.tap(find.byKey(const Key('manage_rooms_add_room_button')));
        await tester.pumpAndSettle();
        expect(find.text('Growth Plan'), findsOneWidget);
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        // 2. Tapping Floors & Setup when rooms exist opens PropertySetupHubSheet with Phase 0.5 lock banner
        await tester.tap(find.byKey(const Key('manage_rooms_setup_button')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('setup_sheet_floors_locked_banner')),
          findsOneWidget,
        );
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        // 3. Tapping a bed in ManageRoomsBedsPage exposes Edit Bed & Archive Bed
        await tester.tap(find.text('101-A'));
        await tester.pumpAndSettle();
        expect(find.text('Edit Bed'), findsOneWidget);
        expect(find.text('Archive Bed'), findsOneWidget);
      },
    );

    testWidgets(
      'VisualBedMapPage (Board) shows ZERO quota banner / plan UI / + Add Room / + Bed / Edit / Archive even when quota is full, and gates Manage rooms link to Owner only',
      (tester) async {
        final repo = _MockRoomsRepository();
        when(
          () => repo.loadRoomsBoard(propertyId: 7),
        ).thenAnswer((_) async => sampleBundle);

        final ownerNotifier = RoomsNotifier(repository: repo);
        await ownerNotifier.loadBoard(propertyId: 7);

        // 1. Owner on Board (with FULL quota)
        await tester.pumpWidget(
          ProviderScope(
            key: const Key('board_owner_scope'),
            overrides: [
              connectivityServiceProvider.overrideWithValue(
                _FixedConnectivityService(ConnectivityStatus.online),
              ),
              activePropertyIdProvider.overrideWith(
                (_) => _FixedActivePropertyIdNotifier(7),
              ),
              authNotifierProvider.overrideWith(
                (_) => _FakeAuthNotifier(
                  AuthState.authenticated(
                    user: ownerUser,
                    accessToken: 'tok',
                  ),
                ),
              ),
              permissionsProvider.overrideWith((_) async => ownerPerms),
              propertySubscriptionProvider.overrideWith(
                (_) async => fullQuotaSnapshot,
              ),
              roomsRepositoryProvider.overrideWithValue(repo),
              roomsNotifierProvider.overrideWith((_) => ownerNotifier),
            ],
            child: const MaterialApp(
              home: VisualBedMapPage(showSegmentBar: true),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('live_occupancy_board_page')), findsOneWidget);
        expect(find.byKey(const Key('bookings_segment_bar')), findsOneWidget);
        expect(find.byKey(const Key('bookings_segment_board')), findsOneWidget);
        expect(find.byKey(const Key('bookings_segment_list')), findsOneWidget);
        expect(
          find.byKey(const Key('bookings_segment_residents')),
          findsOneWidget,
        );
        expect(find.byKey(const Key('board_manage_rooms_link')), findsOneWidget);

        // Strictly zero plan/quota/add-room/add-bed UI on Board
        expect(find.byType(SubscriptionQuotaBanner), findsNothing);
        expect(find.text('Starter Plan'), findsNothing);
        expect(find.text('Growth Plan'), findsNothing);
        expect(find.text('Add Room'), findsNothing);
        expect(find.text('Bed'), findsNothing);

        // 2. Non-owner Manager on Board -> "Manage rooms" link is HIDDEN
        final managerNotifier = RoomsNotifier(repository: repo);
        await managerNotifier.loadBoard(propertyId: 7);

        await tester.pumpWidget(
          ProviderScope(
            key: const Key('board_manager_scope'),
            overrides: [
              connectivityServiceProvider.overrideWithValue(
                _FixedConnectivityService(ConnectivityStatus.online),
              ),
              activePropertyIdProvider.overrideWith(
                (_) => _FixedActivePropertyIdNotifier(7),
              ),
              authNotifierProvider.overrideWith(
                (_) => _FakeAuthNotifier(
                  AuthState.authenticated(
                    user: managerUser,
                    accessToken: 'tok',
                  ),
                ),
              ),
              permissionsProvider.overrideWith((_) async => managerPerms),
              propertySubscriptionProvider.overrideWith(
                (_) async => fullQuotaSnapshot,
              ),
              roomsRepositoryProvider.overrideWithValue(repo),
              roomsNotifierProvider.overrideWith((_) => managerNotifier),
            ],
            child: const MaterialApp(
              home: VisualBedMapPage(showSegmentBar: true),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('board_manage_rooms_link')), findsNothing);
        expect(find.byType(SubscriptionQuotaBanner), findsNothing);
      },
    );

    testWidgets(
      'BookingsSegmentBar adapts labels per archetype and hides Residents on Hotel/Stay and hides entirely when < 2 segments allowed',
      (tester) async {
        const hotelPerms = UserPermissionsSummary(
          userId: 1,
          role: 'Owner',
          isOwner: true,
          accessibleProperties: [
            AccessiblePropertyItem(
              propertyId: 8,
              propertyName: 'Grand Plaza Hotel',
              propertyType: 'Hotel',
              isDefault: true,
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            key: const Key('segment_hotel_scope'),
            overrides: [
              activePropertyIdProvider.overrideWith(
                (_) => _FixedActivePropertyIdNotifier(8),
              ),
              authNotifierProvider.overrideWith(
                (_) => _FakeAuthNotifier(
                  AuthState.authenticated(
                    user: ownerUser,
                    accessToken: 'tok',
                  ),
                ),
              ),
              permissionsProvider.overrideWith((_) async => hotelPerms),
            ],
            child: const MaterialApp(
              home: Scaffold(
                body: BookingsSegmentBar(activeView: BookingsRouteView.list),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Rooms'), findsOneWidget);
        expect(find.text('Stays'), findsOneWidget);
        expect(find.text('Residents'), findsNothing);

        // Housekeeping with ONLY assets.rooms -> only 1 segment -> bar hides cleanly
        await tester.pumpWidget(
          ProviderScope(
            key: const Key('segment_hk_scope'),
            overrides: [
              activePropertyIdProvider.overrideWith(
                (_) => _FixedActivePropertyIdNotifier(7),
              ),
              authNotifierProvider.overrideWith(
                (_) => _FakeAuthNotifier(
                  AuthState.authenticated(
                    user: housekeepingUser,
                    accessToken: 'tok',
                  ),
                ),
              ),
              permissionsProvider.overrideWith((_) async => housekeepingPerms),
            ],
            child: const MaterialApp(
              home: Scaffold(
                body: BookingsSegmentBar(activeView: BookingsRouteView.board),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('bookings_segment_bar')), findsNothing);
      },
    );

    testWidgets(
      'BUG-24: RoomDetailsPage bed action sheet hides dead View Details / View Room Details button',
      (tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final repo = _MockRoomsRepository();
        when(
          () => repo.loadRoomsBoard(propertyId: 7),
        ).thenAnswer((_) async => sampleBundle);
        when(
          () => repo.getRoomDetails(propertyId: 7, roomId: 101),
        ).thenAnswer((_) async => sampleBundle.rooms.first);
        when(
          () => repo.getBedsForRoom(propertyId: 7, roomId: 101),
        ).thenAnswer((_) async => sampleBundle.rooms.first.beds);
        when(
          () => repo.listRoomImages(propertyId: 7, roomId: 101),
        ).thenAnswer((_) async => const []);
        when(
          () => repo.getRoomCleaningHistory(propertyId: 7, roomId: 101),
        ).thenAnswer((_) async => const []);

        final roomsNotifier = RoomsNotifier(repository: repo);
        await roomsNotifier.loadBoard(propertyId: 7);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              connectivityServiceProvider.overrideWithValue(
                _FixedConnectivityService(ConnectivityStatus.online),
              ),
              activePropertyIdProvider.overrideWith(
                (_) => _FixedActivePropertyIdNotifier(7),
              ),
              permissionsProvider.overrideWith((_) async => ownerPerms),
              roomsRepositoryProvider.overrideWithValue(repo),
              roomsNotifierProvider.overrideWith((_) => roomsNotifier),
            ],
            child: const MaterialApp(home: RoomDetailsPage(roomId: 101)),
          ),
        );
        await tester.pumpAndSettle();

        await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
        await tester.pumpAndSettle();

        await tester.tap(find.text('101-B'));
        await tester.pumpAndSettle();

        expect(find.text('Collect Rent'), findsOneWidget);
        expect(find.text('Edit Bed'), findsOneWidget);
        expect(find.text('View Details'), findsNothing);
        expect(find.text('View Room Details'), findsNothing);

        // Dismiss occupied bed sheet, then tap vacant bed 101-A -> Edit Bed & Archive Bed without View Room Details
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
        await tester.tap(find.text('101-A'));
        await tester.pumpAndSettle();

        expect(find.text('Check-In Tenant'), findsOneWidget);
        expect(find.text('Edit Bed'), findsOneWidget);
        expect(find.text('Archive Bed'), findsOneWidget);
        expect(find.text('View Room Details'), findsNothing);
      },
    );
  });

  group('Group 2C — Account Trim, Properties CTA & Residents Cleanup', () {
    testWidgets(
      'AccountPage renders strictly Profile, Subscription, Properties, Staff, Settings, Legal, Sign Out (Manager sees Staff; Housekeeping does not) and opens plan sheet',
      (tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final roomsRepo = _MockRoomsRepository();
        when(
          () => roomsRepo.loadRoomsBoard(propertyId: 7),
        ).thenAnswer((_) async => sampleBundle);
        final ownerRoomsNotifier = RoomsNotifier(repository: roomsRepo);
        await ownerRoomsNotifier.loadBoard(propertyId: 7);

        // 1. Owner
        await tester.pumpWidget(
          ProviderScope(
            key: const Key('account_owner_scope'),
            overrides: [
              activePropertyIdProvider.overrideWith(
                (_) => _FixedActivePropertyIdNotifier(7),
              ),
              authNotifierProvider.overrideWith(
                (_) => _FakeAuthNotifier(
                  AuthState.authenticated(user: ownerUser, accessToken: 'tok'),
                ),
              ),
              accountNotifierProvider.overrideWith(
                (_) => _FakeAccountNotifier(
                  _testAccountInfo(
                    userId: 1,
                    fullName: 'Owner Alice',
                    email: 'owner@dormin.app',
                    role: 'Owner',
                    isAdmin: true,
                    isStaff: false,
                  ),
                ),
              ),
              permissionsProvider.overrideWith((_) async => ownerPerms),
              propertySubscriptionProvider.overrideWith(
                (_) async => fullQuotaSnapshot,
              ),
              roomsNotifierProvider.overrideWith((_) => ownerRoomsNotifier),
            ],
            child: const MaterialApp(home: AccountPage()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('account_row_profile')), findsOneWidget);
        expect(
          find.byKey(const Key('account_row_subscription')),
          findsOneWidget,
        );
        expect(find.byKey(const Key('account_row_properties')), findsOneWidget);
        expect(find.byKey(const Key('account_row_staff')), findsOneWidget);
        expect(find.byKey(const Key('account_row_settings')), findsOneWidget);
        expect(find.byKey(const Key('account_row_legal')), findsOneWidget);
        expect(
          find.byKey(const Key('account_sign_out_button')),
          findsOneWidget,
        );

        // Legacy duplicate entries must be gone
        expect(find.textContaining('Finance, rent & reports'), findsNothing);
        expect(find.textContaining('Occupant self-service'), findsNothing);
        expect(find.textContaining('Master Portfolio'), findsNothing);

        // Tapping Subscription opens live Plan Comparison sheet
        await tester.tap(find.byKey(const Key('account_row_subscription')));
        await tester.pumpAndSettle();
        expect(find.text('Growth Plan'), findsOneWidget);
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        // 2. Manager with assets.staffs sees Staff row (IA-02)
        final managerRoomsNotifier = RoomsNotifier(repository: roomsRepo);
        await managerRoomsNotifier.loadBoard(propertyId: 7);
        await tester.pumpWidget(
          ProviderScope(
            key: const Key('account_manager_scope'),
            overrides: [
              activePropertyIdProvider.overrideWith(
                (_) => _FixedActivePropertyIdNotifier(7),
              ),
              authNotifierProvider.overrideWith(
                (_) => _FakeAuthNotifier(
                  AuthState.authenticated(
                    user: managerUser,
                    accessToken: 'tok',
                  ),
                ),
              ),
              accountNotifierProvider.overrideWith(
                (_) => _FakeAccountNotifier(
                  _testAccountInfo(
                    userId: 2,
                    fullName: 'Manager Bob',
                    email: 'manager@dormin.app',
                    role: 'Manager',
                    isAdmin: false,
                    isStaff: true,
                  ),
                ),
              ),
              permissionsProvider.overrideWith((_) async => managerPerms),
              propertySubscriptionProvider.overrideWith(
                (_) async => fullQuotaSnapshot,
              ),
              roomsNotifierProvider.overrideWith((_) => managerRoomsNotifier),
            ],
            child: const MaterialApp(home: AccountPage()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('account_row_staff')), findsOneWidget);
        expect(find.byKey(const Key('account_row_properties')), findsNothing);

        // 3. Housekeeping does NOT see Staff or Properties
        final hkRoomsNotifier = RoomsNotifier(repository: roomsRepo);
        await hkRoomsNotifier.loadBoard(propertyId: 7);
        await tester.pumpWidget(
          ProviderScope(
            key: const Key('account_hk_scope'),
            overrides: [
              activePropertyIdProvider.overrideWith(
                (_) => _FixedActivePropertyIdNotifier(7),
              ),
              authNotifierProvider.overrideWith(
                (_) => _FakeAuthNotifier(
                  AuthState.authenticated(
                    user: housekeepingUser,
                    accessToken: 'tok',
                  ),
                ),
              ),
              accountNotifierProvider.overrideWith(
                (_) => _FakeAccountNotifier(
                  _testAccountInfo(
                    userId: 3,
                    fullName: 'Cleaner Cara',
                    email: 'cleaner@dormin.app',
                    role: 'HouseKeeping',
                    isAdmin: false,
                    isStaff: true,
                  ),
                ),
              ),
              permissionsProvider.overrideWith((_) async => housekeepingPerms),
              propertySubscriptionProvider.overrideWith(
                (_) async => fullQuotaSnapshot,
              ),
              roomsNotifierProvider.overrideWith((_) => hkRoomsNotifier),
            ],
            child: const MaterialApp(home: AccountPage()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('account_row_staff')), findsNothing);
        expect(find.byKey(const Key('account_row_properties')), findsNothing);
      },
    );

    testWidgets(
      'PropertiesPage displays Manage Rooms & Beds CTA on every property card for Owner and hides it for read-only staff',
      (tester) async {
        final propsRepo = _MockPropertiesRepository();
        when(() => propsRepo.getProperties()).thenAnswer(
          (_) async => const [
            PropertyItemDto(
              propertyId: 7,
              propertyName: 'DormIn Koramangala',
              propertyTypeName: 'Hostel',
            ),
            PropertyItemDto(
              propertyId: 8,
              propertyName: 'DormIn Indiranagar',
              propertyTypeName: 'Hotel',
            ),
          ],
        );
        when(() => propsRepo.getPropertyTypes()).thenAnswer(
          (_) async => const [
            PropertyTypeDto(propertyTypeId: 1, propertyTypeName: 'Hostel'),
          ],
        );

        final ownerNotifier = PropertiesNotifier(repository: propsRepo);
        await ownerNotifier.loadAll();

        await tester.pumpWidget(
          ProviderScope(
            key: const Key('props_owner_scope'),
            overrides: [
              activePropertyIdProvider.overrideWith(
                (_) => _FixedActivePropertyIdNotifier(7),
              ),
              permissionsProvider.overrideWith((_) async => ownerPerms),
              propertiesRepositoryProvider.overrideWithValue(propsRepo),
              propertiesNotifierProvider.overrideWith((_) => ownerNotifier),
            ],
            child: const MaterialApp(home: PropertiesPage()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('property_manage_rooms_7')), findsOneWidget);
        expect(find.byKey(const Key('property_manage_rooms_8')), findsOneWidget);
        expect(find.text('Manage Rooms & Beds'), findsNWidgets(2));

        // Read-only housekeeping -> CTA hidden
        final hkNotifier = PropertiesNotifier(repository: propsRepo);
        await hkNotifier.loadAll();

        await tester.pumpWidget(
          ProviderScope(
            key: const Key('props_hk_scope'),
            overrides: [
              activePropertyIdProvider.overrideWith(
                (_) => _FixedActivePropertyIdNotifier(7),
              ),
              permissionsProvider.overrideWith((_) async => housekeepingPerms),
              propertiesRepositoryProvider.overrideWithValue(propsRepo),
              propertiesNotifierProvider.overrideWith((_) => hkNotifier),
            ],
            child: const MaterialApp(home: PropertiesPage()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Manage Rooms & Beds'), findsNothing);
      },
    );

    testWidgets(
      'ResidentsHubPage shows active roster, leaves, reminders, Dues & Booking links with ZERO duplicate Admit/Mark Paid/Vacate buttons',
      (tester) async {
        final residentsRepo = _MockResidentsRepository();
        when(
          () => residentsRepo.getResidents(
            propertyId: 7,
            page: any(named: 'page'),
            pageSize: any(named: 'pageSize'),
          ),
        ).thenAnswer(
          (_) async => const [
            ResidentItemDto(
              occupantId: 42,
              bookingId: 901,
              fullName: 'Vikram Menon',
              mobile: '9876543210',
              roomNumber: '202',
              bedNumber: 'A',
              monthlyRent: 8500,
              pendingFee: 8500,
              feeStatus: 'Due',
              maskedGovtId: 'XXXX-XXXX-4321',
            ),
          ],
        );
        when(
          () => residentsRepo.getActiveLeaves(
            propertyId: 7,
            page: any(named: 'page'),
            pageSize: any(named: 'pageSize'),
          ),
        ).thenAnswer((_) async => const <ActiveLeaveDto>[]);

        final notifier = ResidentsNotifier(repository: residentsRepo);
        await notifier.loadResidents(propertyId: 7);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              connectivityServiceProvider.overrideWithValue(
                _FixedConnectivityService(ConnectivityStatus.online),
              ),
              activePropertyIdProvider.overrideWith(
                (_) => _FixedActivePropertyIdNotifier(7),
              ),
              authNotifierProvider.overrideWith(
                (_) => _FakeAuthNotifier(
                  AuthState.authenticated(user: ownerUser, accessToken: 'tok'),
                ),
              ),
              permissionsProvider.overrideWith((_) async => ownerPerms),
              residentsRepositoryProvider.overrideWithValue(residentsRepo),
              residentsNotifierProvider.overrideWith((_) => notifier),
            ],
            child: const MaterialApp(
              home: ResidentsHubPage(showSegmentBar: true),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('bookings_segment_bar')), findsOneWidget);
        expect(find.text('Vikram Menon'), findsOneWidget);
        expect(find.byKey(const Key('resident_dues_42')), findsOneWidget);
        expect(find.byKey(const Key('resident_remind_42')), findsOneWidget);
        expect(find.byKey(const Key('resident_leave_42')), findsOneWidget);
        expect(find.byKey(const Key('resident_booking_42')), findsOneWidget);

        // Removed duplicate check-in / payment / vacate flows
        expect(find.text('Admit'), findsNothing);
        expect(find.text('Mark Paid'), findsNothing);
        expect(find.text('Vacate'), findsNothing);
      },
    );
  });

  group('Group 2C — Staff Attendance Offline Queue, Tasks Assign CTA, Owner-Only Permissions & BUG-25', () {
    test(
      'StaffRepositoryImpl.insertStaffAttendance enqueues POST /api/Staff/InsertStaffAttendance with UUID Idempotency-Key when offline',
      () async {
        final mockRemote = _MockStaffRemoteDataSource();
        final queue = _RecordingOfflineQueue();
        final repo = StaffRepositoryImpl(
          remoteDataSource: mockRemote,
          connectivityService: _FixedConnectivityService(
            ConnectivityStatus.offline,
          ),
          offlineQueue: queue,
        );

        final response = await repo.insertStaffAttendance(
          propertyId: 7,
          staffId: 44,
          isPresent: true,
        );

        expect(response.toLowerCase(), contains('offline'));
        expect(queue.enqueued.length, 1);
        final queued = queue.enqueued.single;
        expect(queued.endpoint, '/api/Staff/InsertStaffAttendance');
        expect(queued.method, 'POST');
        expect(queued.priority, QueuePriority.high);
        expect(queued.idempotencyKey.length, greaterThanOrEqualTo(32));
        expect(queued.payload['Parameter'], contains('"StaffId":44'));
        expect(queued.payload['Parameter'], contains('"IsPresent":1'));
        verifyNever(
          () => mockRemote.insertStaffAttendance(
            propertyId: any(named: 'propertyId'),
            staffId: any(named: 'staffId'),
            isPresent: any(named: 'isPresent'),
          ),
        );
      },
    );

    testWidgets(
      'StaffAttendancePage triggers insertStaffAttendance when Manager taps Mark Present',
      (tester) async {
        const testStaff = StaffMember(
          staffId: 44,
          fullName: 'Mary Jane',
          mobile: '8765676645',
          role: 'HouseKeeping',
          staffDeptId: 2,
          isActive: true,
          propertyId: 7,
        );
        final mockRepo = _MockStaffRepository();
        when(
          () => mockRepo.listAttendance(
            propertyId: any(named: 'propertyId'),
            staffId: 44,
            month: any(named: 'month'),
            year: any(named: 'year'),
          ),
        ).thenAnswer((_) async => const <StaffAttendance>[]);
        when(
          () => mockRepo.checkTodaysAttendance(staffId: 44),
        ).thenAnswer((_) async => 'Attandance not found');
        when(
          () => mockRepo.insertStaffAttendance(
            propertyId: 7,
            staffId: 44,
            isPresent: true,
          ),
        ).thenAnswer((_) async => 'SUCCESS|Attendance Marked');

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              connectivityServiceProvider.overrideWithValue(
                _FixedConnectivityService(ConnectivityStatus.online),
              ),
              authNotifierProvider.overrideWith(
                (_) => _FakeAuthNotifier(
                  AuthState.authenticated(
                    user: managerUser,
                    accessToken: 'tok',
                  ),
                ),
              ),
              permissionsProvider.overrideWith((_) async => managerPerms),
              currentPropertyIdProvider.overrideWithValue(7),
              staffRepositoryProvider.overrideWithValue(mockRepo),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme(),
              home: const StaffAttendancePage(staff: testStaff),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('staff_attendance_mark_present')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('staff_attendance_mark_absent')),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const Key('staff_attendance_mark_present')));
        await tester.pumpAndSettle();

        verify(
          () => mockRepo.insertStaffAttendance(
            propertyId: 7,
            staffId: 44,
            isPresent: true,
          ),
        ).called(1);
      },
    );

    testWidgets(
      'StaffTasksPage shows Assign Cleaning Task CTA for management on BOTH property-wide and per-staff views',
      (tester) async {
        const testStaff = StaffMember(
          staffId: 44,
          fullName: 'Mary Jane',
          mobile: '8765676645',
          role: 'HouseKeeping',
          staffDeptId: 2,
          isActive: true,
          propertyId: 7,
        );
        final mockRepo = _MockStaffRepository();
        when(
          () => mockRepo.listPropertyTasks(propertyId: 7),
        ).thenAnswer((_) async => const <CleaningTask>[]);
        when(
          () => mockRepo.listStaffTasks(propertyId: 7, assignedStaffId: 44),
        ).thenAnswer((_) async => const <CleaningTask>[]);

        // 1. Property-wide /staff/tasks
        await tester.pumpWidget(
          ProviderScope(
            key: const Key('tasks_wide_scope'),
            overrides: [
              connectivityServiceProvider.overrideWithValue(
                _FixedConnectivityService(ConnectivityStatus.online),
              ),
              authNotifierProvider.overrideWith(
                (_) => _FakeAuthNotifier(
                  AuthState.authenticated(
                    user: managerUser,
                    accessToken: 'tok',
                  ),
                ),
              ),
              permissionsProvider.overrideWith((_) async => managerPerms),
              currentPropertyIdProvider.overrideWithValue(7),
              staffRepositoryProvider.overrideWithValue(mockRepo),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme(),
              home: const StaffTasksPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('staff_tasks_assign_button')),
          findsOneWidget,
        );

        // 2. Per-staff /staff/44/tasks
        await tester.pumpWidget(
          ProviderScope(
            key: const Key('tasks_member_scope'),
            overrides: [
              connectivityServiceProvider.overrideWithValue(
                _FixedConnectivityService(ConnectivityStatus.online),
              ),
              authNotifierProvider.overrideWith(
                (_) => _FakeAuthNotifier(
                  AuthState.authenticated(
                    user: managerUser,
                    accessToken: 'tok',
                  ),
                ),
              ),
              permissionsProvider.overrideWith((_) async => managerPerms),
              currentPropertyIdProvider.overrideWithValue(7),
              staffRepositoryProvider.overrideWithValue(mockRepo),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme(),
              home: const StaffTasksPage(staff: testStaff),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('staff_tasks_assign_button')),
          findsOneWidget,
        );
      },
    );

    test(
      'StaffPermissionsNotifier enforces isOwnerOverride: false even for non-owner Admin role',
      () async {
        final mockRepo = _MockStaffRepository();
        when(
          () => mockRepo.listStaffPermissions(staffId: 54, propertyId: 7),
        ).thenAnswer(
          (_) async => const [
            StaffPermission(
              permissionId: 126,
              menuId: 6,
              menuName: 'Rooms',
              menuKey: 'assets.rooms',
              staffName: 'staff2',
              canView: true,
            ),
          ],
        );

        final nonOwnerNotifier = StaffPermissionsNotifier(
          repository: mockRepo,
          propertyId: 7,
          staffId: 54,
          activeRole: RoleType.admin,
          isOwnerOverride: false,
        );
        await Future<void>.delayed(Duration.zero);
        expect(nonOwnerNotifier.canManagePermissions, isFalse);
        nonOwnerNotifier.updatePermissionToggle(
          menuId: 6,
          toggleType: 'add',
          value: true,
        );
        expect(nonOwnerNotifier.state.hasChanges, isFalse);
        expect(await nonOwnerNotifier.savePermissions(), isFalse);
      },
    );

    testWidgets(
      'StaffPermissionsPage renders Owner-only read-only banner and hides Save/Reset for Manager',
      (tester) async {
        const testStaff = StaffMember(
          staffId: 54,
          fullName: 'staff2',
          mobile: '9999999999',
          role: 'HouseKeeping',
          staffDeptId: 2,
          isActive: true,
          propertyId: 7,
        );
        final mockRepo = _MockStaffRepository();
        when(
          () => mockRepo.listStaffPermissions(staffId: 54, propertyId: 7),
        ).thenAnswer(
          (_) async => const [
            StaffPermission(
              permissionId: 126,
              menuId: 6,
              menuName: 'Rooms',
              menuKey: 'assets.rooms',
              staffName: 'staff2',
              canView: true,
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              connectivityServiceProvider.overrideWithValue(
                _FixedConnectivityService(ConnectivityStatus.online),
              ),
              authNotifierProvider.overrideWith(
                (_) => _FakeAuthNotifier(
                  AuthState.authenticated(
                    user: managerUser,
                    accessToken: 'tok',
                  ),
                ),
              ),
              permissionsProvider.overrideWith((_) async => managerPerms),
              currentPropertyIdProvider.overrideWithValue(7),
              staffRepositoryProvider.overrideWithValue(mockRepo),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme(),
              home: const StaffPermissionsPage(staff: testStaff),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Read-only view: Only the Property Owner can modify staff permissions.',
          ),
          findsOneWidget,
        );
        expect(find.text('Save Permissions'), findsNothing);
        expect(find.text('Reset'), findsNothing);
      },
    );

    testWidgets(
      'BUG-25: PropertySetupHubSheet enforces Phase 0.5 floor lock and awaits onCategoryAdded without discarded fields',
      (tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        var floorsSaved = false;
        PropertyRoomCategory? submittedCategory;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (ctx) => ElevatedButton(
                  onPressed: () => showPropertySetupHubSheet(
                    context: ctx,
                    propertyName: 'DormIn Koramangala',
                    propertyTypeLabel: 'Hostel',
                    subType: PropertySubType.hostel,
                    initialFloors: const ['1st Floor'],
                    floorsLocked: true,
                    onOpenRooms: () {},
                    onOpenStaff: () {},
                    onFloorsSaved: (_) => floorsSaved = true,
                    onCategoryAdded: (cat) async {
                      submittedCategory = cat;
                      return false; // Simulate server error -> must NOT append locally
                    },
                  ),
                  child: const Text('Open Setup'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Setup'));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('setup_sheet_floors_locked_banner')),
          findsOneWidget,
        );
        expect(floorsSaved, isFalse);

        // Switch to Categories tab
        await tester.tap(find.text('Categories'));
        await tester.pumpAndSettle();

        // Discarded Beds / Tariff / AC fields must be absent
        expect(find.text('AC'), findsNothing);
        expect(find.text('Tariff (₹)'), findsNothing);

        await tester.enterText(
          find.byType(CupertinoTextField),
          'Executive Studio',
        );
        await tester.tap(find.text('+ Save Room Category'));
        await tester.pumpAndSettle();

        expect(submittedCategory?.name, 'Executive Studio');
        // Because onCategoryAdded returned false, it was NOT appended locally
        expect(find.text('Executive Studio'), findsOneWidget); // only in TextField
      },
    );
  });
}
