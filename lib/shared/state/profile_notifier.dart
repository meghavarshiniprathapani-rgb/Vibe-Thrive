import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/user.dart';
import 'app_providers.dart';

class ProfileNotifier extends Notifier<UserProfile> {
  @override
  UserProfile build() {
    return ref.watch(kitchenRepositoryProvider).getInitialUserProfile();
  }

  void updateProfile({
    required String name,
    required String email,
    required String phone,
  }) {
    state = state.copyWith(name: name, email: email, phone: phone);
  }

  void setDefaultAddress(String addressId) {
    final updated = state.addresses
        .map((a) => a.copyWith(isDefault: a.id == addressId))
        .toList();
    state = state.copyWith(addresses: updated);
  }

  void addAddress({
    required String label,
    required String addressLine,
    required String area,
    required String landmark,
  }) {
    final newAddr = DeliveryAddress(
      id: 'addr-${DateTime.now().millisecondsSinceEpoch}',
      label: label,
      addressLine: addressLine,
      area: area,
      landmark: landmark,
      isDefault: true,
    );
    final updated = [
      ...state.addresses.map((a) => a.copyWith(isDefault: false)),
      newAddr,
    ];
    state = state.copyWith(addresses: updated);
  }

  void deleteAddress(String addressId) {
    if (state.addresses.length <= 1) return;
    final remaining =
        state.addresses.where((a) => a.id != addressId).toList();
    final hasDefault = remaining.any((a) => a.isDefault);
    state = state.copyWith(
      addresses: hasDefault
          ? remaining
          : remaining
              .asMap()
              .entries
              .map((e) => e.value.copyWith(isDefault: e.key == 0))
              .toList(),
    );
  }

  void setDefaultPaymentMethod(String methodId) {
    final updated = state.paymentMethods
        .map(
          (p) => SavedPaymentMethod(
            id: p.id,
            title: p.title,
            subtitle: p.subtitle,
            type: p.type,
            isDefault: p.id == methodId,
          ),
        )
        .toList();
    state = state.copyWith(paymentMethods: updated);
  }

  void updateDietaryPreferences(DietaryPreferences prefs) {
    state = state.copyWith(dietaryPreferences: prefs);
  }

  void earnPoints(int points) {
    state = state.copyWith(thrivePoints: state.thrivePoints + points);
  }

  void updateNotifications({
    bool? orderUpdates,
    bool? mealReminders,
    bool? offers,
  }) {
    state = state.copyWith(
      orderUpdatesEnabled: orderUpdates,
      mealRemindersEnabled: mealReminders,
      offersEnabled: offers,
    );
  }
}

final profileProvider =
    NotifierProvider<ProfileNotifier, UserProfile>(ProfileNotifier.new);
