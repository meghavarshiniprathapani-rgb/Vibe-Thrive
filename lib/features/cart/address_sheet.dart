import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/state/profile_notifier.dart';

Future<void> showAddressSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => const _AddressSheet(),
  );
}

class _AddressSheet extends ConsumerStatefulWidget {
  const _AddressSheet();

  @override
  ConsumerState<_AddressSheet> createState() => _AddressSheetState();
}

class _AddressSheetState extends ConsumerState<_AddressSheet> {
  bool _addingNew = false;
  final _formKey = GlobalKey<FormState>();
  final _labelController = TextEditingController(text: 'Gym');
  final _lineController = TextEditingController();
  final _areaController = TextEditingController();
  final _landmarkController = TextEditingController();

  @override
  void dispose() {
    _labelController.dispose();
    _lineController.dispose();
    _areaController.dispose();
    _landmarkController.dispose();
    super.dispose();
  }

  void _saveAddress() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    ref.read(profileProvider.notifier).addAddress(
          label: _labelController.text.trim(),
          addressLine: _lineController.text.trim(),
          area: _areaController.text.trim(),
          landmark: _landmarkController.text.trim(),
        );
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('New delivery address saved & selected')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 24),
      decoration: const BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _addingNew ? 'Add Delivery Address' : 'Select Delivery Address',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                if (_addingNew)
                  TextButton(
                    onPressed: () => setState(() => _addingNew = false),
                    child: const Text('Back'),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            if (!_addingNew) ...[
              for (final address in profile.addresses) ...[
                InkWell(
                  onTap: () {
                    ref
                        .read(profileProvider.notifier)
                        .setDefaultAddress(address.id);
                    Navigator.of(context).pop();
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: address.isDefault
                            ? AppColors.forest
                            : AppColors.border,
                        width: address.isDefault ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: address.isDefault
                                ? AppColors.forestMuted
                                : AppColors.oat,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            address.label.toLowerCase().contains('home')
                                ? Icons.home_rounded
                                : Icons.work_outline_rounded,
                            color: address.isDefault
                                ? AppColors.forest
                                : AppColors.inkSecondary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    address.label,
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  if (address.isDefault) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.forestMuted,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: const Text(
                                        'SELECTED',
                                        style: TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.forest,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${address.addressLine}, ${address.area}',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              if (address.landmark.isNotEmpty)
                                Text(
                                  address.landmark,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                            ],
                          ),
                        ),
                        Icon(
                          address.isDefault
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          color: address.isDefault
                              ? AppColors.forest
                              : AppColors.inkTertiary,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => setState(() => _addingNew = true),
                  icon: const Icon(Icons.add_location_alt_outlined),
                  label: const Text('Add New Address'),
                ),
              ),
            ] else ...[
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _labelController,
                      decoration: const InputDecoration(
                        labelText: 'Label (Home, Office, Gym)',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _lineController,
                      decoration: const InputDecoration(
                        labelText: 'Flat / House No. & Street',
                      ),
                      validator: (v) => (v == null || v.trim().length < 5)
                          ? 'Enter street address'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _areaController,
                      decoration: const InputDecoration(
                        labelText: 'Neighborhood / Area',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _landmarkController,
                      decoration: const InputDecoration(
                        labelText: 'Landmark (Optional)',
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _saveAddress,
                        child: const Text('Save & Deliver Here'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
