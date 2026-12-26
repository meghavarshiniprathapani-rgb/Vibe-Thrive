import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/models/delivery.dart';

/// Unified Delivery Partner Card supporting BOTH internal fleet & third-party services.
class DeliveryPartnerCard extends StatelessWidget {
  const DeliveryPartnerCard({
    super.key,
    required this.partner,
    required this.onToggleModeDemo,
  });

  final DeliveryPartnerInfo partner;
  final VoidCallback onToggleModeDemo;

  @override
  Widget build(BuildContext context) {
    final isInternal = partner.mode == DeliveryMode.internalFleet;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 23,
                backgroundColor: isInternal
                    ? AppColors.forestMuted
                    : AppColors.terracottaMuted,
                child: Icon(
                  isInternal
                      ? Icons.delivery_dining_rounded
                      : Icons.local_shipping_outlined,
                  color: isInternal ? AppColors.forest : AppColors.terracotta,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            partner.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        if (partner.rating != null) ...[
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.star_rounded,
                            size: 14,
                            color: AppColors.warning,
                          ),
                          Text(
                            '${partner.rating}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isInternal
                          ? (partner.vehicleInfo ?? 'Internal Delivery Partner')
                          : '${partner.providerName ?? 'Third-Party Service'} · ID: ${partner.externalTrackingId ?? ''}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isInternal
                            ? 'Calling ${partner.name} (${partner.phone ?? ''})'
                            : 'Opening third-party support (${partner.phone ?? ''})',
                      ),
                    ),
                  );
                },
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.forestMuted,
                  foregroundColor: AppColors.forest,
                ),
                icon: const Icon(Icons.call_rounded, size: 19),
              ),
            ],
          ),
          const Divider(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  isInternal
                      ? 'Mode: Internal Fleet'
                      : 'Mode: Third-Party Partner',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.inkSecondary,
                  ),
                ),
              ),
              TextButton(
                onPressed: onToggleModeDemo,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                ),
                child: const Text(
                  'Switch Mode (Demo)',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppColors.terracotta,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
