# FreshCut

A Flutter app for finding nearby meat shops and placing orders. iOS and
Android only — no web target.

## Stack

| Concern | Choice |
|---|---|
| Language / SDK | Dart 3.12, Flutter 3.44 (`sdk: ^3.12.2`) |
| State management | Riverpod 2 (`flutter_riverpod`), plain `StateNotifierProvider`/`FutureProvider`/`StreamProvider` — no codegen |
| Routing | `go_router`, with custom fade/slide `CustomTransitionPage`s and an auth-aware `redirect` |
| Local persistence | `hive` (cart, JSON-encoded, no generated adapters) + `shared_preferences` (flags: onboarding seen, session, theme) |
| Networking | `dio` is wired in as the HTTP client of choice; all data currently comes from a **mock service layer** (see below) so the app runs with zero backend |
| Maps / location | `geolocator` for permission + position, `flutter_map` (open-source, OpenStreetMap raster tiles) for the map view — no API key needed |
| Styling | Material 3 with a custom crimson/gold palette and an `AppPalette` theme extension (gradients, glass, shadows); `google_fonts` (Playfair Display for display type, Manrope for UI); light + dark themes. Reusable motion/3D kit in `lib/widgets/premium/` (`Tilt3D`, `Entrance`, `PressScale`, `GlassPanel`, `AuroraBackground`, `Orb3D`, `AnimatedNumber`, `FloatingNavBar`), all honouring the OS reduce-motion setting |

## Project structure

```
lib/
  main.dart                 # bootstraps prefs/hive, runs the app
  app.dart                  # MaterialApp.router, theme, text-scale clamp
  core/
    constants/               app-wide constants (keys, business rules)
    theme/                   AppTheme (M3 ColorScheme), AppSpacing scale
    routing/                 AppRoutes + GoRouter config + page transitions
  models/                    Shop, MenuItem, CartItem, Order, AppUser, Address
  data/mock/                 MockData — seeded shops, menu items, addresses
  services/                  ShopService, AuthService, OrderService,
                              LocationService, storage/ (Hive + SharedPreferences)
  state/                     Riverpod providers/controllers, one file per concern
  screens/                   One folder per flow, matching the 10 required screens
  widgets/                   Reusable, named UI components (ShopCard, MenuList, ...)
test/
  widget_test.dart           Smoke test: app boots to splash without throwing
```

This is a light MVVM split: **models** are plain data, **services** are the
"backend" seam, **state/** controllers are the ViewModels (they own
`StateNotifier`/business logic and expose immutable state), and
**screens/widgets** are the View layer — `ConsumerWidget`s that only read
providers and call controller methods, no business logic inline.

## Run it

```bash
flutter pub get
flutter run                 # pick a connected iOS/Android device or emulator
```

No API keys or backend are required to run the golden path (splash →
onboarding → login → home → shop → menu item → cart → checkout → tracking)
end to end — everything is served by `MockShopService`, `MockAuthService`,
and `MockOrderService` with simulated network latency
(`AppConstants.mockNetworkDelay`).

Demo login: any email + a password of 4+ characters (`MockAuthService` only
checks length). Sign-up requires 6+ characters. Phone OTP verification (on
sign-up) accepts the fixed demo code `1234`.

## Maps

Both List and Map views on Home work out of the box — no API key, no native
setup. The Map view (`_ShopMapView` in `lib/screens/home/home_screen.dart`)
renders raster [OpenStreetMap](https://www.openstreetmap.org/copyright)
tiles via [`flutter_map`](https://pub.dev/packages/flutter_map), with a
"you are here" dot, color-coded shop pins (open vs. closed), a recenter FAB,
and the required OSM attribution overlay.

For production traffic, swap the `tile.openstreetmap.org` URL for a
dedicated tile provider with a usage policy suited to an app (OSM's own
tile server is rate-limited and meant for light/dev use) — e.g.
[MapTiler](https://www.maptiler.com/), [Stadia Maps](https://stadiamaps.com/),
or a self-hosted [OpenFreeMap](https://openfreemap.org/) instance. Only the
`urlTemplate` (and optionally `additionalOptions`/subdomains for an API key)
in the `TileLayer` needs to change.

Location permission strings are already declared:
`ACCESS_FINE_LOCATION`/`ACCESS_COARSE_LOCATION` in the Android manifest, and
`NSLocationWhenInUseUsageDescription` in `ios/Runner/Info.plist`.

## Production build

```bash
flutter clean
flutter pub get

# Android — app bundle for Play Store
flutter build appbundle --release

# Android — standalone APK (e.g. for internal distribution)
flutter build apk --release --split-per-abi

# iOS — requires Xcode + a signing team configured in ios/Runner.xcworkspace
flutter build ipa --release
```

### Build flavors

For separate dev/staging/prod backends, add flavors rather than hardcoding a
base URL:

```bash
flutter run --flavor dev --dart-define=API_BASE_URL=https://dev.api.freshcut.app
flutter build appbundle --flavor prod --dart-define=API_BASE_URL=https://api.freshcut.app
```

Wire `String.fromEnvironment('API_BASE_URL')` into a `Dio` `BaseOptions.baseUrl`
inside a real `ApiShopService`/`ApiOrderService` implementation, then swap the
`Provider<ShopService>` / `Provider<OrderService>` overrides in
`lib/state/service_providers.dart` per flavor. Android flavors also need
matching `productFlavors` blocks in `android/app/build.gradle.kts`; iOS needs
matching schemes/configurations in Xcode.

## Swapping mock data for a real API

Every mock service implements a small abstract interface
(`ShopService`, `AuthService`, `OrderService` in `lib/services/`). A real
backend only needs to satisfy the same interface — nothing in `state/` or
`screens/` changes. Suggested REST shape:

```
GET  /shops?lat={lat}&lng={lng}&radiusKm=10
     -> Shop[]                      (server computes/orders by distance if desired;
                                      client also re-sorts client-side for instant UX)
GET  /shops/{shopId}
     -> Shop
GET  /shops/{shopId}/menu
     -> MenuItem[]

POST /auth/login          { email, password }        -> { user, token }
POST /auth/signup         { name, email, password }  -> { user, token }
POST /auth/otp/send       { phone }                  -> 204
POST /auth/otp/verify     { phone, code }             -> { verified: bool }

POST /orders               { shopId, items[], addressId, paymentMethod }
     -> Order
GET  /orders                -> Order[]
GET  /orders/{orderId}      -> Order
GET  /orders/{orderId}/track  (Server-Sent Events or WebSocket)
     -> stream of { status: OrderStatus }
```

`MenuItem`, `CartItem`, and `Order` all have `toJson`/`fromJson` (or are
trivial to add — `Shop`/`AppUser` currently don't need serialization since
they're never persisted, only cached in-memory by providers).

## Accessibility notes baked in

- Text scaling respects the system setting, clamped to 0.9x–1.3x
  (`app.dart`) so layouts don't break at very large accessibility sizes.
- Interactive controls (`QuantityStepper`, `AvailabilityBadge`, `ShopCard`)
  carry explicit `Semantics` labels and never rely on color alone to convey
  state (icon + text pairing for availability/status).
- Tap targets on steppers and quick-add buttons are sized for touch (≥32dp
  visual, ≥44dp effective via `InkWell`/`Material` padding).
- Contrast-checked Material 3 color roles are used throughout instead of
  raw hex values, so both light and dark themes stay AA-compliant.

## What's stubbed vs. real

| Feature | Status |
|---|---|
| Nearby search, sort, filter, cart, checkout, order tracking UI/state | Fully wired, backed by mock services |
| Location permission flow | Real (`geolocator`), with graceful fallback to an approximate location |
| Cart persistence across restarts | Real (Hive) |
| Auth | Mock (`MockAuthService`) — swap for Firebase Auth/your identity provider |
| Payment | UI only (method selection) — no payment SDK integrated |
| Map view | Real — OpenStreetMap tiles via `flutter_map`, no API key |
| Push notifications for order status | Not implemented — `OrderService.trackOrder` simulates live status via a `Stream` instead |

## Admin panel (shop owners)

Shop-owner accounts sign in to the same app but see a separate admin shell
instead of the customer experience — there's no second app or web target to
maintain, and it reuses every model/service the customer side already has.

**Demo login:** shop owners sign in on a separate screen, not the customer
Login screen — tap "Shop owner? Sign in here" on Login, or go straight to
`/admin/login`. Any email + a 4+ character password on that screen signs in
as `UserRole.owner`, pre-linked to `shop_1` (Fresh Cut Butchery); try
`owner@freshcut.app` / `demo1234` (pre-filled). `AppRouter`'s redirect then
keeps owner and customer accounts in separate route trees even via deep
links — an unauthenticated visit to any `/owner/*` path bounces to
`/admin/login` instead of the customer `/login`.

| Tab | What it does |
|---|---|
| **Orders** | Incoming queue split into "Needs action" vs. "History"; owners advance each order through the same `OrderStatus` steps the customer sees on tracking (confirm → preparing → out for delivery → delivered), or cancel it. |
| **Menu** | Add/edit/delete menu items, grouped by category, with an inline in-stock/out-of-stock switch — no separate "publish" step. |
| **Shop** | Edit name, description, contact, address, business hours, delivery radius, and tags; a manual "temporarily closed" switch independent of business hours. |
| **Insights** | Stat tiles (today's orders/revenue, total orders, avg. order value), a 7-day revenue trend, and top items/customers — all derived client-side from the order list, no separate analytics backend. |

This ships against the same `ShopService`/`OrderService` mock interfaces as
the customer app (`updateShop`, `addMenuItem`/`updateMenuItem`/`deleteMenuItem`,
`ordersForShop`, `updateOrderStatus`) — a real backend only needs to implement
those methods, matching the "swap the mock, keep the UI" approach described
above. `MockOrderService` seeds a handful of orders for `shop_1` on startup so
the Orders queue and Insights dashboard aren't empty on first login.

**Known limitation of the demo backend:** `MockShopService`/`MockOrderService`
hold in-memory state per app session (not persisted to Hive/prefs like the
cart is), so owner edits reset on a full restart, same as the rest of the
mock data.
