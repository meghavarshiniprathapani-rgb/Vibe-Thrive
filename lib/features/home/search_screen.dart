import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/menu_item.dart';
import '../../shared/state/app_providers.dart';
import '../../shared/state/cart_notifier.dart';
import '../../shared/widgets/food_image.dart';
import '../../shared/widgets/macro_pill.dart';
import '../../shared/widgets/quantity_stepper.dart';
import '../../shared/widgets/veg_badge.dart';
import 'dish_detail_sheet.dart';

enum _SortOption { recommended, priceLow, highestProtein, lowestCalories }

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';
  bool _vegOnly = false;
  _SortOption _sort = _SortOption.recommended;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<MenuItem> _filteredItems(List<MenuItem> all) {
    final q = _query.trim().toLowerCase();
    var list = all.where((item) {
      if (_vegOnly && !item.isVeg) return false;
      if (q.isEmpty) return true;
      return item.name.toLowerCase().contains(q) ||
          item.shortDescription.toLowerCase().contains(q) ||
          item.description.toLowerCase().contains(q) ||
          item.tags.any((t) => t.label.toLowerCase().contains(q));
    }).toList();

    switch (_sort) {
      case _SortOption.recommended:
        list.sort((a, b) => b.rating.compareTo(a.rating));
      case _SortOption.priceLow:
        list.sort((a, b) => a.price.compareTo(b.price));
      case _SortOption.highestProtein:
        list.sort(
          (a, b) => b.nutrition.proteinGrams.compareTo(a.nutrition.proteinGrams),
        );
      case _SortOption.lowestCalories:
        list.sort(
          (a, b) => a.nutrition.calories.compareTo(b.nutrition.calories),
        );
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final allItems = ref.watch(menuItemsProvider);
    final results = _filteredItems(allItems);
    final cart = ref.watch(cartProvider);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: TextField(
            controller: _controller,
            autofocus: true,
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'Search bowls, paneer, protein, wraps...',
              filled: true,
              fillColor: AppColors.surface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () {
                        _controller.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Pure Veg'),
                  selected: _vegOnly,
                  checkmarkColor: Colors.white,
                  onSelected: (v) => setState(() => _vegOnly = v),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Top Rated'),
                  selected: _sort == _SortOption.recommended,
                  onSelected: (_) =>
                      setState(() => _sort = _SortOption.recommended),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('High Protein'),
                  selected: _sort == _SortOption.highestProtein,
                  onSelected: (_) =>
                      setState(() => _sort = _SortOption.highestProtein),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Price: Low'),
                  selected: _sort == _SortOption.priceLow,
                  onSelected: (_) =>
                      setState(() => _sort = _SortOption.priceLow),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Lightest'),
                  selected: _sort == _SortOption.lowestCalories,
                  onSelected: (_) =>
                      setState(() => _sort = _SortOption.lowestCalories),
                ),
              ],
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.search_off_rounded,
                          size: 48,
                          color: AppColors.inkTertiary,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No dishes match "$_query"',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Try searching "paneer", "thali", or "tofu"',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                    itemCount: results.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = results[index];
                      final qty = cart.quantityForDish(item.id);
                      return InkWell(
                        onTap: () => showDishDetailSheet(context, item),
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              FoodImage(
                                assetPath: item.imageAsset,
                                width: 88,
                                height: 88,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        VegBadge(isVeg: item.isVeg, size: 13),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            item.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item.shortDescription,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        MacroPill(
                                          label:
                                              '${item.nutrition.proteinGrams}g P',
                                          backgroundColor:
                                              AppColors.forestMuted,
                                          foregroundColor: AppColors.forest,
                                        ),
                                        const SizedBox(width: 6),
                                        MacroPill(
                                          label:
                                              '${item.nutrition.calories} kcal',
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          AppFormatters.inr(item.price),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 15,
                                          ),
                                        ),
                                        QuantityStepper(
                                          quantity: qty,
                                          compact: true,
                                          onAdd: () => ref
                                              .read(cartProvider.notifier)
                                              .addItem(item),
                                          onRemove: () => ref
                                              .read(cartProvider.notifier)
                                              .decrementDish(item.id),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
