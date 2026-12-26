import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_constants.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';

class VibeThriveApp extends ConsumerWidget {
  const VibeThriveApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: AppConstants.brandName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: router,
      builder: (context, child) {
        final content = child ?? const SizedBox.shrink();
        final media = MediaQuery.of(context);
        final isWideViewport = media.size.width > 520;

        // Keep full-screen native layout on real phones.
        if (!isWideViewport) {
          return content;
        }

        // On Chrome / desktop viewports, display a zoomed-out phone frame
        // at authentic mobile proportions so the full screen fits comfortably.
        const phoneWidth = 390.0;
        const phoneHeight = 844.0;
        final availableHeight = (media.size.height - 48).clamp(320.0, 2000.0);
        final availableWidth = (media.size.width - 48).clamp(260.0, 2000.0);
        final heightScale = availableHeight / phoneHeight;
        final widthScale = availableWidth / phoneWidth;
        final rawScale = heightScale < widthScale ? heightScale : widthScale;
        final scale = rawScale.clamp(0.5, 0.86);

        return ColoredBox(
          color: AppColors.oat,
          child: Center(
            child: Transform.scale(
              scale: scale,
              child: Container(
                width: phoneWidth,
                height: phoneHeight,
                decoration: BoxDecoration(
                  color: AppColors.cream,
                  borderRadius: BorderRadius.circular(36),
                  border: Border.all(
                    color: AppColors.forestDeep.withValues(alpha: 0.18),
                    width: 8,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.forestDeep.withValues(alpha: 0.16),
                      blurRadius: 36,
                      offset: const Offset(0, 18),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: MediaQuery(
                  data: media.copyWith(
                    size: const Size(phoneWidth, phoneHeight),
                  ),
                  child: content,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
