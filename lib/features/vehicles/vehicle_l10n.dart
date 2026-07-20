import 'package:homevault/l10n/gen/app_localizations.dart';

import 'vehicle_seed.dart';

/// Localizes the display name of built-in (system) vehicle custom fields.
///
/// Field definitions are stored once in English in the database (stable, locale
/// independent); only the label shown to the user is translated here. Returns
/// [fallback] (the stored name) for any non-system / user-created field.
String localizedVehicleFieldName(
  AppLocalizations l10n,
  String fieldId,
  String fallback,
) {
  switch (fieldId) {
    case VehicleSeed.fieldPlate:
      return l10n.vehicleFieldPlate;
    case VehicleSeed.fieldVin:
      return l10n.vehicleFieldVin;
    case VehicleSeed.fieldMileage:
      return l10n.vehicleFieldMileage;
    case VehicleSeed.fieldFuel:
      return l10n.vehicleFieldFuel;
    case VehicleSeed.fieldRegistrationDate:
      return l10n.vehicleFieldRegistrationDate;
    case VehicleSeed.fieldInsuranceExpiry:
      return l10n.vehicleFieldInsuranceExpiry;
    case VehicleSeed.fieldInspection:
      return l10n.vehicleFieldInspection;
    case VehicleSeed.fieldMaintenance:
      return l10n.vehicleFieldMaintenance;
    default:
      return fallback;
  }
}

/// Localizes the *display* of a built-in fuel option while the stored value
/// stays the canonical English token (so data remains consistent across
/// locales). Returns [value] unchanged for unknown options.
String localizedVehicleFuelOption(AppLocalizations l10n, String value) {
  switch (value) {
    case 'Petrol':
      return l10n.vehicleFuelPetrol;
    case 'Diesel':
      return l10n.vehicleFuelDiesel;
    case 'Electric':
      return l10n.vehicleFuelElectric;
    case 'Hybrid':
      return l10n.vehicleFuelHybrid;
    case 'Hydrogen':
      return l10n.vehicleFuelHydrogen;
    case 'Mixture':
      return l10n.vehicleFuelMixture;
    case 'LPG':
      return l10n.vehicleFuelLpg;
    case 'Other':
      return l10n.vehicleFuelOther;
    default:
      return value;
  }
}
