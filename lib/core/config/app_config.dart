/// Configurable business settings for Vibe&Thrive.
/// Replace [mock] with values fetched from your backend / remote config
/// without modifying UI screens.
class AppConfig {
  const AppConfig({
    required this.brandName,
    required this.tagline,
    required this.currencySymbol,
    required this.kitchenHubLabel,
    required this.kitchenHours,
    required this.supportPhone,
    required this.supportEmail,
    required this.complianceNote,
    required this.splashVideoAsset,
    required this.splashVideoUrl,
    required this.splashMaxDuration,
    this.splashPlaybackSpeed = 1.5,
    required this.gstRate,
    required this.packagingFee,
    required this.standardDeliveryFee,
    required this.freeDeliveryThreshold,
    required this.swapCutoffNote,
    required this.dailyBasePricePerMeal,
    required this.weeklyDiscountRate,
    required this.monthlyDiscountRate,
    this.isMockData = true,
  });

  final String brandName;
  final String tagline;
  final String currencySymbol;
  final String kitchenHubLabel;
  final String kitchenHours;
  final String supportPhone;
  final String supportEmail;
  final String complianceNote;
  final String splashVideoAsset;
  final String splashVideoUrl;
  final Duration splashMaxDuration;
  final double splashPlaybackSpeed;

  // Pricing & policy fields — configurable placeholders until backend connects
  final double gstRate;
  final double packagingFee;
  final double standardDeliveryFee;
  final double freeDeliveryThreshold;
  final String swapCutoffNote;
  final double dailyBasePricePerMeal;
  final double weeklyDiscountRate;
  final double monthlyDiscountRate;
  final bool isMockData;

  /// Clearly labelled placeholder configuration for frontend prototyping.
  static const AppConfig mock = AppConfig(
    brandName: 'Vibe&Thrive',
    tagline: 'Wholesome Cloud Kitchen & Daily Meal Plans',
    currencySymbol: '₹',
    kitchenHubLabel: 'Cloud Kitchen Hub (Sample)',
    kitchenHours: 'Configured via backend',
    supportPhone: '+91 98450 24680',
    supportEmail: 'care@vibeandthrive.in',
    complianceNote: 'FSSAI details configurable via backend',
    splashVideoAsset: 'assets/videos/brand_splash.mp4',
    splashVideoUrl:
        'https://ik.imagekit.io/z5fowzj2wr/vibe_thrive_splash_v2.mp4',
    splashMaxDuration: Duration(seconds: 10),
    splashPlaybackSpeed: 1.5,
    gstRate: 0.05,
    packagingFee: 20.0,
    standardDeliveryFee: 39.0,
    freeDeliveryThreshold: 499.0,
    swapCutoffNote: 'Sample policy: Swap or skip before evening cutoff',
    dailyBasePricePerMeal: 299.0,
    weeklyDiscountRate: 0.10,
    monthlyDiscountRate: 0.22,
    isMockData: true,
  );
}

