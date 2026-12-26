import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/state/profile_notifier.dart';
import '../cart/address_sheet.dart';

class SavedAddressesScreen extends ConsumerWidget {
  const SavedAddressesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Saved Addresses')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        children: [
          for (final addr in profile.addresses)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: AppColors.surface,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: addr.isDefault ? AppColors.forest : AppColors.border,
                    width: addr.isDefault ? 1.5 : 1,
                  ),
                ),
                child: ListTile(
                  onTap: () => ref
                      .read(profileProvider.notifier)
                      .setDefaultAddress(addr.id),
                  leading: Icon(
                    addr.label.toLowerCase().contains('home')
                        ? Icons.home_rounded
                        : Icons.location_on_outlined,
                    color: AppColors.forest,
                  ),
                  title: Text(
                    addr.isDefault ? '${addr.label} (Default)' : addr.label,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text('${addr.addressLine}, ${addr.area}'),
                  trailing: profile.addresses.length > 1
                      ? IconButton(
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.nonVeg,
                          ),
                          onPressed: () => ref
                              .read(profileProvider.notifier)
                              .deleteAddress(addr.id),
                        )
                      : const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.forest,
                        ),
                ),
              ),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => showAddressSheet(context),
            icon: const Icon(Icons.add_location_alt_outlined),
            label: const Text('Add New Address'),
          ),
        ],
      ),
    );
  }
}
