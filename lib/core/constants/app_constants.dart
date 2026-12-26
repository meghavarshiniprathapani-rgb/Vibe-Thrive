abstract final class AppConstants {
  static const String brandName = 'Vibe&Thrive';
  static const String tagline = 'Wholesome Cloud Kitchen & Daily Meal Plans';
  static const String kitchenHubName = 'Indiranagar Central Kitchen';
  static const String fssaiLicense = 'FSSAI Lic. 11223344005566';
  static const String kitchenHours = '7:30 AM – 10:30 PM';
  static const String supportPhone = '+91 98450 24680';
  static const String supportEmail = 'care@vibeandthrive.in';
  static const String swapCutoffNote = 'Swap or skip before 9:00 PM for next-day meals';

  static const double gstRate = 0.05; // 5% restaurant GST in India
  static const double packagingFee = 20.0;
  static const double freeDeliveryThreshold = 499.0;
  static const double standardDeliveryFee = 39.0;

  static const List<int> tipOptions = [0, 20, 30, 50];
  static const List<String> deliverySlots = [
    'Deliver Now (25–35 min)',
    'Today Lunch (12:30 – 1:30 PM)',
    'Today Dinner (7:30 – 8:30 PM)',
    'Tomorrow Lunch (12:30 – 1:30 PM)',
  ];
}
