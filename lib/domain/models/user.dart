class DeliveryAddress {
  const DeliveryAddress({
    required this.id,
    required this.label,
    required this.addressLine,
    required this.area,
    required this.landmark,
    this.isDefault = false,
  });

  final String id;
  final String label;
  final String addressLine;
  final String area;
  final String landmark;
  final bool isDefault;

  String get shortSummary => '$label · $area';

  DeliveryAddress copyWith({
    String? label,
    String? addressLine,
    String? area,
    String? landmark,
    bool? isDefault,
  }) {
    return DeliveryAddress(
      id: id,
      label: label ?? this.label,
      addressLine: addressLine ?? this.addressLine,
      area: area ?? this.area,
      landmark: landmark ?? this.landmark,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}

class SavedPaymentMethod {
  const SavedPaymentMethod({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.type,
    this.isDefault = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final String type; // upi, card, wallet, cod
  final bool isDefault;
}

class DietaryPreferences {
  const DietaryPreferences({
    this.vegOnly = false,
    this.veganOnly = false,
    this.jainFriendly = false,
    this.glutenFree = false,
    this.spiceLevel = 'Medium',
    this.allergens = const [],
  });

  final bool vegOnly;
  final bool veganOnly;
  final bool jainFriendly;
  final bool glutenFree;
  final String spiceLevel;
  final List<String> allergens;

  DietaryPreferences copyWith({
    bool? vegOnly,
    bool? veganOnly,
    bool? jainFriendly,
    bool? glutenFree,
    String? spiceLevel,
    List<String>? allergens,
  }) {
    return DietaryPreferences(
      vegOnly: vegOnly ?? this.vegOnly,
      veganOnly: veganOnly ?? this.veganOnly,
      jainFriendly: jainFriendly ?? this.jainFriendly,
      glutenFree: glutenFree ?? this.glutenFree,
      spiceLevel: spiceLevel ?? this.spiceLevel,
      allergens: allergens ?? this.allergens,
    );
  }

  String get summary {
    final parts = <String>[];
    if (veganOnly) {
      parts.add('Vegan');
    } else if (vegOnly) {
      parts.add('Vegetarian');
    } else {
      parts.add('Veg & Non-Veg');
    }
    if (jainFriendly) parts.add('Jain');
    if (glutenFree) parts.add('Gluten-Free');
    parts.add('$spiceLevel spice');
    return parts.join(' · ');
  }
}

class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.memberSince,
    required this.thrivePoints,
    required this.addresses,
    required this.paymentMethods,
    required this.dietaryPreferences,
    this.orderUpdatesEnabled = true,
    this.mealRemindersEnabled = true,
    this.offersEnabled = false,
  });

  final String id;
  final String name;
  final String phone;
  final String email;
  final String memberSince;
  final int thrivePoints;
  final List<DeliveryAddress> addresses;
  final List<SavedPaymentMethod> paymentMethods;
  final DietaryPreferences dietaryPreferences;
  final bool orderUpdatesEnabled;
  final bool mealRemindersEnabled;
  final bool offersEnabled;

  String get firstName => name.split(' ').first;

  DeliveryAddress get defaultAddress =>
      addresses.firstWhere((a) => a.isDefault, orElse: () => addresses.first);

  SavedPaymentMethod get defaultPaymentMethod => paymentMethods.firstWhere(
        (p) => p.isDefault,
        orElse: () => paymentMethods.first,
      );

  UserProfile copyWith({
    String? name,
    String? phone,
    String? email,
    int? thrivePoints,
    List<DeliveryAddress>? addresses,
    List<SavedPaymentMethod>? paymentMethods,
    DietaryPreferences? dietaryPreferences,
    bool? orderUpdatesEnabled,
    bool? mealRemindersEnabled,
    bool? offersEnabled,
  }) {
    return UserProfile(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      memberSince: memberSince,
      thrivePoints: thrivePoints ?? this.thrivePoints,
      addresses: addresses ?? this.addresses,
      paymentMethods: paymentMethods ?? this.paymentMethods,
      dietaryPreferences: dietaryPreferences ?? this.dietaryPreferences,
      orderUpdatesEnabled: orderUpdatesEnabled ?? this.orderUpdatesEnabled,
      mealRemindersEnabled: mealRemindersEnabled ?? this.mealRemindersEnabled,
      offersEnabled: offersEnabled ?? this.offersEnabled,
    );
  }
}
