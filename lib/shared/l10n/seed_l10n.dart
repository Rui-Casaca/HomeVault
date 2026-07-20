import 'package:homevault/l10n/gen/app_localizations.dart';

import '../../features/vehicles/vehicle_seed.dart';

/// Localizes the display name of a built-in (system) category. Definitions are
/// stored once in English in the database; only the label shown to the user is
/// translated. User-created categories (or unknown names) are returned as-is.
String localizedSeedCategoryName(
  AppLocalizations l10n,
  String name, {
  bool isSystemDefault = true,
}) {
  if (!isSystemDefault) return name;
  switch (name) {
    case 'Furniture':
      return l10n.seedCatFurniture;
    case 'Appliances':
      return l10n.seedCatAppliances;
    case 'Electronics':
      return l10n.seedCatElectronics;
    case 'Tools':
      return l10n.seedCatTools;
    case 'Decoration':
      return l10n.seedCatDecoration;
    case 'Kitchen':
      return l10n.seedCatKitchen;
    case 'Clothing and Textiles':
      return l10n.seedCatClothing;
    case 'Documents':
      return l10n.seedCatDocuments;
    case 'Garden':
      return l10n.seedCatGarden;
    case 'Sports Equipment':
      return l10n.seedCatSports;
    case 'Toys':
      return l10n.seedCatToys;
    case 'Other':
      return l10n.seedCatOther;
    case VehicleSeed.categoryName:
      return l10n.vehicleCategoryName;
    default:
      return name;
  }
}

/// Localizes the display name of a built-in (system) subcategory. Same contract
/// as [localizedSeedCategoryName].
String localizedSeedSubcategoryName(
  AppLocalizations l10n,
  String name, {
  bool isSystemDefault = true,
}) {
  if (!isSystemDefault) return name;
  switch (name) {
    case 'Sofa':
      return l10n.seedSubSofa;
    case 'Table':
      return l10n.seedSubTable;
    case 'Chair':
      return l10n.seedSubChair;
    case 'Bed':
      return l10n.seedSubBed;
    case 'Wardrobe':
      return l10n.seedSubWardrobe;
    case 'Refrigerator':
      return l10n.seedSubRefrigerator;
    case 'Washing Machine':
      return l10n.seedSubWashingMachine;
    case 'Dishwasher':
      return l10n.seedSubDishwasher;
    case 'Microwave':
      return l10n.seedSubMicrowave;
    case 'Coffee Machine':
      return l10n.seedSubCoffeeMachine;
    case 'Television':
      return l10n.seedSubTelevision;
    case 'Computer':
      return l10n.seedSubComputer;
    case 'Router':
      return l10n.seedSubRouter;
    case 'Console':
      return l10n.seedSubConsole;
    case 'Speaker':
      return l10n.seedSubSpeaker;
    case 'Drill':
      return l10n.seedSubDrill;
    case 'Screwdriver':
      return l10n.seedSubScrewdriver;
    case 'Hammer':
      return l10n.seedSubHammer;
    case 'Saw':
      return l10n.seedSubSaw;
    case 'Measuring Tool':
      return l10n.seedSubMeasuringTool;
    case 'Light passenger vehicle':
      return l10n.seedSubVehLightPassenger;
    case 'Light goods vehicle':
      return l10n.seedSubVehLightGoods;
    case 'Light mixed-use vehicle':
      return l10n.seedSubVehLightMixed;
    case 'Motorcycle':
      return l10n.seedSubVehMotorcycle;
    case 'Bicycle':
      return l10n.seedSubVehBicycle;
    case 'Heavy goods vehicle':
      return l10n.seedSubVehHeavyGoods;
    case 'Heavy passenger vehicle':
      return l10n.seedSubVehHeavyPassenger;
    case 'Trailer':
      return l10n.seedSubVehTrailer;
    case 'Caravan':
      return l10n.seedSubVehCaravan;
    case 'Utility trailer':
      return l10n.seedSubVehUtilityTrailer;
    case 'Scooter':
      return l10n.seedSubVehScooter;
    case 'Quadricycle':
      return l10n.seedSubVehQuadricycle;
    case 'Tricycle':
      return l10n.seedSubVehTricycle;
    default:
      return name;
  }
}
