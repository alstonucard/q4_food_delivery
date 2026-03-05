# AI Prompt Used — FoodRush Flutter App

**Tool Used:** GitHub Copilot (Claude Sonnet 4.6) inside VS Code

---

## Initial Prompt

> Build me a simple and better UI design based on this requirement:
>
> Topic: Using generative AI to scaffold a complete Flutter application. Build a Food Delivery Flutter app containing the following screens:
>
> 1. **Restaurant List** — Display a list of restaurants with name, image, rating, and cuisine type
> 2. **Food Menu** — Tapping a restaurant shows its menu items with name, image, price, and an "Add to Cart" button
> 3. **Checkout** — Shows selected items, quantities, subtotal, delivery fee, and total with a "Place Order" button
> 4. **Order Tracking** — After placing an order, show a tracking screen with order status and a map or progress indicator
>
> The app may use mock/hardcoded data — no backend integration is required.

---

## Iterative Refinements

### Refinement 1 — Design Language
After initial scaffolding, I requested:
> Use Material 3, a warm orange brand colour scheme (`#FF6B35`), `google_fonts` (Poppins), and gradient-coloured placeholder containers with emoji instead of network images, so the app works offline reliably.

### Refinement 2 — Cart State Management
> Don't use the `provider` package — keep it dependency-free by using Flutter's built-in `ChangeNotifier` + `ListenableBuilder` for reactive cart updates.

### Refinement 3 — Order Tracking Animation
> On the Order Tracking screen, auto-advance the stepper every 4 seconds to demonstrate the live status progression, and add a pulsing delivery icon using `AnimationController`.

### Refinement 4 — Map Placeholder
> Replace the real map dependency with a custom `CustomPainter` that draws a grid (simulating a map), a bezier route path, and named pins for restaurant and home — works without any map SDK.

### Refinement 5 — UX Polish
> Add: a promo banner on the Restaurant List screen, a "View Cart" sticky bottom bar on the Food Menu screen, a restaurant closed overlay, a cart badge on the appbar, and an animated loading spinner when placing an order.
