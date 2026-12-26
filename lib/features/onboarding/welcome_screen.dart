import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/state/app_providers.dart';
import '../../shared/state/profile_notifier.dart';
import '../../shared/widgets/brand_logo.dart';

enum _AuthMode { login, signup }

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController(text: '9845211904');
  final _otpController = TextEditingController();

  _AuthMode _mode = _AuthMode.login;
  bool _otpSent = false;
  bool _showOtpBanner = false;
  bool _isSubmitting = false;
  String? _generatedOtp;
  String? _errorMessage;
  int _resendSeconds = 0;
  Timer? _resendTimer;

  @override
  void dispose() {
    _resendTimer?.cancel();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _startResendCountdown() {
    _resendTimer?.cancel();
    setState(() => _resendSeconds = 30);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSeconds <= 1) {
        timer.cancel();
        setState(() => _resendSeconds = 0);
      } else {
        setState(() => _resendSeconds--);
      }
    });
  }

  void _sendOtp() {
    setState(() => _errorMessage = null);

    if (_mode == _AuthMode.signup && _nameController.text.trim().length < 2) {
      setState(() => _errorMessage = 'Please enter your full name.');
      return;
    }

    final digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10) {
      setState(
        () => _errorMessage = 'Please enter a valid 10-digit mobile number.',
      );
      return;
    }

    if (_mode == _AuthMode.signup &&
        _emailController.text.trim().isNotEmpty &&
        !_emailController.text.contains('@')) {
      setState(() => _errorMessage = 'Please enter a valid email address.');
      return;
    }

    // Generate a fresh 4-digit OTP and show it as an on-screen notification banner.
    final code = (1000 + Random().nextInt(9000)).toString();
    setState(() {
      _generatedOtp = code;
      _otpSent = true;
      _showOtpBanner = true;
      _otpController.clear();
    });
    _startResendCountdown();
  }

  Future<void> _verifyAndEnter() async {
    final entered = _otpController.text.trim();
    if (entered.length < 4) {
      setState(
        () => _errorMessage = 'Enter the 4-digit OTP from the notification.',
      );
      return;
    }
    if (_generatedOtp != null && entered != _generatedOtp) {
      setState(
        () => _errorMessage = 'Incorrect OTP. Check the notification above.',
      );
      return;
    }

    setState(() {
      _errorMessage = null;
      _isSubmitting = true;
      _showOtpBanner = false;
    });
    if (_mode == _AuthMode.signup && _nameController.text.trim().isNotEmpty) {
      final profile = ref.read(profileProvider);
      ref.read(profileProvider.notifier).updateProfile(
            name: _nameController.text.trim(),
            email: _emailController.text.trim().isEmpty
                ? profile.email
                : _emailController.text.trim(),
            phone: '+91 ${_phoneController.text.trim()}',
          );
    }
    await Future<void>.delayed(const Duration(milliseconds: 220));
    if (!mounted) return;
    ref.read(authSessionProvider.notifier).signIn();
    final locationReady = ref.read(locationConfiguredProvider);
    context.go(locationReady ? '/home' : '/location-permission');
  }

  void _enterAsGuest() {
    ref.read(authSessionProvider.notifier).signIn();
    final locationReady = ref.read(locationConfiguredProvider);
    context.go(locationReady ? '/home' : '/location-permission');
  }

  void _switchMode(_AuthMode next) {
    if (_mode == next) return;
    _resendTimer?.cancel();
    setState(() {
      _mode = next;
      _otpSent = false;
      _showOtpBanner = false;
      _errorMessage = null;
      _generatedOtp = null;
      _resendSeconds = 0;
      _otpController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final viewPadding = MediaQuery.paddingOf(context).vertical;
    final availableHeight = screenHeight - viewPadding;
    final isSignupForm = _mode == _AuthMode.signup && !_otpSent;
    final heroHeight = (availableHeight * (isSignupForm ? 0.24 : 0.34))
        .clamp(140.0, 290.0);

    return Scaffold(
      backgroundColor: AppColors.forestDeep,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: heroHeight + MediaQuery.paddingOf(context).top + 56,
            child: Image.asset(
              'assets/images/hero_bowl.jpg',
              fit: BoxFit.cover,
              alignment: Alignment.center,
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: heroHeight + MediaQuery.paddingOf(context).top + 60,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.28, 0.72, 1.0],
                  colors: [
                    AppColors.forestDeep.withValues(alpha: 0.42),
                    AppColors.forestDeep.withValues(alpha: 0.08),
                    AppColors.forestDeep.withValues(alpha: 0.72),
                    AppColors.forestDeep,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 28,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Brand logo header (no Skip button)
                        const BrandLogo(light: true, compact: true),
                        SizedBox(
                          height: (heroHeight - (isSignupForm ? 16 : 8))
                              .clamp(110.0, 260.0),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Real food, cooked fresh every day.',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 23,
                                fontWeight: FontWeight.w800,
                                height: 1.15,
                                letterSpacing: -0.6,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Order from 8 fresh categories or subscribe to Daily, Weekly & Monthly meal plans.',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 12.5,
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.cream,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: BoxDecoration(
                                      color: AppColors.oat,
                                      borderRadius: BorderRadius.circular(11),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: _ModeTab(
                                            label: 'Log In',
                                            selected: _mode == _AuthMode.login,
                                            onTap: () =>
                                                _switchMode(_AuthMode.login),
                                          ),
                                        ),
                                        Expanded(
                                          child: _ModeTab(
                                            label: 'Sign Up',
                                            selected: _mode == _AuthMode.signup,
                                            onTap: () =>
                                                _switchMode(_AuthMode.signup),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  if (!_otpSent) ...[
                                    if (_mode == _AuthMode.signup) ...[
                                      TextField(
                                        controller: _nameController,
                                        textCapitalization:
                                            TextCapitalization.words,
                                        decoration: const InputDecoration(
                                          isDense: true,
                                          contentPadding: EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 11,
                                          ),
                                          hintText: 'Full Name',
                                          prefixIcon: Icon(
                                            Icons.person_outline_rounded,
                                            color: AppColors.forest,
                                            size: 20,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      TextField(
                                        controller: _emailController,
                                        keyboardType:
                                            TextInputType.emailAddress,
                                        decoration: const InputDecoration(
                                          isDense: true,
                                          contentPadding: EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 11,
                                          ),
                                          hintText: 'Email (Optional)',
                                          prefixIcon: Icon(
                                            Icons.mail_outline_rounded,
                                            color: AppColors.forest,
                                            size: 20,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                    ],
                                    TextField(
                                      controller: _phoneController,
                                      keyboardType: TextInputType.phone,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                        LengthLimitingTextInputFormatter(10),
                                      ],
                                      decoration: const InputDecoration(
                                        isDense: true,
                                        contentPadding: EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 11,
                                        ),
                                        prefixText: '+91  ',
                                        prefixStyle: TextStyle(
                                          color: AppColors.ink,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                        ),
                                        hintText: '10-digit mobile number',
                                        prefixIcon: Icon(
                                          Icons.phone_android_rounded,
                                          color: AppColors.forest,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                  ] else ...[
                                    Text(
                                      'OTP sent to +91 ${_phoneController.text.trim()}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.inkSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    TextField(
                                      controller: _otpController,
                                      keyboardType: TextInputType.number,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                        LengthLimitingTextInputFormatter(4),
                                      ],
                                      decoration: InputDecoration(
                                        isDense: true,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 11,
                                        ),
                                        hintText: 'Enter 4-digit OTP',
                                        prefixIcon: const Icon(
                                          Icons.lock_outline_rounded,
                                          color: AppColors.forest,
                                          size: 20,
                                        ),
                                        suffixIcon: TextButton(
                                          onPressed: () => setState(() {
                                            _otpSent = false;
                                            _showOtpBanner = false;
                                            _errorMessage = null;
                                          }),
                                          child: const Text('Change'),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Wrap(
                                      alignment: WrapAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      spacing: 8,
                                      children: [
                                        TextButton(
                                          onPressed: _resendSeconds == 0
                                              ? _sendOtp
                                              : null,
                                          style: TextButton.styleFrom(
                                            padding: EdgeInsets.zero,
                                            minimumSize: Size.zero,
                                            tapTargetSize: MaterialTapTargetSize
                                                .shrinkWrap,
                                          ),
                                          child: Text(
                                            _resendSeconds > 0
                                                ? 'Resend in ${_resendSeconds}s'
                                                : 'Resend OTP',
                                            style:
                                                const TextStyle(fontSize: 12),
                                          ),
                                        ),
                                        if (_generatedOtp != null)
                                          TextButton(
                                            onPressed: () => setState(() {
                                              _showOtpBanner = true;
                                            }),
                                            style: TextButton.styleFrom(
                                              padding: EdgeInsets.zero,
                                              minimumSize: Size.zero,
                                              tapTargetSize:
                                                  MaterialTapTargetSize
                                                      .shrinkWrap,
                                            ),
                                            child: const Text(
                                              'Show Notification',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: AppColors.terracotta,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ],
                                  if (_errorMessage != null) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      _errorMessage!,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.nonVeg,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 10),
                                  ElevatedButton(
                                    onPressed: _isSubmitting
                                        ? null
                                        : (_otpSent
                                            ? _verifyAndEnter
                                            : _sendOtp),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.forest,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 13,
                                      ),
                                    ),
                                    child: Text(
                                      _isSubmitting
                                          ? 'Verifying...'
                                          : (_otpSent
                                              ? (_mode == _AuthMode.signup
                                                  ? 'Verify & Create Account'
                                                  : 'Verify & Log In')
                                              : 'Send OTP'),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  TextButton(
                                    onPressed: _enterAsGuest,
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.terracotta,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 4,
                                      ),
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: const Text(
                                      'Explore Menu & Plans as Guest',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          // Prominent On-Screen OTP Notification Banner
          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            top: _showOtpBanner && _generatedOtp != null ? 0 : -150,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                child: Material(
                  color: AppColors.surface,
                  elevation: 10,
                  shadowColor: Colors.black.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      if (_generatedOtp == null) return;
                      setState(() {
                        _otpController.text = _generatedOtp!;
                        _showOtpBanner = false;
                        _errorMessage = null;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.forest, width: 1.4),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.forest,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.sms_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  'Vibe&Thrive · OTP Notification',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.forest,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                RichText(
                                  text: TextSpan(
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      color: AppColors.ink,
                                    ),
                                    children: [
                                      const TextSpan(text: 'Your code is '),
                                      TextSpan(
                                        text: _generatedOtp ?? '',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 15,
                                          letterSpacing: 1.4,
                                          color: AppColors.terracotta,
                                        ),
                                      ),
                                      const TextSpan(text: ' · Tap to fill'),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () =>
                                setState(() => _showOtpBanner = false),
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: AppColors.inkTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 9),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? AppColors.forest : AppColors.inkSecondary,
          ),
        ),
      ),
    );
  }
}
