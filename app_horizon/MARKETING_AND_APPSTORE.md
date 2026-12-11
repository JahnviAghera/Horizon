# Horizon — Marketing Strategy, ASO & Android Closed Testing Plan

## 1. Honest Product Positioning
**Positioning:** *Guided Respiratory Conditioning & Breath-Control Training.*  
**Why this works:** Horizon does **not** make unverified medical hardware claims or promise smartwatch-free HRV. Instead, it markets what the app genuinely measures on every phone: **timed controlled-exhale endurance (Lung Score)**, **5-minute paced breathing protocols (Coherent, Box, 4-7-8)**, **pre/post calm check-ins**, **offline-first reliability**, and **optional smartwatch sync**.

---

## 2. App Store Optimization (ASO) — Google Play & App Store

### Google Play Listing (Launch Priority #1)
- **App Title (30 chars max):** `Horizon: Breathwork & Calm`
- **Short Description (80 chars max):** `5-min guided breathing, exhale lung test & offline calm sessions.`
- **Full Description:**
  > Build steadier focus, calmer evenings, and deeper sleep in just 5 minutes a day.
  >
  > **Calibrated to Your Breathing:** Measure your controlled exhale with Horizon's interactive Lung Test to track endurance over time.  
  > **Evidence-Inspired Protocols:** Practice Coherent Breathing, Box Breathing, and 4-7-8 pacing with visual and haptic rhythm cues.  
  > **Works Anywhere—Online or Offline:** Every session saves locally first and syncs smoothly when you reconnect.  
  > **Home Screen Widgets & Optional Watch Sync:** Keep your Breath Score and streak on your home screen, and optionally sync Apple Health or Android Health Connect metrics.
- **Primary Keywords:** `breathwork, breathing exercises, box breathing, 4-7-8 breathing, lung capacity test, stress relief, sleep breathing, offline meditation, coherent breathing`

---

## 3. Launch Roadmap: Android Closed Testing First
1. **Week 1–2 (Play Store Closed Testing Gate):**
   - Upload signed `.aab` (`flutter build appbundle --release`) to **Play Console → Closed testing**.
   - Publish `https://jahnviaghera.github.io/Horizon/` (from `docs/index.html`) so 12–20 early testers submit their Play Store Gmail into `public.closed_beta_testers`.
   - Submit `https://jahnviaghera.github.io/Horizon/privacy.html` and `https://jahnviaghera.github.io/Horizon/terms.html` in Google Play Console App Content / Store Listing.
   - Maintain 12+ opted-in testers for 14 continuous days while monitoring adherence & crash-free stability in `https://jahnviaghera.github.io/Horizon/admin.html`.
2. **Week 3 (Production & Portfolio Launch):**
   - Apply for Google Play Production access (`AGHERA JAHNVI` developer account).
   - Share case study on Devpost (`jahnviaghera`), LinkedIn, and Product Hunt highlighting offline-first Supabase + custom Lucide vector system + native Android AppWidgets.
3. **iOS Distribution:**
   - Free distribution via **GitHub Pages PWA** or **SideStore** (`IOS_AND_ANDROID_DISTRIBUTION.md`), upgrading to App Store + TestFlight once ready for the \$99/year Apple Developer Program.
