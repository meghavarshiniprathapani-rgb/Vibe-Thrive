import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/services/location_service.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/state/app_providers.dart';
import '../../shared/state/profile_notifier.dart';

class LocationPermissionScreen extends ConsumerStatefulWidget {
  const LocationPermissionScreen({super.key});

  @override
  ConsumerState<LocationPermissionScreen> createState() =>
      _LocationPermissionScreenState();
}

class _LocationPermissionScreenState
    extends ConsumerState<LocationPermissionScreen> {
  bool _loading = false;
  String? _statusMessage;

  Future<void> _allowLocation() async {
    setState(() {
      _loading = true;
      _statusMessage = null;
    });
    final service = ref.read(locationServiceProvider);
    final permission = await service.requestPermission();
    if (!mounted) return;

    if (permission == LocationPermissionState.granted) {
      final detected = await service.getCurrentLocation();
      if (!mounted) return;
      ref.read(profileProvider.notifier).addAddress(
            label: 'Current Location',
            addressLine: detected.formattedAddress,
            area: detected.area,
            landmark: 'Detected via GPS (Demo)',
          );
      ref.read(locationConfiguredProvider.notifier).markConfigured();
      context.go('/home');
    } else {
      setState(() {
        _loading = false;
        _statusMessage =
            'Location access denied. Please enter your address manually.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  color: AppColors.forestMuted,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.forest.withValues(alpha: 0.14),
                    width: 8,
                  ),
                ),
                child: const Icon(
                  Icons.my_location_rounded,
                  size: 46,
                  color: AppColors.forest,
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'Where should we deliver?',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 10),
              const Text(
                'Share your location so we can verify kitchen serviceability, show accurate delivery ETAs, and assign meal plans cleanly.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.45,
                  color: AppColors.inkSecondary,
                ),
              ),
              if (_statusMessage != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.warningBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _statusMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _loading ? null : _allowLocation,
                  icon: _loading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.gps_fixed_rounded, size: 19),
                  label: Text(
                    _loading ? 'Detecting location...' : 'Allow Location Access',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _loading
                      ? null
                      : () => context.push('/location-manual'),
                  icon: const Icon(Icons.edit_location_alt_outlined, size: 19),
                  label: const Text('Select Address Manually'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
