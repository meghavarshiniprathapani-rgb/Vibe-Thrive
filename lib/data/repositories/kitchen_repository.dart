import '../../domain/models/cart_item.dart';
import '../../domain/models/menu_item.dart';
import '../../domain/models/order.dart';
import '../../domain/models/subscription.dart';
import '../../domain/models/user.dart';

/// Swappable repository contract for Vibe&Thrive backend integration.
/// Replace [MockKitchenRepository] with a REST/Firebase/Supabase implementation
/// without changing any UI or state logic.
abstract interface class KitchenRepository {
  List<MenuItem> getMenuItems();
  List<PromoBanner> getPromoBanners();
  List<Coupon> getAvailableCoupons();
  List<KitchenOrder> getInitialOrders();
  ActiveSubscription? getInitialSubscription();
  UserProfile getInitialUserProfile();
  SubscriptionQuote calculateSubscriptionQuote({
    required SubscriptionGoal goal,
    required PlanDuration duration,
    required MealSlotPreference slotPreference,
    required bool isVegOnly,
  });
}
