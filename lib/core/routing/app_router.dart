import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/cart/cart_screen.dart';
import '../../features/cart/payment_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/home/search_screen.dart';
import '../../features/location/location_permission_screen.dart';
import '../../features/location/manual_address_screen.dart';
import '../../features/onboarding/welcome_screen.dart';
import '../../features/orders/order_confirmation_screen.dart';
import '../../features/orders/order_tracking_screen.dart';
import '../../features/orders/orders_screen.dart';
import '../../features/profile/edit_profile_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/profile/saved_addresses_screen.dart';
import '../../features/profile/support_screen.dart';
import '../../features/shell/main_shell_screen.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/subscriptions/subscriptions_screen.dart';
import '../../shared/state/app_providers.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  final config = ref.read(appConfigProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    redirect: (_, state) {
      final splashDone = ref.read(splashCompletedProvider);
      final isSplash = state.matchedLocation == '/splash';
      if (!splashDone && !isSplash) {
        // Force splash on every cold boot, restart, or browser refresh
        // regardless of the previous URL in the address bar.
        return '/splash';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        pageBuilder: (_, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          child: SplashScreen(
            nextRoute: '/welcome',
            maxDuration: config.splashMaxDuration,
            playbackSpeed: config.splashPlaybackSpeed,
            assetPath: config.splashVideoAsset,
            remoteUrl: config.splashVideoUrl,
          ),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      ),
      GoRoute(
        path: '/welcome',
        pageBuilder: (_, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          child: const WelcomeScreen(),
          transitionDuration: const Duration(milliseconds: 400),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      ),
      GoRoute(
        path: '/location-permission',
        builder: (_, _) => const LocationPermissionScreen(),
      ),
      GoRoute(
        path: '/location-manual',
        builder: (_, _) => const ManualAddressScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellScreen(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (_, _) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/subscriptions',
                builder: (_, _) => const SubscriptionsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/orders',
                builder: (_, _) => const OrdersScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (_, _) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/search',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const SearchScreen(),
      ),
      GoRoute(
        path: '/cart',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const CartScreen(),
      ),
      GoRoute(
        path: '/payment',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const PaymentScreen(),
      ),
      GoRoute(
        path: '/order-confirmed/:orderId',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) => OrderConfirmationScreen(
          orderId: state.pathParameters['orderId'] ?? '',
        ),
      ),
      GoRoute(
        path: '/orders/:orderId',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) => OrderTrackingScreen(
          orderId: state.pathParameters['orderId'] ?? '',
        ),
      ),
      GoRoute(
        path: '/profile/edit',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/profile/addresses',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const SavedAddressesScreen(),
      ),
      GoRoute(
        path: '/profile/support',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const SupportScreen(),
      ),
    ],
  );
});
