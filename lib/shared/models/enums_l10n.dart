import 'enums.dart';
import '../../l10n/gen/app_localizations.dart';

/// Localized display labels for database-backed enums. The enum `value` stays
/// stable (stored in SQLite); only the human-readable label is translated.
extension ItemConditionL10n on ItemCondition {
  String localizedLabel(AppLocalizations l10n) {
    switch (this) {
      case ItemCondition.newCondition:
        return l10n.conditionNew;
      case ItemCondition.good:
        return l10n.conditionGood;
      case ItemCondition.used:
        return l10n.conditionUsed;
      case ItemCondition.needsRepair:
        return l10n.conditionNeedsRepair;
      case ItemCondition.damaged:
        return l10n.conditionDamaged;
      case ItemCondition.unknown:
        return l10n.conditionUnknown;
    }
  }
}

extension ItemMaterialL10n on ItemMaterial {
  String localizedLabel(AppLocalizations l10n) {
    switch (this) {
      case ItemMaterial.metal:
        return l10n.materialMetal;
      case ItemMaterial.wood:
        return l10n.materialWood;
      case ItemMaterial.plastic:
        return l10n.materialPlastic;
      case ItemMaterial.rubber:
        return l10n.materialRubber;
      case ItemMaterial.glass:
        return l10n.materialGlass;
      case ItemMaterial.ceramic:
        return l10n.materialCeramic;
      case ItemMaterial.fabric:
        return l10n.materialFabric;
      case ItemMaterial.leather:
        return l10n.materialLeather;
      case ItemMaterial.paper:
        return l10n.materialPaper;
      case ItemMaterial.stone:
        return l10n.materialStone;
      case ItemMaterial.concrete:
        return l10n.materialConcrete;
      case ItemMaterial.composite:
        return l10n.materialComposite;
      case ItemMaterial.other:
        return l10n.materialOther;
    }
  }
}

extension CustomFieldTypeL10n on CustomFieldType {
  String localizedLabel(AppLocalizations l10n) {
    switch (this) {
      case CustomFieldType.text:
        return l10n.fieldTypeText;
      case CustomFieldType.longText:
        return l10n.fieldTypeLongText;
      case CustomFieldType.integer:
        return l10n.fieldTypeInteger;
      case CustomFieldType.decimal:
        return l10n.fieldTypeDecimal;
      case CustomFieldType.currency:
        return l10n.fieldTypeCurrency;
      case CustomFieldType.date:
        return l10n.fieldTypeDate;
      case CustomFieldType.boolean:
        return l10n.fieldTypeBoolean;
      case CustomFieldType.singleSelect:
        return l10n.fieldTypeSingleSelect;
      case CustomFieldType.multiSelect:
        return l10n.fieldTypeMultiSelect;
      case CustomFieldType.barcode:
        return l10n.fieldTypeBarcode;
      case CustomFieldType.url:
        return l10n.fieldTypeUrl;
      case CustomFieldType.dimensions:
        return l10n.fieldTypeDimensions;
      case CustomFieldType.weight:
        return l10n.fieldTypeWeight;
    }
  }
}
