# Vibe&Thrive — Customer Mobile Application

Customer-facing Flutter application built to digitize **Vibe&Thrive**'s established cloud kitchen food ordering and daily meal subscription services.

## Design Identity
- **Palette**: Deep Forest Green (`#143A2E`), Warm Terracotta (`#C85A32`), and Warm Cream (`#FBF8F3`)
- **Typography & Indicators**: Indian INR (`₹`) currency formatting, FSSAI-style Veg / Non-Veg square-dot badges, macro pills (protein & calories), warm bordered Material 3 cards.
- **Bundled Studio Assets**: Cohesive editorial food photography stored offline under `assets/images/`.

## Core Features
1. **Onboarding / Returning Sign-In**: Brand hero entry with mobile + OTP mock flow (`4829`) and guest browsing.
2. **Menu & Discovery (`Home` + `Search`)**: Delivery hub selector, live kitchen status badge, promo banner carousel, active meal plan shortcut strip, dietary filter chips (`Pure Veg`, `High Protein`, `Vegan`, `Low Carb`, `Gluten-Free`, `Balanced`), live search & sorting, and customizable Dish Detail sheets (base grain, protein boosters, spice level, cooking instructions, live macro updates).
3. **Cart & Checkout**: Free delivery progress meter (`₹499`), coupon offers (`VIBE15`, `THRIVE100`, `FRESH50`), eco-friendly cutlery opt-in, scheduled delivery slots, rider tip, itemized 5% GST bill summary, payment method switcher, and instant order confirmation.
4. **Meal Subscriptions (`Plans`)**:
   - **Active Plan Dashboard**: Meal balance progress ring, Delivered / Skipped / Per-Meal stats, Pause / Resume control, cutoff policy reminder, and an interactive upcoming schedule where customers can **swap dishes** or **skip/restore days**.
   - **Plan Builder**: Choose track (`Balanced Everyday`, `High-Protein Fitness`, `Plant-Powered Veg`, `Light & Low-Carb`), veg preference, delivery slot (`Lunch`, `Dinner`, `Both`), and duration (`Weekly`, `2 Weeks`, `Monthly`) with live dynamic savings quotes.
5. **Orders & Live Tracking**: Segmented **À la Carte** vs **Meal Plan Deliveries** tabs, 1-tap Reorder, itemized receipts, and a 5-stage live kitchen & delivery tracker (`Order Confirmed` → `Freshly Prepared` → `Quality Check & Packed` → `Out for Delivery` → `Delivered`) with demo status simulation.
6. **Account & Preferences**: Thrive Points balance, Saved Addresses (switch & add new), Dietary & Allergen preferences, notification toggles, and Indiranagar Kitchen Support / FSSAI info.

## Architecture
Feature-first Clean Architecture using **Flutter 3.44+**, **Riverpod 3** (`Notifier` / `NotifierProvider`), and **GoRouter** (`StatefulShellRoute`):

```text
lib/
├── core/         # Colors, Material 3 theme, routing, constants, INR/date formatters
├── domain/       # Immutable models (MenuItem, CartItem, KitchenOrder, Subscription, UserProfile)
├── data/         # Abstract KitchenRepository contract + MockKitchenRepository
├── shared/       # Riverpod providers/notifiers + reusable brand & food UI widgets
└── features/     # welcome, shell, home, cart, subscriptions, orders, profile
```

### Connecting to a Live Backend
Implement `KitchenRepository` in `lib/data/repositories/kitchen_repository.dart` (REST API, Firebase, or Supabase) and override `kitchenRepositoryProvider` in `lib/main.dart` inside `ProviderScope(overrides: [...])`.

## Running & Verifying
```bash
flutter pub get
flutter analyze
flutter test
flutter run
```
