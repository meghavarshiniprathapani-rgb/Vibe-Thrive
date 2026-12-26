import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/menu_item.dart';
import '../../domain/models/subscription.dart';
import '../../shared/state/app_providers.dart';
import '../../shared/state/cart_notifier.dart';
import '../../shared/state/profile_notifier.dart';
import '../../shared/state/subscription_notifier.dart';
import '../../shared/widgets/food_image.dart';
import '../../shared/widgets/macro_pill.dart';
import '../../shared/widgets/quantity_stepper.dart';
import '../../shared/widgets/veg_badge.dart';
import '../cart/address_sheet.dart';
import '../subscriptions/widgets/plan_builder_view.dart';
import 'dish_detail_sheet.dart';

enum _HomePageTab { orders, subscriptionPlans }

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final PageController _bannerController = PageController(viewportFraction: 0.92);
  int _activeBannerIndex = 0;
  _HomePageTab _activePage = _HomePageTab.orders;
  MenuCategory? _selectedCategory;
  PlanDuration _selectedPlanTier = PlanDuration.weekly;

  @override
  void dispose() {
    _bannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final cartEmpty = ref.watch(cartProvider.select((c) => c.isEmpty));

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Shared Persistent Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => showAddressSheet(context),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.location_on_rounded,
                                  color: AppColors.terracotta,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    profile.defaultAddress.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                ),
                                const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 20,
                                  color: AppColors.ink,
                                ),
                              ],
                            ),
                            Text(
                              '${profile.defaultAddress.area} · ${profile.defaultAddress.addressLine}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.inkSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.forestMuted,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: AppColors.veg,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Text(
                          'Open',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppColors.forest,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Greeting + 2-Page Switcher (Orders | Subscription Plans)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Good afternoon, ${profile.firstName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.oat,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _HomeSegmentButton(
                            icon: Icons.restaurant_menu_rounded,
                            label: 'Orders',
                            selected: _activePage == _HomePageTab.orders,
                            onTap: () => setState(
                              () => _activePage = _HomePageTab.orders,
                            ),
                          ),
                        ),
                        Expanded(
                          child: _HomeSegmentButton(
                            icon: Icons.calendar_month_rounded,
                            label: 'Subscription Plans',
                            selected:
                                _activePage == _HomePageTab.subscriptionPlans,
                            onTap: () => setState(
                              () =>
                                  _activePage = _HomePageTab.subscriptionPlans,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: _activePage == _HomePageTab.orders
                    ? _buildOrdersPage(context, cartEmpty)
                    : _buildSubscriptionsPage(context, cartEmpty),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrdersPage(BuildContext context, bool cartEmpty) {
    final banners = ref.watch(promoBannersProvider);
    final allItems = ref.watch(menuItemsProvider);
    final selectedTag = ref.watch(selectedDietaryFilterProvider);
    final cart = ref.watch(cartProvider);

    final filteredItems = allItems.where((item) {
      if (selectedTag != null && !item.tags.contains(selectedTag)) return false;
      if (_selectedCategory != null && item.category != _selectedCategory) {
        return false;
      }
      return true;
    }).toList();

    final popularItems = allItems
        .where(
          (i) =>
              i.isPopular &&
              (selectedTag == null || i.tags.contains(selectedTag)),
        )
        .toList();

    final visibleCategories = _selectedCategory != null
        ? [_selectedCategory!]
        : MenuCategory.values;

    final filterChips = <DietaryTag?>[
      null,
      DietaryTag.veg,
      DietaryTag.highProtein,
      DietaryTag.vegan,
      DietaryTag.lowCarb,
      DietaryTag.glutenFree,
      DietaryTag.balanced,
    ];

    return CustomScrollView(
      key: const ValueKey('home-orders-page'),
      slivers: [
        // Search trigger
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: InkWell(
              onTap: () => context.push('/search'),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.search_rounded,
                      color: AppColors.inkTertiary,
                      size: 20,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Search bowls, soups, breads, chaats, desserts...',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.inkTertiary,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.tune_rounded,
                      color: AppColors.forest,
                      size: 19,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        // Promo Carousel
        SliverToBoxAdapter(
          child: Column(
            children: [
              SizedBox(
                height: 158,
                child: PageView.builder(
                  controller: _bannerController,
                  itemCount: banners.length,
                  onPageChanged: (index) =>
                      setState(() => _activeBannerIndex = index),
                  itemBuilder: (context, index) {
                    final banner = banners[index];
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: _PromoBannerCard(
                        banner: banner,
                        onTap: () {
                          if (banner.isSubscriptionBanner) {
                            setState(
                              () =>
                                  _activePage = _HomePageTab.subscriptionPlans,
                            );
                          } else if (banner.couponCode != null) {
                            final coupons = ref.read(availableCouponsProvider);
                            final match = coupons.firstWhere(
                              (c) => c.code == banner.couponCode,
                              orElse: () => coupons.first,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Code ${match.code}: ${match.description}',
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  banners.length,
                  (idx) => AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: idx == _activeBannerIndex ? 18 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: idx == _activeBannerIndex
                          ? AppColors.forest
                          : AppColors.oatDark,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        // Exact 8 Food Categories Grid
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Explore 8 Food Categories',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    if (_selectedCategory != null)
                      TextButton(
                        onPressed: () =>
                            setState(() => _selectedCategory = null),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                        ),
                        child: const Text(
                          'Show All',
                          style: TextStyle(
                            color: AppColors.terracotta,
                            fontWeight: FontWeight.w800,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: MenuCategory.values.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.74,
                  ),
                  itemBuilder: (context, index) {
                    final category = MenuCategory.values[index];
                    final isSelected = _selectedCategory == category;
                    return InkWell(
                      onTap: () => setState(() {
                        _selectedCategory = isSelected ? null : category;
                      }),
                      borderRadius: BorderRadius.circular(14),
                      child: Column(
                        children: [
                          Expanded(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.forest
                                      : AppColors.border,
                                  width: isSelected ? 2 : 1,
                                ),
                              ),
                              child: FoodImage(
                                assetPath: category.imageAsset,
                                width: double.infinity,
                                height: double.infinity,
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            category.label,
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              height: 1.15,
                              fontWeight: isSelected
                                  ? FontWeight.w800
                                  : FontWeight.w700,
                              color: isSelected
                                  ? AppColors.forest
                                  : AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        // Dietary Filter Chips
        SliverToBoxAdapter(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Row(
              children: filterChips.map((tag) {
                final isSelected = selectedTag == tag;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(tag?.label ?? 'All Dishes'),
                    selected: isSelected,
                    onSelected: (_) {
                      if (tag == null) {
                        ref
                            .read(selectedDietaryFilterProvider.notifier)
                            .clear();
                      } else {
                        ref
                            .read(selectedDietaryFilterProvider.notifier)
                            .select(tag);
                      }
                    },
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        // Customer Favourites
        if (_selectedCategory == null && popularItems.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Customer Favourites',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Most reordered',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 252,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: popularItems.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final item = popularItems[index];
                  return _PopularDishCard(
                    item: item,
                    quantity: cart.quantityForDish(item.id),
                    onTap: () => showDishDetailSheet(context, item),
                    onAdd: () => ref.read(cartProvider.notifier).addItem(item),
                    onRemove: () => ref
                        .read(cartProvider.notifier)
                        .decrementDish(item.id),
                  );
                },
              ),
            ),
          ),
        ],
        // Categorized Menu across all 8 food categories
        for (final category in visibleCategories)
          Builder(
            builder: (context) {
              final catItems = filteredItems
                  .where((i) => i.category == category)
                  .toList();
              if (catItems.isEmpty) {
                return const SliverToBoxAdapter(child: SizedBox.shrink());
              }
              return SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            category.icon,
                            size: 19,
                            color: AppColors.forest,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              category.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                          Text(
                            '${catItems.length}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        category.subtitle,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 10),
                      for (final item in catItems) ...[
                        _MenuRowCard(
                          item: item,
                          quantity: cart.quantityForDish(item.id),
                          onTap: () => showDishDetailSheet(context, item),
                          onAdd: () =>
                              ref.read(cartProvider.notifier).addItem(item),
                          onRemove: () => ref
                              .read(cartProvider.notifier)
                              .decrementDish(item.id),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        if (filteredItems.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(36),
              child: Column(
                children: [
                  const Icon(
                    Icons.no_meals_outlined,
                    size: 46,
                    color: AppColors.inkTertiary,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'No dishes match this filter',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() => _selectedCategory = null);
                      ref
                          .read(selectedDietaryFilterProvider.notifier)
                          .clear();
                    },
                    child: const Text('Reset Filters'),
                  ),
                ],
              ),
            ),
          ),
        SliverToBoxAdapter(child: SizedBox(height: cartEmpty ? 28 : 96)),
      ],
    );
  }

  Widget _buildSubscriptionsPage(BuildContext context, bool cartEmpty) {
    final activeSub = ref.watch(subscriptionProvider);

    return Column(
      key: const ValueKey('home-plans-page'),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
          child: Row(
            children: PlanDuration.values.map((tier) {
              final selected = _selectedPlanTier == tier;
              final badge = switch (tier) {
                PlanDuration.daily => 'TRIAL',
                PlanDuration.weekly => '10% OFF',
                PlanDuration.monthly => '22% OFF',
              };
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: tier == PlanDuration.monthly ? 0 : 8,
                  ),
                  child: InkWell(
                    onTap: () => setState(() => _selectedPlanTier = tier),
                    borderRadius: BorderRadius.circular(14),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 6,
                      ),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.forest : AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected ? AppColors.forest : AppColors.border,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            badge,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: selected
                                  ? AppColors.terracottaLight
                                  : AppColors.terracotta,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tier.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: selected ? Colors.white : AppColors.ink,
                            ),
                          ),
                          Text(
                            tier.days == 1 ? '1 day' : '${tier.days} days',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              color: selected
                                  ? Colors.white70
                                  : AppColors.inkSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        if (activeSub != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
            child: _ActivePlanStrip(
              subscription: activeSub,
              onTap: () => context.go('/subscriptions'),
            ),
          ),
        Expanded(
          child: PlanBuilderView(
            initialDuration: _selectedPlanTier,
            bottomPadding: cartEmpty ? 28 : 96,
            onPlanActivated: () => context.go('/subscriptions'),
          ),
        ),
      ],
    );
  }
}

class _HomeSegmentButton extends StatelessWidget {
  const _HomeSegmentButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.forest : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? Colors.white : AppColors.inkSecondary,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                  color: selected ? Colors.white : AppColors.inkSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PromoBannerCard extends StatelessWidget {
  const _PromoBannerCard({
    required this.banner,
    required this.onTap,
  });

  final PromoBanner banner;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(banner.imageAsset, fit: BoxFit.cover),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    AppColors.forestDeep.withValues(alpha: 0.92),
                    AppColors.forestDeep.withValues(alpha: 0.65),
                    AppColors.forestDeep.withValues(alpha: 0.15),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    banner.eyebrow,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.terracottaLight,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: 220,
                    child: Text(
                      banner.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17.5,
                        fontWeight: FontWeight.w800,
                        height: 1.18,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: 215,
                    child: Text(
                      banner.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.82),
                        fontSize: 11.5,
                        height: 1.3,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      banner.ctaLabel,
                      style: const TextStyle(
                        color: AppColors.forest,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivePlanStrip extends StatelessWidget {
  const _ActivePlanStrip({
    required this.subscription,
    required this.onTap,
  });

  final ActiveSubscription subscription;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final nextMeal = subscription.upcomingMeals.firstWhere(
      (m) => m.status == ScheduledMealStatus.scheduled,
      orElse: () => subscription.upcomingMeals.first,
    );

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.forest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            FoodImage(
              assetPath: nextMeal.imageAsset,
              width: 44,
              height: 44,
              borderRadius: BorderRadius.circular(10),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          subscription.isPaused
                              ? 'PLAN PAUSED'
                              : 'ACTIVE PLAN',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.terracottaLight,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.7,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '· ${subscription.remainingMeals} left',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.72),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    nextMeal.dishName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Manage',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PopularDishCard extends StatelessWidget {
  const _PopularDishCard({
    required this.item,
    required this.quantity,
    required this.onTap,
    required this.onAdd,
    required this.onRemove,
  });

  final MenuItem item;
  final int quantity;
  final VoidCallback onTap;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 190,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                FoodImage(
                  assetPath: item.imageAsset,
                  width: 190,
                  height: 122,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(17),
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: VegBadge(isVeg: item.isVeg, size: 14),
                ),
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 13,
                          color: AppColors.warning,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '${item.rating}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                        height: 1.2,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 5),
                    MacroPill(
                      label:
                          '${item.nutrition.proteinGrams}g P · ${item.nutrition.calories} kcal',
                      backgroundColor: AppColors.forestMuted,
                      foregroundColor: AppColors.forest,
                    ),
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            AppFormatters.inr(item.price),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        QuantityStepper(
                          quantity: quantity,
                          onAdd: onAdd,
                          onRemove: onRemove,
                          compact: true,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuRowCard extends StatelessWidget {
  const _MenuRowCard({
    required this.item,
    required this.quantity,
    required this.onTap,
    required this.onAdd,
    required this.onRemove,
  });

  final MenuItem item;
  final int quantity;
  final VoidCallback onTap;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      VegBadge(isVeg: item.isVeg, size: 14),
                      const SizedBox(width: 6),
                      if (item.tags.contains(DietaryTag.chefSpecial))
                        const Flexible(
                          child: MacroPill(
                            label: 'Chef Special',
                            backgroundColor: AppColors.terracottaMuted,
                            foregroundColor: AppColors.terracotta,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.shortDescription,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.inkSecondary,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      MacroPill(
                        label: '${item.nutrition.proteinGrams}g P',
                        backgroundColor: AppColors.forestMuted,
                        foregroundColor: AppColors.forest,
                      ),
                      MacroPill(label: '${item.nutrition.calories} kcal'),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 14,
                            color: AppColors.warning,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '${item.rating}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        AppFormatters.inr(item.price),
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      if (item.originalPrice != null) ...[
                        const SizedBox(width: 6),
                        Text(
                          AppFormatters.inr(item.originalPrice!),
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.inkTertiary,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 108,
              child: Column(
                children: [
                  FoodImage(
                    assetPath: item.imageAsset,
                    width: 108,
                    height: 98,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  const SizedBox(height: 8),
                  QuantityStepper(
                    quantity: quantity,
                    onAdd: onAdd,
                    onRemove: onRemove,
                    compact: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
