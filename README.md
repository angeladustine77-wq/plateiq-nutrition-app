# PlateIQ: AI Calorie & Macro Coach

**Application ID:** `com.plateiq.nutrition`  
**Category:** Health & Fitness  
**Target SDK:** Android 16 (`targetSdk = 36`)  
**Play Billing Library:** `9.1.0` (`in_app_purchase: ^3.3.2`)

PlateIQ is a Flutter Android subscription app engineered around the highest-converting Google Play monetization and retention benchmarks for Health & Fitness:

- **Personalized 7-Step Onboarding Quiz** — Mifflin-St Jeor BMR/TDEE calculator, safe calorie floors, macro splits, hydration baseline, and projected goal date.
- **High-Converting Play-Compliant Paywall** — Pre-selected **Annual Pro (\$39.99/yr, 7-day free trial)**, **Monthly Pro (\$9.99/mo)**, **Lifetime Founding (\$89.99 one-time)**, transparent trial timeline, Restore Purchases, Manage Subscription deep link, and a one-time Day-0 **50% off first-year winback offer**.
- **Anti-Churn Daily Habit Loop** — Animated calorie ring & P/C/F macro bars, water tracker, logging streak, EMA-smoothed weight trendline chart, and Pro adaptive weekly check-ins.
- **Zero-Key Smart Meal Logger** — Offline natural-language meal parser (`"2 eggs, avocado toast, and a latte"`), USDA-grounded food database, and pluggable AI Vision photo scanner proxy (`--dart-define=VISION_API_URL=https://...`).
- **Sandbox Demo Billing Mode** — Lets reviewers and QA switch Free / 7-day Trial / Annual Pro / Lifetime states before live Play Console SKUs are connected.

## Store Assets (Play Console Ready)

| Asset | File | Spec |
| --- | --- | --- |
| Play Store App Icon | [`store_assets/play_store_icon_512.png`](store_assets/play_store_icon_512.png) | 512 × 512 px PNG |
| High-Res Icon Master | [`store_assets/icon_master_1024.png`](store_assets/icon_master_1024.png) | 1024 × 1024 px PNG |
| Feature Graphic | [`store_assets/feature_graphic_1024x500.png`](store_assets/feature_graphic_1024x500.png) | 1024 × 500 px PNG |
| Android Launcher Icons | `android/app/src/main/res/mipmap-*/ic_launcher.png` | mdpi – xxxhdpi |

## Key Documentation

- [`MUSE_HANDOFF.md`](MUSE_HANDOFF.md) — Copy-pasteable handoff brief for publishing & store listing setup
- [`PLAY_STORE_LAUNCH_GUIDE.md`](PLAY_STORE_LAUNCH_GUIDE.md) — SKU setup, regional PPP pricing, ASO copy, signing & growth experiments
- [`PRIVACY_POLICY_TEMPLATE.md`](PRIVACY_POLICY_TEMPLATE.md) — Ready-to-host Privacy Policy template for Google Play Console

## Build & Verify

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
# Production Google Play bundle (after configuring android/key.properties):
flutter build appbundle --release \
  --dart-define=VISION_API_URL=https://api.yourdomain.com/v1/scan-meal
```
