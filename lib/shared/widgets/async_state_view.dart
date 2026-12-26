import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class AsyncStateView extends StatelessWidget {
  const AsyncStateView.loading({super.key, this.message = 'Loading...'})
      : isLoading = true,
        isError = false,
        isEmpty = false,
        onRetry = null,
        icon = Icons.hourglass_empty_rounded;

  const AsyncStateView.empty({
    super.key,
    required this.message,
    this.icon = Icons.inbox_outlined,
  })  : isLoading = false,
        isError = false,
        isEmpty = true,
        onRetry = null;

  const AsyncStateView.error({
    super.key,
    required this.message,
    required this.onRetry,
    this.icon = Icons.error_outline_rounded,
  })  : isLoading = false,
        isError = true,
        isEmpty = false;

  final bool isLoading;
  final bool isError;
  final bool isEmpty;
  final String message;
  final IconData icon;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isLoading)
              const CircularProgressIndicator(color: AppColors.forest)
            else
              Icon(
                icon,
                size: 46,
                color: isError ? AppColors.nonVeg : AppColors.inkTertiary,
              ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
            ),
            if (isError && onRetry != null) ...[
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
