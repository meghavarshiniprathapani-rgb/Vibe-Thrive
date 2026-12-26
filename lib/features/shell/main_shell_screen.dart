import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/state/cart_notifier.dart';
import '../../shared/state/order_notifier.dart';
import '../../shared/widgets/floating_cart_bar.dart';

class MainShellScreen extends ConsumerWidget {
  const MainShellScreen({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeOrderCount =
        ref.watch(ordersProvider).where((o) => o.isActive).length;
    final cartEmpty = ref.watch(cartProvider.select((c) => c.isEmpty));

    return Scaffold(
      body: Stack(
        children: [
          navigationShell,
          if (!cartEmpty)
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: FloatingCartBar(),
              ),
            ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border, width: 1)),
        ),
        child: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          backgroundColor: AppColors.surface,
          surfaceTintColor: Colors.transparent,
          indicatorColor: AppColors.forestMuted,
          height: 68,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: (index) {
            navigationShell.goBranch(
              index,
              initialLocation: index == navigationShell.currentIndex,
            );
          },
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded, color: AppColors.forest),
              label: 'Menu',
            ),
            const NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(
                Icons.calendar_month_rounded,
                color: AppColors.forest,
              ),
              label: 'Plans',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: activeOrderCount > 0,
                backgroundColor: AppColors.terracotta,
                label: Text('$activeOrderCount'),
                child: const Icon(Icons.receipt_long_outlined),
              ),
              selectedIcon: Badge(
                isLabelVisible: activeOrderCount > 0,
                backgroundColor: AppColors.terracotta,
                label: Text('$activeOrderCount'),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  color: AppColors.forest,
                ),
              ),
              label: 'Orders',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded, color: AppColors.forest),
              label: 'Account',
            ),
          ],
        ),
      ),
    );
  }
}
