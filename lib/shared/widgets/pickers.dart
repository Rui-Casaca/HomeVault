import 'package:flutter/material.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';

/// A small pastel palette used by the simple color picker.
const List<String> kPastelPalette = [
  '#A8D8B9',
  '#A0C4FF',
  '#BDB2FF',
  '#FFC6FF',
  '#FFADAD',
  '#FFD6A5',
  '#FDFFB6',
  '#CAFFBF',
  '#9BF6FF',
  '#D7C0AE',
];

/// Minimal color picker storing a hex string. Full picker can come later.
class SimpleColorPicker extends StatelessWidget {
  const SimpleColorPicker({super.key, required this.value, required this.onChanged});

  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.sharedColor, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final hex in kPastelPalette)
              GestureDetector(
                onTap: () => onChanged(hex),
                child: CircleAvatar(
                  backgroundColor: _parse(hex),
                  radius: 18,
                  child: value == hex
                      ? const Icon(Icons.check, size: 18, color: Colors.black54)
                      : null,
                ),
              ),
            GestureDetector(
              onTap: () => onChanged(null),
              child: const CircleAvatar(
                radius: 18,
                child: Icon(Icons.clear, size: 18),
              ),
            ),
          ],
        ),
      ],
    );
  }

  static Color _parse(String hex) {
    final cleaned = hex.replaceAll('#', '');
    return Color(int.parse('FF$cleaned', radix: 16));
  }
}

/// Parses a stored hex string into a [Color], or returns null.
Color? colorFromHex(String? hex) {
  if (hex == null || hex.isEmpty) return null;
  final cleaned = hex.replaceAll('#', '');
  if (cleaned.length != 6) return null;
  return Color(int.parse('FF$cleaned', radix: 16));
}

/// Curated set of selectable Material icons. The map key is the stable string
/// persisted in the database (so the choice survives across app versions); the
/// value is the const [IconData] resolved at render time. All values are const
/// literals, keeping release-build icon tree-shaking intact.
const Map<String, IconData> kSelectableIcons = {
  // Homes / places
  'home': Icons.home_outlined,
  'house': Icons.house_outlined,
  'apartment': Icons.apartment_outlined,
  'villa': Icons.villa_outlined,
  'cottage': Icons.cottage_outlined,
  'warehouse': Icons.warehouse_outlined,
  'store': Icons.storefront_outlined,
  'cabin': Icons.cabin_outlined,
  // Rooms
  'bed': Icons.bed_outlined,
  'kitchen': Icons.kitchen_outlined,
  'bathroom': Icons.bathtub_outlined,
  'shower': Icons.shower_outlined,
  'living': Icons.weekend_outlined,
  'dining': Icons.dining_outlined,
  'office': Icons.chair_alt_outlined,
  'garage': Icons.garage_outlined,
  'stairs': Icons.stairs_outlined,
  'balcony': Icons.balcony_outlined,
  'door': Icons.door_front_door_outlined,
  'crib': Icons.crib_outlined,
  'laundry': Icons.local_laundry_service_outlined,
  'yard': Icons.yard_outlined,
  // Items / categories
  'chair': Icons.chair_outlined,
  'table': Icons.table_restaurant_outlined,
  'tv': Icons.tv_outlined,
  'computer': Icons.computer_outlined,
  'laptop': Icons.laptop_outlined,
  'phone': Icons.smartphone_outlined,
  'speaker': Icons.speaker_outlined,
  'router': Icons.router_outlined,
  'camera': Icons.photo_camera_outlined,
  'gamepad': Icons.sports_esports_outlined,
  'lightbulb': Icons.lightbulb_outline,
  'fridge': Icons.kitchen_outlined,
  'microwave': Icons.microwave_outlined,
  'washer': Icons.local_laundry_service_outlined,
  'tools': Icons.handyman_outlined,
  'build': Icons.build_outlined,
  'plumbing': Icons.plumbing_outlined,
  'electrical': Icons.electrical_services_outlined,
  'book': Icons.menu_book_outlined,
  'documents': Icons.description_outlined,
  'checkroom': Icons.checkroom_outlined,
  'toys': Icons.toys_outlined,
  'sports': Icons.fitness_center_outlined,
  'bike': Icons.pedal_bike_outlined,
  'plant': Icons.local_florist_outlined,
  'kitchenware': Icons.restaurant_outlined,
  'decoration': Icons.celebration_outlined,
  'watch': Icons.watch_outlined,
  'jewelry': Icons.diamond_outlined,
  'music': Icons.music_note_outlined,
  'pet': Icons.pets_outlined,
  'medical': Icons.medical_services_outlined,
  // Vehicles
  'car': Icons.directions_car_outlined,
  'motorcycle': Icons.two_wheeler_outlined,
  'truck': Icons.local_shipping_outlined,
  'van': Icons.airport_shuttle_outlined,
  'boat': Icons.directions_boat_outlined,
  'bicycle': Icons.directions_bike_outlined,
  'scooter': Icons.electric_scooter_outlined,
  // Generic
  'category': Icons.category_outlined,
  'star': Icons.star_outline,
  'favorite': Icons.favorite_outline,
  'label': Icons.label_outline,
  'box': Icons.inventory_2_outlined,
};

/// Resolves a persisted icon name to its [IconData], or null when unknown/unset.
IconData? iconFromName(String? name) {
  if (name == null || name.isEmpty) return null;
  return kSelectableIcons[name];
}

/// Grid-based picker that stores the chosen icon's stable string key. Includes a
/// "none" option to clear the selection.
class IconPicker extends StatelessWidget {
  const IconPicker({super.key, required this.value, required this.onChanged});

  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.sharedIcon, style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _IconChoice(
              selected: value == null || value!.isEmpty,
              onTap: () => onChanged(null),
              child: const Icon(Icons.block, size: 20),
            ),
            for (final entry in kSelectableIcons.entries)
              _IconChoice(
                selected: value == entry.key,
                onTap: () => onChanged(entry.key),
                child: Icon(entry.value, size: 20),
              ),
          ],
        ),
      ],
    );
  }
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.primaryContainer
              : theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: IconTheme(
          data: IconThemeData(
            color: selected
                ? theme.colorScheme.onPrimaryContainer
                : theme.colorScheme.onSurfaceVariant,
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}
