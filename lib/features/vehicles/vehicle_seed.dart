/// Definition of a single built-in vehicle custom field.
class VehicleFieldSpec {
  const VehicleFieldSpec(this.id, this.name, this.type, {this.options});

  final String id;
  final String name;
  final String type;
  final List<String>? options;
}

/// Stable identifiers for the built-in "Vehicles" category and its custom
/// fields. They are fixed (not random) so the reminder engine can locate the
/// inspection / maintenance / insurance date values regardless of the install,
/// and so seeding is idempotent across upgrades.
///
/// Field names and option values are stored in English to stay consistent with
/// the rest of the seeded data model (categories/subcategories are also stored
/// in English); the reminder UI built on top of these fields is fully
/// localized.
class VehicleSeed {
  VehicleSeed._();

  static const String categoryId = 'system-category-vehicles';
  static const String categoryName = 'Vehicles';
  static const String categoryIcon = 'car';
  static const String categoryColor = '#A0C4FF';

  static const String fieldPlate = 'system-field-vehicle-plate';
  static const String fieldVin = 'system-field-vehicle-vin';
  static const String fieldMileage = 'system-field-vehicle-mileage';
  static const String fieldFuel = 'system-field-vehicle-fuel';
  static const String fieldRegistrationDate =
      'system-field-vehicle-registration-date';
  static const String fieldInsuranceExpiry =
      'system-field-vehicle-insurance-expiry';
  static const String fieldInspection = 'system-field-vehicle-inspection';
  static const String fieldMaintenance = 'system-field-vehicle-maintenance';

  /// The next-due date fields the reminder engine watches.
  static const Set<String> reminderFieldIds = {
    fieldInsuranceExpiry,
    fieldInspection,
    fieldMaintenance,
  };

  /// Canonical (English) fuel option tokens stored in the database. Display is
  /// localized in [localizedVehicleFuelOption]. `LPG` is intentionally not
  /// offered anymore but is kept localizable for backwards compatibility with
  /// data created by older versions.
  static const List<String> fuelOptions = [
    'Petrol',
    'Diesel',
    'Electric',
    'Hybrid',
    'Hydrogen',
    'Mixture',
    'Other',
  ];

  static const List<VehicleFieldSpec> fields = [
    VehicleFieldSpec(fieldPlate, 'License plate', 'text'),
    VehicleFieldSpec(fieldVin, 'VIN / Chassis', 'text'),
    VehicleFieldSpec(fieldMileage, 'Mileage (km)', 'integer'),
    VehicleFieldSpec(
      fieldFuel,
      'Fuel',
      'single_select',
      options: fuelOptions,
    ),
    VehicleFieldSpec(fieldRegistrationDate, 'Registration date', 'date'),
    VehicleFieldSpec(fieldInsuranceExpiry, 'Insurance expiry', 'date'),
    VehicleFieldSpec(fieldInspection, 'Inspection (IPO) due', 'date'),
    VehicleFieldSpec(fieldMaintenance, 'Next maintenance', 'date'),
  ];

  /// Built-in vehicle subcategories. Stable IDs keep seeding idempotent across
  /// upgrades; names are stored in English (locale-independent) and localized
  /// for display in `seed_l10n.dart`.
  static const List<({String id, String name})> subcategories = [
    (id: 'system-subcat-vehicle-light-passenger', name: 'Light passenger vehicle'),
    (id: 'system-subcat-vehicle-light-goods', name: 'Light goods vehicle'),
    (id: 'system-subcat-vehicle-light-mixed', name: 'Light mixed-use vehicle'),
    (id: 'system-subcat-vehicle-motorcycle', name: 'Motorcycle'),
    (id: 'system-subcat-vehicle-bicycle', name: 'Bicycle'),
    (id: 'system-subcat-vehicle-heavy-goods', name: 'Heavy goods vehicle'),
    (id: 'system-subcat-vehicle-heavy-passenger', name: 'Heavy passenger vehicle'),
    (id: 'system-subcat-vehicle-trailer', name: 'Trailer'),
    (id: 'system-subcat-vehicle-caravan', name: 'Caravan'),
    (id: 'system-subcat-vehicle-utility-trailer', name: 'Utility trailer'),
    (id: 'system-subcat-vehicle-scooter', name: 'Scooter'),
    (id: 'system-subcat-vehicle-quadricycle', name: 'Quadricycle'),
    (id: 'system-subcat-vehicle-tricycle', name: 'Tricycle'),
  ];
}
