import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/state/profile_notifier.dart';

Future<void> showDietaryPrefsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.cream,
    builder: (ctx) => const _DietaryPrefsSheet(),
  );
}

class _DietaryPrefsSheet extends ConsumerStatefulWidget {
  const _DietaryPrefsSheet();

  @override
  ConsumerState<_DietaryPrefsSheet> createState() => _DietaryPrefsSheetState();
}

class _DietaryPrefsSheetState extends ConsumerState<_DietaryPrefsSheet> {
  static const _spiceLevels = ['Mild', 'Medium', 'Spicy'];
  static const _commonAllergens = [
    'Dairy',
    'Gluten',
    'Tree Nuts',
    'Soy',
    'Sesame',
    'Shellfish',
    'Eggs',
  ];

  late bool _vegOnly;
  late bool _veganOnly;
  late bool _jainFriendly;
  late bool _glutenFree;
  late String _spiceLevel;
  late Set<String> _allergens;

  @override
  void initState() {
    super.initState();
    final current = ref.read(profileProvider).dietaryPreferences;
    _vegOnly = current.vegOnly;
    _veganOnly = current.veganOnly;
    _jainFriendly = current.jainFriendly;
    _glutenFree = current.glutenFree;
    _spiceLevel = current.spiceLevel;
    _allergens = {...current.allergens};
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        MediaQuery.paddingOf(context).bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.oatDark,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Dietary Preferences & Allergens',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            const Text(
              'Applied automatically to kitchen notes & meal plan curation.',
              style: TextStyle(fontSize: 12.5, color: AppColors.inkSecondary),
            ),
            const SizedBox(height: 14),
            Material(
              color: AppColors.surface,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: AppColors.border),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Vegetarian Only'),
                    activeThumbColor: AppColors.veg,
                    value: _vegOnly || _veganOnly,
                    onChanged: _veganOnly
                        ? null
                        : (v) => setState(() => _vegOnly = v),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text('Plant-Based / Vegan'),
                    activeThumbColor: AppColors.veg,
                    value: _veganOnly,
                    onChanged: (v) => setState(() {
                      _veganOnly = v;
                      if (v) _vegOnly = true;
                    }),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text('Jain-Friendly (No Onion / Garlic)'),
                    activeThumbColor: AppColors.forest,
                    value: _jainFriendly,
                    onChanged: (v) => setState(() => _jainFriendly = v),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text('Gluten-Free Preference'),
                    activeThumbColor: AppColors.forest,
                    value: _glutenFree,
                    onChanged: (v) => setState(() => _glutenFree = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Default Spice Level',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _spiceLevels.map((lvl) {
                return ChoiceChip(
                  label: Text(lvl),
                  selected: _spiceLevel == lvl,
                  onSelected: (_) => setState(() => _spiceLevel = lvl),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text(
              'Allergens to Flag',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _commonAllergens.map((alg) {
                final selected = _allergens.contains(alg);
                return FilterChip(
                  label: Text(alg),
                  selected: selected,
                  checkmarkColor: Colors.white,
                  onSelected: (v) => setState(() {
                    if (v) {
                      _allergens.add(alg);
                    } else {
                      _allergens.remove(alg);
                    }
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final current = ref.read(profileProvider).dietaryPreferences;
                  ref.read(profileProvider.notifier).updateDietaryPreferences(
                        current.copyWith(
                          vegOnly: _vegOnly,
                          veganOnly: _veganOnly,
                          jainFriendly: _jainFriendly,
                          glutenFree: _glutenFree,
                          spiceLevel: _spiceLevel,
                          allergens: _allergens.toList(),
                        ),
                      );
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Dietary preferences updated')),
                  );
                },
                child: const Text('Save Preferences'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
