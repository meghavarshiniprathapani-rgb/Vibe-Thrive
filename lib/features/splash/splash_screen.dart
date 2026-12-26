import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/state/app_providers.dart';
import '../../shared/widgets/brand_logo.dart';

/// Official Vibe&Thrive animated brand logo splash screen.
/// Plays the bundled MP4 asset (synced from ImageKit) for a total of 10 seconds
/// (holding the final frame if the clip is shorter), then smoothly transitions.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({
    super.key,
    this.nextRoute = '/welcome',
    this.maxDuration = const Duration(seconds: 10),
    this.playbackSpeed = 1.5,
    this.assetPath = 'assets/videos/brand_splash.mp4',
    this.remoteUrl =
        'https://ik.imagekit.io/z5fowzj2wr/vibe_thrive_splash_v2.mp4',
  });

  final String nextRoute;
  final Duration maxDuration;
  final double playbackSpeed;
  final String assetPath;
  final String remoteUrl;

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  VideoPlayerController? _videoController;
  Timer? _maxDurationTimer;
  bool _videoReady = false;
  bool _videoFailed = false;
  bool _navigated = false;

  late final AnimationController _fallbackController;
  late final Animation<double> _fallbackFade;
  late final Animation<double> _fallbackScale;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);

    _fallbackController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fallbackFade = CurvedAnimation(
      parent: _fallbackController,
      curve: Curves.easeOut,
    );
    _fallbackScale = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(parent: _fallbackController, curve: Curves.easeOutCubic),
    );
    _fallbackController.forward();

    _maxDurationTimer = Timer(widget.maxDuration, _proceed);
    _initVideo();
  }

  Future<void> _initVideo() async {
    try {
      final controller = VideoPlayerController.asset(widget.assetPath);
      _videoController = controller;
      await controller.initialize();
      if (!mounted || _navigated) return;

      await controller.setVolume(0);
      await controller.setLooping(false);
      await controller.setPlaybackSpeed(widget.playbackSpeed);
      controller.addListener(_onVideoTick);
      await controller.play();

      if (mounted) {
        setState(() => _videoReady = true);
      }
    } catch (_) {
      // Fallback cleanly in environments without native video codecs (e.g. tests).
      if (mounted) {
        setState(() => _videoFailed = true);
      }
    }
  }

  void _onVideoTick() {
    final controller = _videoController;
    if (controller == null || !controller.value.isInitialized || _navigated) {
      return;
    }
    if (controller.value.position >= widget.maxDuration) {
      _proceed();
    }
  }

  void _proceed() {
    if (_navigated || !mounted) return;
    _navigated = true;
    _maxDurationTimer?.cancel();
    _videoController?.removeListener(_onVideoTick);
    _videoController?.pause();
    ref.read(splashCompletedProvider.notifier).markCompleted();
    context.go(widget.nextRoute);
  }

  @override
  void dispose() {
    _maxDurationTimer?.cancel();
    _videoController?.removeListener(_onVideoTick);
    _videoController?.dispose();
    _fallbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _videoController;

    return Scaffold(
      backgroundColor: AppColors.forestDeep,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        child: (_videoReady && controller != null && !_videoFailed)
            ? SizedBox.expand(
                key: const ValueKey('splash-video'),
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: controller.value.size.width > 0
                        ? controller.value.size.width
                        : 1080,
                    height: controller.value.size.height > 0
                        ? controller.value.size.height
                        : 1920,
                    child: VideoPlayer(controller),
                  ),
                ),
              )
            : Center(
                key: const ValueKey('splash-fallback'),
                child: FadeTransition(
                  opacity: _fallbackFade,
                  child: ScaleTransition(
                    scale: _fallbackScale,
                    child: const BrandLogo(light: true),
                  ),
                ),
              ),
      ),
    );
  }
}
