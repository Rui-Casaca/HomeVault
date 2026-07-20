import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';

import '../../../app/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/daos/items_dao.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../categories/data/categories_repository.dart';
import '../../homes/data/homes_repository.dart';
import '../../items/data/items_repository.dart';
import '../../items/presentation/item_tile.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _query = TextEditingController();
  String? _homeId;
  String? _categoryId;
  String? _condition;
  ItemSort _sort = ItemSort.recentlyUpdated;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  ItemFilter get _filter => ItemFilter(
        query: _query.text,
        homeId: _homeId,
        categoryId: _categoryId,
        condition: _condition,
        sort: _sort,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final homes = ref.watch(homesListProvider).value ?? const <Home>[];
    final categories =
        ref.watch(categoriesListProvider).value ?? const <Category>[];
    final results = ref.watch(filteredItemsProvider(_filter));

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.commonSearch),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            tooltip: l10n.searchScanQr,
            onPressed: () => context.push('/scanner'),
          ),
          IconButton(
            icon: const Icon(Icons.barcode_reader),
            tooltip: l10n.searchByBarcode,
            onPressed: _searchByBarcode,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacingM),
            child: TextField(
              controller: _query,
              decoration: InputDecoration(
                hintText: l10n.searchHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(() => _query.clear()),
                      ),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.spacingM),
            child: Row(
              children: [
                _filterChip<String?>(
                  label: l10n.searchHomeFilter,
                  value: _homeId,
                  options: {
                    null: l10n.searchAllHomes,
                    for (final h in homes) h.id: h.name,
                  },
                  onSelected: (v) => setState(() => _homeId = v),
                ),
                const SizedBox(width: 8),
                _filterChip<String?>(
                  label: l10n.searchCategoryFilter,
                  value: _categoryId,
                  options: {
                    null: l10n.searchAllCategories,
                    for (final c in categories) c.id: c.name,
                  },
                  onSelected: (v) => setState(() => _categoryId = v),
                ),
                const SizedBox(width: 8),
                _filterChip<String?>(
                  label: l10n.searchConditionFilter,
                  value: _condition,
                  options: {
                    null: l10n.searchAnyCondition,
                    for (final c in ItemCondition.values)
                      c.value: _conditionLabel(l10n, c),
                  },
                  onSelected: (v) => setState(() => _condition = v),
                ),
                const SizedBox(width: 8),
                _filterChip<ItemSort>(
                  label: l10n.searchSortFilter,
                  value: _sort,
                  options: {
                    ItemSort.recentlyUpdated: l10n.searchSortRecentlyUpdated,
                    ItemSort.nameAz: l10n.searchSortNameAz,
                    ItemSort.category: l10n.searchSortCategory,
                    ItemSort.estimatedValue: l10n.searchSortEstimatedValue,
                  },
                  onSelected: (v) =>
                      setState(() => _sort = v ?? ItemSort.recentlyUpdated),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppConstants.spacingS),
          Expanded(
            child: AsyncValueView(
              value: results,
              data: (list) {
                if (list.isEmpty) {
                  return EmptyState(
                    title: l10n.searchNoItemsFound,
                    message: l10n.searchTryChangingSearchFilters,
                    icon: Icons.search_off,
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 24),
                  itemCount: list.length,
                  itemBuilder: (_, i) => ItemTile(item: list[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }


  String _conditionLabel(AppLocalizations l10n, ItemCondition condition) {
    return switch (condition) {
      ItemCondition.newCondition => l10n.searchConditionNew,
      ItemCondition.good => l10n.searchConditionGood,
      ItemCondition.used => l10n.searchConditionUsed,
      ItemCondition.needsRepair => l10n.searchConditionNeedsRepair,
      ItemCondition.damaged => l10n.searchConditionDamaged,
      ItemCondition.unknown => l10n.searchConditionUnknown,
    };
  }

  Future<void> _searchByBarcode() async {
    final value = await context.push<String>('/scanner?mode=barcode');
    if (value != null && value.isNotEmpty && mounted) {
      setState(() {
        _query.text = value;
      });
    }
  }

  Widget _filterChip<T>({
    required String label,
    required T value,
    required Map<T, String> options,
    required ValueChanged<T?> onSelected,
  }) {
    final selectedLabel = options[value] ?? label;
    return PopupMenuButton<T>(
      onSelected: onSelected,
      itemBuilder: (_) => options.entries
          .map((e) => PopupMenuItem<T>(value: e.key, child: Text(e.value)))
          .toList(),
      child: Chip(
        label: Text(selectedLabel),
        avatar: const Icon(Icons.arrow_drop_down, size: 18),
      ),
    );
  }
}
