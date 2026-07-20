/// Strongly-typed enums backed by stable string values stored in the database.
library;

enum ItemCondition {
  newCondition('new', 'New'),
  good('good', 'Good'),
  used('used', 'Used'),
  needsRepair('needs_repair', 'Needs repair'),
  damaged('damaged', 'Damaged'),
  unknown('unknown', 'Unknown');

  const ItemCondition(this.value, this.label);

  final String value;
  final String label;

  static ItemCondition? fromValue(String? value) {
    if (value == null) return null;
    for (final c in ItemCondition.values) {
      if (c.value == value) return c;
    }
    return null;
  }
}

enum ItemMaterial {
  metal('metal', 'Metal'),
  wood('wood', 'Wood'),
  plastic('plastic', 'Plastic'),
  rubber('rubber', 'Rubber'),
  glass('glass', 'Glass'),
  ceramic('ceramic', 'Ceramic'),
  fabric('fabric', 'Fabric'),
  leather('leather', 'Leather'),
  paper('paper', 'Paper'),
  stone('stone', 'Stone'),
  concrete('concrete', 'Concrete'),
  composite('composite', 'Composite'),
  other('other', 'Other');

  const ItemMaterial(this.value, this.label);
  final String value;
  final String label;

  static ItemMaterial? fromValue(String? value) {
    if (value == null) return null;
    for (final m in ItemMaterial.values) {
      if (m.value == value) return m;
    }
    return null;
  }
}

enum CustomFieldScope {
  category('category'),
  subcategory('subcategory'),
  item('item');

  const CustomFieldScope(this.value);

  final String value;

  static CustomFieldScope fromValue(String value) =>
      CustomFieldScope.values.firstWhere((s) => s.value == value);
}

enum CustomFieldType {
  text('text', 'Text'),
  longText('long_text', 'Long text'),
  integer('integer', 'Integer'),
  decimal('decimal', 'Decimal'),
  currency('currency', 'Currency'),
  date('date', 'Date'),
  boolean('boolean', 'Yes / No'),
  singleSelect('single_select', 'Single select'),
  multiSelect('multi_select', 'Multi select'),
  barcode('barcode', 'Barcode'),
  url('url', 'URL'),
  dimensions('dimensions', 'Dimensions'),
  weight('weight', 'Weight');

  const CustomFieldType(this.value, this.label);

  final String value;
  final String label;

  static CustomFieldType fromValue(String value) =>
      CustomFieldType.values.firstWhere((t) => t.value == value,
          orElse: () => CustomFieldType.text);
}
