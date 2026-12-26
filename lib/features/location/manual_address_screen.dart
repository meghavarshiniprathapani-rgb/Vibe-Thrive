import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/state/app_providers.dart';
import '../../shared/state/profile_notifier.dart';

class ManualAddressScreen extends ConsumerStatefulWidget {
  const ManualAddressScreen({super.key});

  @override
  ConsumerState<ManualAddressScreen> createState() =>
      _ManualAddressScreenState();
}

class _ManualAddressScreenState extends ConsumerState<ManualAddressScreen> {
  final _formKey = GlobalKey<FormState>();
  final _searchController = TextEditingController();
  final _labelController = TextEditingController(text: 'Home');
  final _lineController = TextEditingController();
  final _areaController = TextEditingController();
  final _landmarkController = TextEditingController();

  static const _sampleAreas = [
    'Indiranagar',
    'Koramangala 4th Block',
    'HSR Layout',
    'Domlur',
    'Whitefield',
    'MG Road',
  ];

  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    _labelController.dispose();
    _lineController.dispose();
    _areaController.dispose();
    _landmarkController.dispose();
    super.dispose();
  }

  void _confirmAddress() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    ref.read(profileProvider.notifier).addAddress(
          label: _labelController.text.trim(),
          addressLine: _lineController.text.trim(),
          area: _areaController.text.trim(),
          landmark: _landmarkController.text.trim(),
        );
    ref.read(locationConfiguredProvider.notifier).markConfigured();
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final filteredAreas = _sampleAreas
        .where((a) => a.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Select Delivery Address')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: const InputDecoration(
              hintText: 'Search area, street or landmark (Sample)',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 12),
          // Map-Pin Placeholder (Google Maps Places ready)
          Container(
            height: 128,
            decoration: BoxDecoration(
              color: AppColors.forestMuted,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.location_pin,
                      size: 38,
                      color: AppColors.terracotta,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _areaController.text.isEmpty
                          ? 'Google Maps Pin Picker Ready'
                          : 'Selected: ${_areaController.text}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: AppColors.forest,
                      ),
                    ),
                    const Text(
                      'Connect Maps API key in EnvConfig for live map pin',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: filteredAreas.map((area) {
              return ActionChip(
                label: Text(area),
                onPressed: () {
                  setState(() => _areaController.text = area);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          Text(
            'Saved Addresses',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          for (final addr in profile.addresses)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: AppColors.surface,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: addr.isDefault ? AppColors.forest : AppColors.border,
                  ),
                ),
                child: ListTile(
                  onTap: () {
                    ref
                        .read(profileProvider.notifier)
                        .setDefaultAddress(addr.id);
                    ref
                        .read(locationConfiguredProvider.notifier)
                        .markConfigured();
                    context.go('/home');
                  },
                  leading: const Icon(
                    Icons.location_on_outlined,
                    color: AppColors.forest,
                  ),
                  title: Text(
                    addr.label,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${addr.addressLine}, ${addr.area}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                ),
              ),
            ),
          const SizedBox(height: 16),
          Text(
            'Or Enter New Address',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _labelController,
                  decoration: const InputDecoration(
                    labelText: 'Save As (Home, Office, Other)',
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _lineController,
                  decoration: const InputDecoration(
                    labelText: 'House / Flat No. & Street',
                  ),
                  validator: (v) => (v == null || v.trim().length < 4)
                      ? 'Enter street address'
                      : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _areaController,
                  decoration: const InputDecoration(
                    labelText: 'Area / Locality',
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 10),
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
                    onPressed: _confirmAddress,
                    child: const Text('Confirm & Continue to Menu'),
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
