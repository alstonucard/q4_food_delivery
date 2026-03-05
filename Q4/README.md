# Q4 — FoodRush: AI-Scaffolded Food Delivery App

## Overview

This deliverable uses **GitHub Copilot (Claude Sonnet 4.6 model)** inside VS Code to scaffold a complete Flutter food delivery application from scratch.

---

## How I Approached This Question

### 1. AI-Driven Scaffolding
All code was generated with GitHub Copilot via a detailed initial prompt, then refined through iterative follow-up instructions (see `prompt.md`). No code was written manually.

### 2. Architecture Decisions
| Decision | Choice | Reason |
|---|---|---|
| State management | `ChangeNotifier` + `ListenableBuilder` | Zero extra dependencies; built into Flutter |
| Images | Gradient containers + emoji | Works offline; no network permission needed |
| Navigation | `Navigator.push` / `pushAndRemoveUntil` | Simple enough for 4 screens; no router package needed |
| Fonts | `google_fonts` (Poppins) | One dependency; significant visual uplift |
| Design system | Material 3 + custom brand tokens | Consistent, modern, easy to extend |

### 3. File Structure
```
lib/
├── main.dart                         # App entry point
├── theme/
│   └── app_theme.dart                # Centralised colours, text styles, component themes
├── models/
│   ├── menu_item.dart                # MenuItem data class
│   ├── restaurant.dart               # Restaurant data class
│   └── cart.dart                     # Cart (ChangeNotifier) + CartEntry
├── data/
│   └── mock_data.dart                # 6 restaurants × 4–6 menu items each
└── screens/
    ├── restaurant_list_screen.dart   # Screen 1 — browse & search restaurants
    ├── food_menu_screen.dart         # Screen 2 — per-restaurant menu & add to cart
    ├── checkout_screen.dart          # Screen 3 — review cart, payment, place order
    └── order_tracking_screen.dart    # Screen 4 — animated status stepper + map
```

### 4. Key UI Features
- **Restaurant List**: Location header, search bar, category filter chips, promo banner, restaurant cards with gradient image placeholders, rating badge, closed overlay
- **Food Menu**: SliverAppBar with restaurant hero, tab bar by category, per-item quantity controls, sticky "View Cart" bottom bar
- **Checkout**: Delivery address, cart items with +/−/delete, payment method selector, animated price breakdown, loading spinner on "Place Order"
- **Order Tracking**: Live countdown ETA card with pulse animation, custom-painted map with route and pins, 4-step animated progress stepper, rider info card, detail summary

---

## Running the App

```bash
# From the project root (one directory above Q4/)
flutter pub get
flutter run
```

Tested targets: **iOS Simulator**, **Android Emulator**, **Chrome (web)**

---

## Source Code Location

The complete Flutter project source is the **root of this repository** (parent of this `Q4/` folder):

```
food_delivery/          ← full Flutter project root
├── lib/                ← all Dart source code
├── pubspec.yaml
└── Q4/
    ├── prompt.md
    ├── README.md       ← you are here
    ├── recording/
    └── source -> ../  (the root IS the source)
```

A copy of the `lib/` directory and `pubspec.yaml` is also provided in `Q4/source/` for convenience.

---

## Recording

See `recording/` folder for the screen recording file demonstrating the app running on the iOS Simulator.
