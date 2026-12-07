# Hopkid-delivery-agent-app

Official **Hopkid Delivery Partner** mobile application built with **Flutter, Dart, Riverpod, MVVM, Clean Architecture, Dio, and GoRouter**.

## Brand & Design System

Standardized to the official **https://hopkid.in/** brand identity:
- **Primary Brand Teal**: `#3BA38B`
- **Deep Brand Teal**: `#057A70`
- **Accent Sun Gold**: `#FABF14`
- **Accent Berry**: `#A7144C`
- **Background & Surfaces**: `#F7F7F7`, `#EBF7F4`, `#FFFFFF`
- **Typography**: `Nunito` (bundled in `assets/fonts/Nunito-Variable.ttf`)
- **Icons**: `remixicon` exclusively (`lib/core/constants/app_icons.dart`)

## Architecture

```text
lib/
├── core/
│   ├── constants/   # AppColors, AppConstants, AppIcons
│   ├── theme/       # AppTypography (Nunito), AppTheme
│   ├── responsive/  # Responsive breakpoints & container
│   ├── routing/     # GoRouter + 4-tab StatefulShellRoute
│   ├── network/     # Dio ApiClient + FlutterSecureStorage token interceptor
│   └── widgets/     # Platform-independent HopkidAppBar, Buttons, States, BottomNav
├── data/
│   ├── datasources/ # Local secure storage & isolated demo fallback
│   └── repositories/# PartnerAuthRepositoryImpl, DeliveryRepositoryImpl
├── domain/
│   ├── entities/    # DeliveryPartner, DeliveryOrder, EarningsSummary, etc.
│   └── repositories/# Abstract contracts
└── presentation/    # Feature-based MVVM Views & Riverpod ViewModels
```

## Implemented Screens

1. **Splash Screen** (`Pick • Deliver • Earn` + auto session check)
2. **Login with Mobile Number** (Country code selector + 10-digit validation + Send OTP)
3. **OTP Verification** (4-digit OTP + 30s resend timer)
4. **Delivery Partner Dashboard** (Online/Offline toggle, Today's Overview, Bonus Banner, Incoming Order card)
5. **New Order Details** (45s countdown timer, Pickup & Delivery locations, Accept / Reject)
6. **Orders List & Order Details** (4-step progress tracker, Call pickup/customer, Mark as Picked Up)
7. **Navigate to Customer** (`Geolocator` GPS status, Call, WhatsApp, Google Maps navigation)
8. **Deliver Order** (Customer OTP verification + `image_picker` delivery proof photos)
9. **My Earnings** (Total, Today, Week, Month, Salary/Incentive/Bonus breakdown, Payout History)
10. **My Profile & Supporting Screens** (Edit Personal Details, Documents, Bank Account, Attendance Check-In/Out, Help & Support, Notifications, Logout)

## Running & Testing

```bash
flutter pub get
flutter run --dart-define=API_BASE_URL=https://api.hopkid.in/v1
flutter analyze --no-fatal-infos
flutter test
```

See [docs/API_ENDPOINTS.md](docs/API_ENDPOINTS.md) for the complete Delivery Partner REST API contract.
