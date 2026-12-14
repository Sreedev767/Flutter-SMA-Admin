enum RoleType {
  admin,
  staff,
  manager,
  accountant,
  receptionist,
  housekeeping,
  foodManager,
  security,
  owner,
  superAdmin;

  static RoleType fromString(String role) {
    switch (role.toLowerCase().trim()) {
      case 'staff':
        return RoleType.staff;
      case 'manager':
        return RoleType.manager;
      case 'accountant':
        return RoleType.accountant;
      case 'receptionist':
        return RoleType.receptionist;
      case 'housekeeping':
        return RoleType.housekeeping;
      case 'foodmanager':
      case 'food_manager':
        return RoleType.foodManager;
      case 'security':
        return RoleType.security;
      case 'owner':
        return RoleType.owner;
      case 'superadmin':
      case 'super_admin':
        return RoleType.superAdmin;
      case 'admin':
        return RoleType.admin;
      default:
        return RoleType.staff;
    }
  }
}

enum InventoryMode {
  bed,
  room,
  unit,
}

enum BillingCycle {
  monthly,
  nightly,
}

enum PropertyType {
  hostel,
  hotel,
  stay;

  static PropertyType fromString(String? type) {
    final normalized = (type ?? '').toLowerCase().trim();
    if (normalized.isEmpty) return PropertyType.hostel;

    if (normalized.contains('hostel') ||
        normalized.contains('pg') ||
        normalized.contains('dorm') ||
        normalized.contains('co-living') ||
        normalized.contains('coliving') ||
        normalized.contains('paying guest')) {
      return PropertyType.hostel;
    }

    if (normalized.contains('stay') ||
        normalized.contains('tent') ||
        normalized.contains('resort') ||
        normalized.contains('camp') ||
        normalized.contains('homestay') ||
        normalized.contains('villa') ||
        normalized.contains('cabin') ||
        normalized.contains('glamp') ||
        normalized.contains('cottage')) {
      return PropertyType.stay;
    }

    if (normalized.contains('hotel') ||
        normalized.contains('lodge') ||
        normalized.contains('motel') ||
        normalized.contains('inn')) {
      return PropertyType.hotel;
    }

    return PropertyType.hotel;
  }

  InventoryMode get inventoryMode => switch (this) {
    PropertyType.hostel => InventoryMode.bed,
    PropertyType.hotel => InventoryMode.room,
    PropertyType.stay => InventoryMode.unit,
  };

  BillingCycle get billingCycle => switch (this) {
    PropertyType.hostel => BillingCycle.monthly,
    PropertyType.hotel => BillingCycle.nightly,
    PropertyType.stay => BillingCycle.nightly,
  };

  bool get usesBedLevelOccupancy => this == PropertyType.hostel;
  bool get usesMonthlyRentFlow => this == PropertyType.hostel;

  String get displayLabel => switch (this) {
    PropertyType.hostel => 'Hostel / PG',
    PropertyType.hotel => 'Hotel',
    PropertyType.stay => 'Tourist Stay',
  };

  String get operationalBadge => switch (this) {
    PropertyType.hostel => 'Bed-Level · Monthly Rent',
    PropertyType.hotel => 'Whole-Room · Nightly',
    PropertyType.stay => 'Whole-Unit · Stay',
  };

  String get roomsTabLabel => switch (this) {
    PropertyType.hostel => 'Beds',
    PropertyType.hotel => 'Rooms',
    PropertyType.stay => 'Stays',
  };

  String get bookingsTabLabel => switch (this) {
    PropertyType.hostel => 'Residents',
    PropertyType.hotel => 'Bookings',
    PropertyType.stay => 'Stays Log',
  };

  String get financeTabLabel => switch (this) {
    PropertyType.hostel => 'Rent',
    PropertyType.hotel => 'Finance',
    PropertyType.stay => 'Finance',
  };

  String get guestSingular => switch (this) {
    PropertyType.hostel => 'Resident',
    PropertyType.hotel => 'Guest',
    PropertyType.stay => 'Guest',
  };

  String get guestPlural => switch (this) {
    PropertyType.hostel => 'Residents',
    PropertyType.hotel => 'Guests',
    PropertyType.stay => 'Guests',
  };

  String get unitSingular => switch (this) {
    PropertyType.hostel => 'Bed',
    PropertyType.hotel => 'Room',
    PropertyType.stay => 'Unit',
  };

  String get unitPlural => switch (this) {
    PropertyType.hostel => 'Beds',
    PropertyType.hotel => 'Rooms',
    PropertyType.stay => 'Units',
  };
}

enum PageType {
  dashboard,
  bookings,
  rooms,
  staff,
  payments,
  reports,
  analytics,
  account,
  settings;
}

enum SectionType {
  kpiCarousel,
  attendanceCard,
  quickActions,
  actionNeeded,
  todaysTraffic,
  recentBookings,
  cleaningTasks,
  pendingFoodOrders;
}

enum WidgetType {
  kpiCarouselWidget,
  attendanceCardWidget,
  quickActionsGridWidget,
  actionNeededSectionWidget,
  todaysTrafficSectionWidget;
}

enum QuickActionType {
  newBooking,
  managePayment,
  staffRegister,
  propertyInsights,
  reports,
  analytics,
  emergencyCheckout,
  mealLogging,
  cleaning,
  attendance,
  foodOrders;
}
