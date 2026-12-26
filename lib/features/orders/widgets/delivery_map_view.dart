import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/models/delivery.dart';

/// Google Maps-ready live tracking map widget.
/// Renders a refined animated route preview when no Maps API key is configured,
/// and is structured to swap in `google_maps_flutter` with zero parent changes.
class DeliveryMapView extends StatelessWidget {
  const DeliveryMapView({
    super.key,
    required this.snapshot,
  });

  final DeliveryTrackingSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 210,
        decoration: BoxDecoration(
          color: const Color(0xFFE8EFEA),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;
            final start = Offset(width * 0.16, height * 0.72);
            final end = Offset(width * 0.84, height * 0.28);
            final rider = Offset(
              start.dx + (end.dx - start.dx) * snapshot.progress,
              start.dy + (end.dy - start.dy) * snapshot.progress,
            );

            return Stack(
              children: [
                CustomPaint(
                  size: Size(width, height),
                  painter: _RouteMapPainter(
                    start: start,
                    end: end,
                    progress: snapshot.progress,
                  ),
                ),
                // Kitchen Marker
                Positioned(
                  left: start.dx - 18,
                  top: start.dy - 18,
                  child: _MapPin(
                    icon: Icons.storefront_rounded,
                    color: AppColors.forest,
                    label: 'Kitchen',
                  ),
                ),
                // Customer Marker
                Positioned(
                  left: end.dx - 18,
                  top: end.dy - 18,
                  child: _MapPin(
                    icon: Icons.home_rounded,
                    color: AppColors.terracotta,
                    label: 'You',
                  ),
                ),
                // Animated Delivery Partner Marker
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 550),
                  curve: Curves.easeInOutCubic,
                  left: rider.dx - 20,
                  top: rider.dy - 20,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.forestDeep,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.forestDeep.withValues(alpha: 0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.delivery_dining_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
                // Top Mode Badge
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.map_rounded,
                          size: 13,
                          color: AppColors.forest,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          snapshot.isSimulated
                              ? 'Map Preview · Google Maps Ready'
                              : 'Live Map',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.forest,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // ETA Pill
                Positioned(
                  bottom: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.forestDeep,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      'ETA: ${snapshot.etaLabel}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _MapPin extends StatelessWidget {
  const _MapPin({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2.5),
          ),
          child: Icon(icon, color: Colors.white, size: 17),
        ),
        const SizedBox(height: 2),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
        ),
      ],
    );
  }
}

class _RouteMapPainter extends CustomPainter {
  const _RouteMapPainter({
    required this.start,
    required this.end,
    required this.progress,
  });

  final Offset start;
  final Offset end;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final roadPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.72)
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke;

    // Subtle city street grid lines
    for (var i = 1; i <= 4; i++) {
      final y = size.height * (i / 5);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), roadPaint);
    }
    for (var i = 1; i <= 4; i++) {
      final x = size.width * (i / 5);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), roadPaint);
    }

    // Full route line
    final pendingPaint = Paint()
      ..color = AppColors.inkTertiary.withValues(alpha: 0.45)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(start, end, pendingPaint);

    // Completed route segment
    final current = Offset(
      start.dx + (end.dx - start.dx) * progress,
      start.dy + (end.dy - start.dy) * progress,
    );
    final activePaint = Paint()
      ..color = AppColors.forest
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(start, current, activePaint);
  }

  @override
  bool shouldRepaint(covariant _RouteMapPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
