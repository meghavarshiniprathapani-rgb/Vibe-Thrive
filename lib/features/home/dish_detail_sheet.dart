import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/menu_item.dart';
import '../../shared/state/cart_notifier.dart';
import '../../shared/widgets/food_image.dart';
import '../../shared/widgets/macro_pill.dart';
import '../../shared/widgets/veg_badge.dart';

Future<void> showDishDetailSheet(BuildContext context, MenuItem item) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _DishDetailSheet(item: item),
  );
}

class _DishDetailSheet extends ConsumerStatefulWidget {
  const _DishDetailSheet({required this.item});

  final MenuItem item;

  @override
  ConsumerState<_DishDetailSheet> createState() => _DishDetailSheetState();
}

class _DishDetailSheetState extends ConsumerState<_DishDetailSheet> {
  final Map<String, Set<String>> _selections = {};
  final TextEditingController _noteController = TextEditingController();
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    for (final group in widget.item.customizationGroups) {
      final defaults =
          group.options.where((o) => o.isDefault).map((o) => o.id).toSet();
      if (defaults.isEmpty && group.isRequired && group.options.isNotEmpty) {
        defaults.add(group.options.first.id);
      }
      _selections[group.id] = defaults;
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  List<CustomizationOption> get _selectedOptions {
    final result = <CustomizationOption>[];
    for (final group in widget.item.customizationGroups) {
      final ids = _selections[group.id] ?? {};
      for (final option in group.options) {
        if (ids.contains(option.id)) {
          result.add(option);
        }
      }
    }
    return result;
  }

  double get _unitPrice {
    final delta = _selectedOptions.fold<double>(0, (s, o) => s + o.priceDelta);
    return widget.item.price + delta;
  }

  int get _effectiveCalories {
    final delta = _selectedOptions.fold<int>(0, (s, o) => s + o.calorieDelta);
    return widget.item.nutrition.calories + delta;
  }

  int get _effectiveProtein {
    final delta = _selectedOptions.fold<int>(0, (s, o) => s + o.proteinDelta);
    return widget.item.nutrition.proteinGrams + delta;
  }

  void _toggleOption(CustomizationGroup group, CustomizationOption option) {
    setState(() {
      final current = {...(_selections[group.id] ?? <String>{})};
      if (group.maxSelections == 1) {
        current
          ..clear()
          ..add(option.id);
      } else {
        if (current.contains(option.id)) {
          current.remove(option.id);
        } else if (current.length < group.maxSelections) {
          current.add(option.id);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'You can select up to ${group.maxSelections} options in ${group.title}',
              ),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
      _selections[group.id] = current;
    });
  }

  void _addToCart() {
    ref.read(cartProvider.notifier).addItem(
          widget.item,
          quantity: _quantity,
          selectedOptions: _selectedOptions,
          kitchenNote: _noteController.text,
        );
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added $_quantity × ${widget.item.name} to cart'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.9;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: const BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      FoodImage(
                        assetPath: item.imageAsset,
                        width: double.infinity,
                        height: 240,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(28),
                        ),
                      ),
                      Positioned(
                        top: 10,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Container(
                            width: 44,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 16,
                        right: 16,
                        child: CircleAvatar(
                          backgroundColor: Colors.black.withValues(alpha: 0.45),
                          child: IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(
                              Icons.close_rounded,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 12,
                        left: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                color: AppColors.warning,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${item.rating} (${item.ratingCount})',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            VegBadge(isVeg: item.isVeg, size: 16),
                            const SizedBox(width: 8),
                            MacroPill(
                              label: '${item.prepTimeMinutes} min',
                              icon: Icons.schedule_rounded,
                            ),
                            const SizedBox(width: 6),
                            if (item.tags.isNotEmpty)
                              MacroPill(
                                label: item.tags.first.label,
                                backgroundColor: AppColors.forestMuted,
                                foregroundColor: AppColors.forest,
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          item.name,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item.description,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 16),
                        _NutritionCard(
                          calories: _effectiveCalories,
                          protein: _effectiveProtein,
                          carbs: item.nutrition.carbsGrams,
                          fat: item.nutrition.fatGrams,
                          fiber: item.nutrition.fiberGrams,
                        ),
                        if (item.allergens.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(
                            'Contains: ${item.allergens.join(', ')}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.inkTertiary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        for (final group in item.customizationGroups) ...[
                          const SizedBox(height: 22),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                group.title,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                group.isRequired
                                    ? 'Required'
                                    : 'Up to ${group.maxSelections}',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: group.isRequired
                                      ? AppColors.terracotta
                                      : AppColors.inkTertiary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              children: [
                                for (var i = 0; i < group.options.length; i++) ...[
                                  if (i > 0) const Divider(height: 1, indent: 16),
                                  _OptionRow(
                                    option: group.options[i],
                                    isSelected: (_selections[group.id] ?? {})
                                        .contains(group.options[i].id),
                                    isRadio: group.maxSelections == 1,
                                    onTap: () =>
                                        _toggleOption(group, group.options[i]),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 22),
                        Text(
                          'Cooking Instructions (Optional)',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _noteController,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            hintText: 'e.g., Less oil, dressing on the side, no onions',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(
              20,
              14,
              20,
              MediaQuery.paddingOf(context).bottom + 14,
            ),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.oat,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: _quantity > 1
                            ? () => setState(() => _quantity--)
                            : null,
                        icon: const Icon(Icons.remove_rounded, size: 18),
                      ),
                      Text(
                        '$_quantity',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                      IconButton(
                        onPressed: () => setState(() => _quantity++),
                        icon: const Icon(Icons.add_rounded, size: 18),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _addToCart,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.forest,
                      ),
                      child: Text(
                        'Add · ${AppFormatters.inr(_unitPrice * _quantity)}',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NutritionCard extends StatelessWidget {
  const _NutritionCard({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
  });

  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final int fiber;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _MacroStat(label: 'Calories', value: '$calories', unit: 'kcal', highlight: true),
          _MacroStat(label: 'Protein', value: '$protein', unit: 'g', highlight: true),
          _MacroStat(label: 'Carbs', value: '$carbs', unit: 'g'),
          _MacroStat(label: 'Fat', value: '$fat', unit: 'g'),
          _MacroStat(label: 'Fiber', value: '$fiber', unit: 'g'),
        ],
      ),
    );
  }
}

class _MacroStat extends StatelessWidget {
  const _MacroStat({
    required this.label,
    required this.value,
    required this.unit,
    this.highlight = false,
  });

  final String label;
  final String value;
  final String unit;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        RichText(
          text: TextSpan(
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: highlight ? AppColors.forest : AppColors.ink,
            ),
            children: [
              TextSpan(text: value),
              TextSpan(
                text: unit,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.inkTertiary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.inkSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.option,
    required this.isSelected,
    required this.isRadio,
    required this.onTap,
  });

  final CustomizationOption option;
  final bool isSelected;
  final bool isRadio;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final extra = option.priceDelta > 0
        ? '+${AppFormatters.inr(option.priceDelta)}'
        : 'Included';
    final subParts = <String>[];
    if (option.proteinDelta > 0) subParts.add('+${option.proteinDelta}g protein');
    if (option.calorieDelta != 0) {
      final sign = option.calorieDelta > 0 ? '+' : '';
      subParts.add('$sign${option.calorieDelta} kcal');
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Icon(
              isRadio
                  ? (isSelected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded)
                  : (isSelected
                      ? Icons.check_box_rounded
                      : Icons.check_box_outline_blank_rounded),
              color: isSelected ? AppColors.forest : AppColors.inkTertiary,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.label,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: AppColors.ink,
                    ),
                  ),
                  if (subParts.isNotEmpty)
                    Text(
                      subParts.join(' · '),
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.inkTertiary,
                      ),
                    ),
                ],
              ),
            ),
            Text(
              extra,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: option.priceDelta > 0
                    ? AppColors.ink
                    : AppColors.inkTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
