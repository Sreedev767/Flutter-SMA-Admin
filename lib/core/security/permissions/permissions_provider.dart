import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/adaptive/domain/entities/adaptive_enums.dart';
import '../../../core/adaptive/domain/entities/property_feature_config.dart';
import '../../../features/authentication/application/auth_notifier.dart';
import '../../../features/authentication/application/auth_state.dart';
import 'permissions_repository.dart';
import 'user_permissions_model.dart';

const _kActivePropertyIdPrefsKey = 'dormin_active_property_id';

final permissionsRepositoryProvider = Provider<IPermissionsRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return PermissionsRepository(dio);
});

/// Holds the actively selected propertyId, persisted in SharedPreferences.
/// Never falls back to a hardcoded property ID (such as 15 or 11).
class ActivePropertyIdNotifier extends StateNotifier<int?> {
  ActivePropertyIdNotifier() : super(null) {
    _hydrate();
  }

  bool get hasSelection => state != null && state! > 0;

  Future<void> _hydrate() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final saved = prefs.getInt(_kActivePropertyIdPrefsKey);
    if (saved != null && saved > 0 && state == null) {
      state = saved;
    }
  }

  Future<void> selectProperty(int propertyId) async {
    if (propertyId <= 0 || !mounted) return;
    state = propertyId;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kActivePropertyIdPrefsKey, propertyId);
  }

  Future<void> syncFromAccessibleProperties(
    List<AccessiblePropertyItem> properties,
  ) async {
    if (!mounted) return;
    if (properties.isEmpty) {
      state = null;
      return;
    }

    final current = state;
    final isCurrentAccessible =
        current != null && properties.any((p) => p.propertyId == current);
    if (isCurrentAccessible) return;

    final defaultProp = properties.firstWhere(
      (p) => p.isDefault,
      orElse: () => properties.first,
    );
    await selectProperty(defaultProp.propertyId);
  }

  Future<void> clear() async {
    if (!mounted) return;
    state = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kActivePropertyIdPrefsKey);
  }
}

final StateNotifierProvider<ActivePropertyIdNotifier, int?>
activePropertyIdProvider =
    StateNotifierProvider<ActivePropertyIdNotifier, int?>((ref) {
      final notifier = ActivePropertyIdNotifier();
      ref.listen<AuthState>(authNotifierProvider, (previous, next) {
        if (next.status == AuthStatus.unauthenticated ||
            next.status == AuthStatus.sessionExpired) {
          notifier.clear();
        } else if (next.isAuthenticated &&
            next.user.propertyId > 0 &&
            !notifier.hasSelection) {
          notifier.selectProperty(next.user.propertyId);
        }
      });
      return notifier;
    });

/// Live RBAC + Subscription summary provider hydrated from `/api/Auth/me/permissions`.
/// Auto-refreshes whenever auth state or active property changes.
final FutureProvider<UserPermissionsSummary?> permissionsProvider =
    FutureProvider<UserPermissionsSummary?>((ref) async {
      final authState = ref.watch(authNotifierProvider);
      if (!authState.isAuthenticated) {
        return null;
      }

      final activePropertyId = ref.watch(activePropertyIdProvider);
      final repo = ref.watch(permissionsRepositoryProvider);

      final summary = await repo.fetchPermissions(
        propertyId: activePropertyId,
      );

      if (summary.accessibleProperties.isNotEmpty) {
        final notifier = ref.read(activePropertyIdProvider.notifier);
        await notifier.syncFromAccessibleProperties(
          summary.accessibleProperties,
        );
      }

      return summary;
    });

/// Resolves the currently active [AccessiblePropertyItem] if available.
final activePropertyProvider = Provider<AccessiblePropertyItem?>((ref) {
  final activeId = ref.watch(activePropertyIdProvider);
  final summary = ref.watch(permissionsProvider).valueOrNull;
  if (summary == null || summary.accessibleProperties.isEmpty) return null;

  if (activeId != null) {
    for (final p in summary.accessibleProperties) {
      if (p.propertyId == activeId) return p;
    }
  }
  return summary.accessibleProperties.firstWhere(
    (p) => p.isDefault,
    orElse: () => summary.accessibleProperties.first,
  );
});

/// Resolves the active [PropertyType] archetype (Hostel/PG, Hotel, or Tourist Stay)
/// dynamically from the currently selected property, falling back to the login user's propertyType.
final activePropertyTypeProvider = Provider<PropertyType>((ref) {
  final activeProp = ref.watch(activePropertyProvider);
  if (activeProp != null && activeProp.propertyType.trim().isNotEmpty) {
    return PropertyType.fromString(activeProp.propertyType);
  }
  final authUser = ref.watch(authNotifierProvider).user;
  return PropertyType.fromString(authUser.propertyType);
});

final activePropertySubTypeProvider = Provider<PropertySubType>((ref) {
  final activeProp = ref.watch(activePropertyProvider);
  if (activeProp != null && activeProp.propertyType.trim().isNotEmpty) {
    return PropertySubType.fromString(activeProp.propertyType);
  }
  final authUser = ref.watch(authNotifierProvider).user;
  return PropertySubType.fromString(authUser.propertyType);
});

final activePropertyFeatureConfigProvider = Provider<PropertyFeatureConfig>((ref) {
  final subType = ref.watch(activePropertySubTypeProvider);
  return PropertyFeatureConfig.defaultsForSubType(subType);
});

/// Resolves the authenticated user's linked `Staffs.StaffId` if provided by
/// `/api/Auth/me/permissions` or `/api/Auth/login` (`Decision #7`).
/// Strictly returns `null` when unlinked — NEVER falls back to `userId`.
final resolvedStaffIdProvider = Provider<int?>((ref) {
  final permStaffId = ref.watch(permissionsProvider).valueOrNull?.staffId;
  if (permStaffId != null && permStaffId > 0) return permStaffId;
  final userStaffId = ref.watch(authNotifierProvider).user.staffId;
  if (userStaffId != null && userStaffId > 0) return userStaffId;
  return null;
});

/// Tiny non-PII floor count cache keyed by `propertyId`, populated
/// opportunistically only when Rooms / Setup actually loads floors.
/// Never triggers HTTP requests or instantiates `RoomsNotifier` on Home boot (`P0-1`).
final propertyFloorCountCacheProvider = StateProvider<Map<int, int>>(
  (ref) => const <int, int>{},
);
