# PlateIQ — Google Play Launch & Subscription Monetization Guide

**Application ID:** `com.plateiq.nutrition`  
**Target SDK:** Android 16 (`targetSdk = 36`, Google Play required since Aug 31, 2026)  
**Billing Stack:** `in_app_purchase` 3.3.2 (`com.android.billingclient:billing:9.1.0`)

---

## 1. Why This Category Has the Highest Subscription Probability (2026 Data)

Based on RevenueCat's *State of Subscription Apps 2026* ($16B across 115,000+ apps), Adapty's 2026 benchmarks ($3B across 16,000+ apps), and Sensor Tower data:

| Metric | Health & Fitness | Google Play Median | Advantage |
| --- | --- | --- | --- |
| Download → Paid Conversion | **2.9%** | 0.9% | **3.2× higher** |
| Global Install LTV | **$1.21** | ~$0.31–$0.48 | **#1 category** |
| D14 / D60 RPI | **$0.48 / $0.66** | ~$0.22 / $0.31 | **2.1× higher** |
| Top-10% Revenue Concentration | **92.6%** | 94.5% (Lifestyle 97.9%) | **More room for indies** |
| Annual Plan Revenue Share | **61–67%** | Varies | **Predictable cash flow** |
| Hard Paywall vs Freemium Conv. | **10.7% vs 2.1%** | — | **5× Day-0 conversion** |

**Key anti-churn design built into PlateIQ:** AI-only apps earn +41% more per user but churn 30% faster. PlateIQ anchors the AI photo/text logger inside a *daily habit loop* (calorie ring, P/C/F macro pacing, hydration, streaks, EMA-smoothed weight trend, and weekly adaptive check-ins) so users stay subscribed for months.

---

## 2. Google Play Console Product & Pricing Setup

Create these products under **Play Console → Monetize → Products**:

| Type | Product ID | Base Plan / Offer | US Price | Purpose |
| --- | --- | --- | --- | --- |
| Subscription | `plateiq_pro_annual` | Base plan `annual`, **7-day free trial** offer | **$39.99 / yr** ($0.77/wk) | Primary revenue driver (pre-selected) |
| Subscription | `plateiq_pro_annual` | Offer ID `winback-first-year-50` | **$19.99 Y1**, then $39.99/yr | Day-0 dismiss welcome offer |
| Subscription | `plateiq_pro_monthly` | Base plan `monthly` | **$9.99 / mo** | Price anchor + flexible buyers |
| Subscription | `plateiq_pro_weekly` | Base plan `weekly` (optional A/B test) | **$3.99 / wk** | Optional impulse tier test |
| One-Time In-App Product | `plateiq_pro_lifetime` | Non-consumable | **$89.99 once** | Hybrid capture for sub-averse buyers |

### Regional PPP Pricing (Critical for Android!)
Using a flat US price destroys conversion in Android-heavy markets:

| Region | Annual Pro | Monthly Pro | Lifetime |
| --- | --- | --- | --- |
| **US / Canada / UK / EU / AU / CH** | $39.99 – $49.99 | $9.99 – $11.99 | $89.99 |
| **LATAM (BR / MX / CO)** | ~$18.99 – $22.99 eq. | ~$4.49 eq. | ~$49.99 eq. |
| **India / Southeast Asia** | ~$14.64 eq. (₹1,199) | ~$3.12 eq. (₹259) | ~$34.99 eq. |

*(Play Console supports automatic Purchasing Power Parity suggestions under each base plan's regional pricing editor.)*

---

## 3. Production Security & Architecture Checklist

1. **Server-Side Receipt Verification (Required before scaling):**  
   In `lib/services/billing_service.dart`, replace the client-only unlock in `_handlePurchaseUpdates` with a call to your backend (or **RevenueCat** `purchases_flutter`) verifying the Play purchase token via the Google Play Developer API.
2. **Secure AI Vision Proxy (Never ship API keys in APK):**  
   Pass your HTTPS proxy URL at build time:
   ```bash
   flutter build appbundle --release \
     --dart-define=VISION_API_URL=https://api.yourdomain.com/v1/scan-meal
   ```
   A tiny Cloudflare Worker or Firebase Function can call Gemini Flash Vision, enforce per-subscriber rate limits (prevents runaway variable AI costs), and return structured JSON macro estimates.
3. **Release Signing Keystore:**  
   Generate your upload key (keep it safe and out of git!):
   ```bash
   keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
   Then configure `android/key.properties` and reference it inside `android/app/build.gradle.kts` `signingConfigs.release`.
4. **Google Play App Policy Compliance:**
   - Include hosted **Privacy Policy** & **Terms of Service** URLs in Play Console and Settings.
   - Because PlateIQ calculates nutritional targets, complete Play Console's **Health Apps Declaration** honestly (it is a nutrition/fitness wellness tracker, *not* a medical device).
   - Keep subscription renewal terms clear and visible directly on the paywall (already implemented in `paywall_screen.dart`).
   - Do **not** remove the free account/data reset option; declare data safety accurately.
5. **15% Google Play Service Fee:**  
   Enroll in Google Play's **15% service fee tier** (applies to your first $1M/year AND auto-renewing subscriptions from day one!).

---

## 4. High-Converting ASO Play Store Listing

- **Title (30 chars max):** `PlateIQ: AI Calorie & Macro`
- **Short Description (80 chars max):** `Snap meals for instant macros, protein targets & adaptive weight-loss coaching.`
- **Screenshot Storyboard (5 slides):**
  1. *"Snap Your Plate. Know Every Macro."* — Clean meal scan overlay + instant kcal card
  2. *"Your Personalized Science-Backed Plan"* — Onboarding target reveal card (`1,840 kcal`)
  3. *"Type What You Ate in 2 Seconds"* — Smart text parser `"2 eggs, avo toast, latte"`
  4. *"Watch Real Progress, Not Water Weight"* — Smoothed EMA trendline chart
  5. *"Adaptive Weekly Check-Ins That Stick"* — Weekly coach card + streak badge

---

## 5. First 90-Day Monetization Experiments (Highest ROI)

1. **Test 7-day trial vs. 14-day trial** on `plateiq_pro_annual` (RevenueCat 2026 data shows longer trials convert meaningfully higher when paired with Day 3 & Day 5 push notifications).
2. **Test hard paywall vs. 3-free-scans soft paywall** after acquiring your first 1,000 installs.
3. **Add organic short-form distribution (TikTok / Reels / YouTube Shorts):** Record 10-second screen captures comparing fast-food or homemade meals scanned by PlateIQ — this is the #1 acquisition loop behind top-earning 2025/2026 indie nutrition apps.
4. **Watch Day-0 retention & cancellation reasons:** The majority of 3-day/7-day trial cancels happen on Day 0 — make sure the very first meal log completes in under 5 seconds.
