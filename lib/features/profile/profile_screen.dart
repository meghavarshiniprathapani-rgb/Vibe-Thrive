import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/state/app_providers.dart';
import '../../shared/state/cart_notifier.dart';
import '../../shared/state/profile_notifier.dart';
import 'dietary_prefs_sheet.dart';
import 'support_sheet.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final cartEmpty = ref.watch(cartProvider.select((c) => c.isEmpty));

    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 6, 16, cartEmpty ? 28 : 96),
        children: [
          // Customer Header Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.forest,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: AppColors.terracotta,
                      child: Text(
                        profile.firstName.characters.first,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${profile.phone} · Since ${profile.memberSince}',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.78),
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.stars_rounded,
                        color: AppColors.terracottaLight,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Thrive Points Balance',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11.5,
                              ),
                            ),
                            Text(
                              '${profile.thrivePoints} pts · Worth ₹${(profile.thrivePoints / 4).round()}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 14.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _SectionCard(
            title: 'Preferences',
            children: [
              _MenuTile(
                icon: Icons.location_on_outlined,
                title: 'Saved Addresses',
                subtitle:
                    '${profile.addresses.length} saved · Default: ${profile.defaultAddress.label}',
                onTap: () => context.push('/profile/addresses'),
              ),
              const Divider(height: 1, indent: 56),
              _MenuTile(
                icon: Icons.restaurant_menu_rounded,
                title: 'Dietary & Allergens',
                subtitle: profile.dietaryPreferences.summary,
                onTap: () => showDietaryPrefsSheet(context),
              ),
              const Divider(height: 1, indent: 56),
              _MenuTile(
                icon: Icons.credit_card_rounded,
                title: 'Payment Methods',
                subtitle: profile.defaultPaymentMethod.title,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'You can switch payment methods anytime during checkout',
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 14),
          _SectionCard(
            title: 'Notifications',
            children: [
              SwitchListTile(
                secondary: const Icon(
                  Icons.delivery_dining_outlined,
                  color: AppColors.forest,
                ),
                title: const Text(
                  'Order & Rider Updates',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                activeThumbColor: AppColors.forest,
                value: profile.orderUpdatesEnabled,
                onChanged: (v) => ref
                    .read(profileProvider.notifier)
                    .updateNotifications(orderUpdates: v),
              ),
              const Divider(height: 1, indent: 56),
              SwitchListTile(
                secondary: const Icon(
                  Icons.event_note_outlined,
                  color: AppColors.forest,
                ),
                title: const Text(
                  'Meal Swap Cutoff Reminders',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                activeThumbColor: AppColors.forest,
                value: profile.mealRemindersEnabled,
                onChanged: (v) => ref
                    .read(profileProvider.notifier)
                    .updateNotifications(mealReminders: v),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _SectionCard(
            title: 'Kitchen & Help',
            children: [
              _MenuTile(
                icon: Icons.person_outline_rounded,
                title: 'Edit Profile',
                subtitle: profile.email,
                onTap: () => context.push('/profile/edit'),
              ),
              const Divider(height: 1, indent: 56),
              _MenuTile(
                icon: Icons.support_agent_rounded,
                title: 'Help & Kitchen Support',
                subtitle: AppConstants.kitchenHours,
                onTap: () => context.push('/profile/support'),
              ),
              const Divider(height: 1, indent: 56),
              _MenuTile(
                icon: Icons.verified_user_outlined,
                title: 'Hygiene & FSSAI Compliance',
                subtitle: AppConstants.fssaiLicense,
                onTap: () => showSupportSheet(context),
              ),
            ],
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () {
              ref.read(authSessionProvider.notifier).signOut();
              context.go('/welcome');
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.nonVeg,
              side: BorderSide(color: AppColors.nonVeg.withValues(alpha: 0.4)),
            ),
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const Text('Sign Out'),
          ),
          const SizedBox(height: 12),
          const Center(
            child: Text(
              'Vibe&Thrive v1.0.0 · Indiranagar Central Kitchen',
              style: TextStyle(fontSize: 11.5, color: AppColors.inkTertiary),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.inkTertiary,
                  letterSpacing: 0.9,
                ),
          ),
        ),
        Material(
          color: AppColors.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: AppColors.border),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: AppColors.forest, size: 22),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      ),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 12, color: AppColors.inkSecondary),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.inkTertiary,
      ),
    );
  }
}
