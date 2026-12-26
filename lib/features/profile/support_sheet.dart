import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';

Future<void> showSupportSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.cream,
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        MediaQuery.paddingOf(ctx).bottom + 24,
      ),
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
            'Kitchen Support',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          const Text(
            'Speak directly with our Indiranagar kitchen desk — no bots.',
            style: TextStyle(fontSize: 13, color: AppColors.inkSecondary),
          ),
          const SizedBox(height: 16),
          Material(
            color: AppColors.surface,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppColors.border),
            ),
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.storefront_rounded, color: AppColors.forest),
                  title: Text(
                    AppConstants.kitchenHubName,
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  subtitle: Text(
                    'Open daily · ${AppConstants.kitchenHours}',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.call_rounded, color: AppColors.forest),
                  title: const Text(
                    AppConstants.supportPhone,
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  subtitle: const Text('Call kitchen hotline'),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Dialing ${AppConstants.supportPhone}'),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.mail_outline_rounded,
                    color: AppColors.forest,
                  ),
                  title: const Text(
                    AppConstants.supportEmail,
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  subtitle: const Text('Subscriptions & corporate catering'),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Email: ${AppConstants.supportEmail}'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            '${AppConstants.fssaiLicense} · ${AppConstants.swapCutoffNote}',
            style: TextStyle(fontSize: 11.5, color: AppColors.inkTertiary),
          ),
        ],
      ),
    ),
  );
}
