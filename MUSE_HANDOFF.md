# PlateIQ — Ready-to-Publish Handoff Brief (for Muse / Play Console)

## Repository & Direct Asset Links

- **GitHub Repo:** `https://github.com/angeladustine77-wq/plateiq-nutrition-app`
- **Play Store App Icon (512×512 PNG):** `https://raw.githubusercontent.com/angeladustine77-wq/plateiq-nutrition-app/main/store_assets/play_store_icon_512.png`
- **Feature Graphic (1024×500 PNG):** `https://raw.githubusercontent.com/angeladustine77-wq/plateiq-nutrition-app/main/store_assets/feature_graphic_1024x500.png`
- **Icon Master (1024×1024 PNG):** `https://raw.githubusercontent.com/angeladustine77-wq/plateiq-nutrition-app/main/store_assets/icon_master_1024.png`
- **Privacy Policy Template:** `https://raw.githubusercontent.com/angeladustine77-wq/plateiq-nutrition-app/main/PRIVACY_POLICY_TEMPLATE.md`

---

## Copy-Paste Store Listing Metadata

- **App Name (max 30 chars):** `PlateIQ: AI Calorie & Macro`
- **Package Name / Application ID:** `com.plateiq.nutrition`
- **Category:** `Health & Fitness`
- **Default Language:** `English (United States)`
- **Free or Paid:** `Free` (offers in-app subscriptions & one-time lifetime unlock)
- **Contains Ads:** `No`
- **Target API Level:** `Android 16 (API 36)`
- **Google Play Billing Library:** `9.1.0`
- **Short Description (max 80 chars):**  
  `Snap meals for instant macros, protein targets & adaptive weight-loss coaching.`
- **Full Description:**
  ```text
  PlateIQ makes hitting your calorie, protein, and weight goals effortless — without tedious manual food logging.

  KEY FEATURES
  • Personalized Nutrition Blueprint: Complete a 60-second setup quiz to calculate your Mifflin-St Jeor calorie target, protein floor, carb/fat split, hydration goal, and projected finish date.
  • Smart Text Meal Logger: Simply type "2 eggs, avocado toast, and a latte" to log accurate calories and macros in seconds.
  • AI Plate Scanner (Pro): Snap your meal for instant portion and macro estimates, backed by a curated USDA-grounded food database.
  • Smoothed Weight Trendline: Our EMA trend filter separates real fat loss from daily water fluctuations so you stay motivated.
  • Adaptive Weekly Check-Ins (Pro): Automatic weekly target guidance tuned to your real trend rate.
  • Daily Habit Loop: Track hydration, streaks, fiber, and favorite meals in one clean, fast dashboard.

  SUBSCRIPTION DETAILS
  PlateIQ Pro offers optional auto-renewing subscriptions (Annual with a 7-day free trial, or Monthly) and an optional one-time Lifetime Founding unlock via Google Play Billing. Cancel anytime in Play Store → Subscriptions.

  DISCLAIMER
  PlateIQ is a general wellness and nutrition tracking tool, not a medical device. Always consult a qualified healthcare professional before making major dietary changes.
  ```

---

## Google Play Console In-App Products & Subscriptions

| Type | Product ID | Base Plan / Offer | US Price |
| --- | --- | --- | --- |
| Subscription | `plateiq_pro_annual` | Base plan `annual`, 7-day free trial | `$39.99 / year` |
| Subscription | `plateiq_pro_annual` | Offer `winback-first-year-50` | `$19.99 Y1`, then `$39.99 / year` |
| Subscription | `plateiq_pro_monthly` | Base plan `monthly` | `$9.99 / month` |
| One-time product | `plateiq_pro_lifetime` | Non-consumable | `$89.99 once` |

*(See `PLAY_STORE_LAUNCH_GUIDE.md` for LATAM and India/SEA regional PPP pricing.)*

---

## Play Console Declarations Guide

- **Health Apps Declaration:** Check *Nutrition and Weight Management* (wellness/tracking only; not medical diagnosis or treatment).
- **Data Safety Form (current v1.0 offline-first build):**
  - Meal logs, weight entries, goals, and hydration are stored **locally on device** via `SharedPreferences`.
  - Purchases are processed directly by **Google Play Billing** (no credit card data handled by PlateIQ).
  - Update the Data Safety form before enabling a cloud backend or live AI Vision photo proxy.
- **Content Rating:** Everyone / PEGI 3 (nutrition & fitness tracker, no UGC or violence).
- **Target Audience:** 18+ (do not target children).

---

## Final Steps Before Public Production Release

1. Generate your **private release upload keystore** (`upload-keystore.jks`) locally — never commit it to GitHub or paste passwords into any chat.
2. Build the signed release bundle: `flutter build appbundle --release`.
3. Upload the `.aab` to Google Play Console (Internal / Closed testing track first).
4. Host your edited Privacy Policy at a public HTTPS URL and paste that URL into Play Console.
5. Before scaling paid subscriptions, connect server-side Google Play receipt verification (e.g., RevenueCat) and your own HTTPS Vision AI proxy (`--dart-define=VISION_API_URL=https://...`).
