import 'package:equatable/equatable.dart';
import '../../domain/entities/staff_permission.dart';

class StaffPermissionsState extends Equatable {
  final bool isLoading;
  final bool isSaving;
  final String? errorMessage;
  final String? successMessage;
  final List<StaffPermission> permissions;
  final List<StaffPermission> initialPermissions;

  const StaffPermissionsState({
    this.isLoading = false,
    this.isSaving = false,
    this.errorMessage,
    this.successMessage,
    this.permissions = const [],
    this.initialPermissions = const [],
  });

  bool get hasChanges => permissions != initialPermissions;

  /// Resolves the 6 supported operational modules in exact display order:
  /// 1. Rooms (`menuId: 6`, `assets.rooms`)
  /// 2. Meals (`menuId: 9`, `assets.meals`)
  /// 3. Occupants (`menuId: 8`, `assets.occupants`)
  /// 4. Payments (`menuId: 3`, `assets.payments`)
  /// 5. Booking (`menuId: 2`, `booking` with `AddBooking` & `ListBooking`)
  /// 6. Reports (`menuId: 4`, `reports`)
  ///
  /// Excludes the `Assets` wrapper (`menuId: 1`), `Staffs` (`menuId: 7`),
  /// and `Settings` (`menuId: 5` and its children) from the UI list while
  /// keeping the full underlying [permissions] tree intact for saving.
  List<StaffPermission> get visibleModules =>
      resolveVisibleModules(permissions);

  static List<StaffPermission> resolveVisibleModules(
    List<StaffPermission> sourcePermissions,
  ) {
    final allNodes = <StaffPermission>[];
    void collect(List<StaffPermission> nodes) {
      for (final node in nodes) {
        allNodes.add(node);
        if (node.children.isNotEmpty) {
          collect(node.children);
        }
      }
    }

    collect(sourcePermissions);

    StaffPermission? findModule({
      required List<String> keys,
      required List<int> ids,
      required List<String> names,
    }) {
      for (final node in allNodes) {
        final keyLower = node.menuKey.trim().toLowerCase();
        final nameLower = node.menuName.trim().toLowerCase();
        if (keys.contains(keyLower) ||
            ids.contains(node.menuId) ||
            names.contains(nameLower)) {
          return node;
        }
      }
      return null;
    }

    final rooms = findModule(
      keys: const ['assets.rooms', 'rooms'],
      ids: const [6],
      names: const ['rooms'],
    );
    final meals = findModule(
      keys: const ['assets.meals', 'meals'],
      ids: const [9],
      names: const ['meals'],
    );
    final occupants = findModule(
      keys: const ['assets.occupants', 'occupants'],
      ids: const [8],
      names: const ['occupants'],
    );
    final payments = findModule(
      keys: const ['assets.payments', 'payments'],
      ids: const [3],
      names: const ['payments'],
    );
    final booking = findModule(
      keys: const ['booking'],
      ids: const [2],
      names: const ['booking'],
    );
    final reports = findModule(
      keys: const ['reports'],
      ids: const [4],
      names: const ['reports'],
    );

    final ordered = <StaffPermission>[];
    if (rooms != null) {
      ordered.add(rooms.copyWith(children: const []));
    }
    if (meals != null) {
      ordered.add(meals.copyWith(children: const []));
    }
    if (occupants != null) {
      ordered.add(occupants.copyWith(children: const []));
    }
    if (payments != null) {
      ordered.add(payments.copyWith(children: const []));
    }
    if (booking != null) {
      ordered.add(booking);
    }
    if (reports != null) {
      ordered.add(reports.copyWith(children: const []));
    }

    return ordered;
  }

  StaffPermissionsState copyWith({
    bool? isLoading,
    bool? isSaving,
    String? errorMessage,
    String? successMessage,
    List<StaffPermission>? permissions,
    List<StaffPermission>? initialPermissions,
  }) {
    return StaffPermissionsState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage,
      successMessage: successMessage,
      permissions: permissions ?? this.permissions,
      initialPermissions: initialPermissions ?? this.initialPermissions,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    isSaving,
    errorMessage,
    successMessage,
    permissions,
    initialPermissions,
  ];
}
