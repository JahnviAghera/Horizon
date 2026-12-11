# Horizon — Developer & AI Handoff Guide

**Owner / Developer:** Jahnvi Aghera (`AGHERA JAHNVI` on Google Play · `jahnviaghera` on Devpost)  
**GitHub Repository:** `https://github.com/JahnviAghera/Horizon`  
**Live GitHub Pages Site:** `https://jahnviaghera.github.io/Horizon/`  
- **Admin Console:** `https://jahnviaghera.github.io/Horizon/admin.html`  
- **Play Store Privacy Policy:** `https://jahnviaghera.github.io/Horizon/privacy.html`  
- **Play Store Terms & Conditions:** `https://jahnviaghera.github.io/Horizon/terms.html`  
**Workspace:** `/Users/jignahiteshaghera/Downloads/Horizon/app_horizon`  
**Supabase Project Ref:** `wyuyhcuucslruazybahj` (`https://wyuyhcuucslruazybahj.supabase.co`)

---

## 1. What Is Completed
- **Brand, Theme & Typography:**
  - `lib/widgets/horizon_background.dart`: Light Portal palette (`HorizonColors`), `HorizonThemeMode` (`night`, `moss`, `black`), `AnnotatedRegion<SystemUiOverlayStyle>` contrast on status bar, `HorizonMonogram` (Inter `'h'`), `HorizonLogo`.
  - `lib/widgets/horizon_lucide_icons.dart`: Custom `CustomPainter` vector icons built strictly to Lucide's `24 × 24` viewBox, `2px` stroke, round cap/join rules (`calmRelief`, `sleepyFace`, `balanceScale`, `lungs`, `breathWave`, `calmLotus`, `moonStar`, `cloudMoon`, `smile`, `zap`, `brain`, `messageSquare`, `wind`, `heart`, `activity`, `leaf`, `heartPulse`, `trendingUp`) so icons never render `[?]` on iOS/Android.
  - Native iOS (`AppIcon.appiconset`) & Android (`mipmap-*/ic_launcher.png`) launcher icons generated with the Inter `'h'` monogram over `assets/images/Light Portal.png`.
  - All emojis and fabricated stats/testimonials removed across `lib/`.
  - All purple gradients replaced with warm amber/orange Portal tones.
- **Scoring & Paywall Bypass:**
  - `lib/models/onboarding_flow_data.dart`: Asymptotic controlled-exhale scoring (`computeLungScore`) across `0.5s–45s`, nullable `measuredLungScore`, `computeCompositeReadiness`, and calibrated `recommendedBreathsTotal`.
  - `PaywallScreen` navigation commented out in `custom_plan_screen.dart` and `auth_screen.dart` (file retained for future activation).
- **Offline-First Supabase Backend & Research Layer:**
  - `lib/services/supabase_service.dart`: `HorizonSupabaseService` with `SharedPreferences` local cache (`horizon_local_user_state_v1`) + persistent FIFO outbox queue (`horizon_sync_queue_v1`).
  - `supabase/migrations/0001..0005`: Full schema (`profiles`, `lung_tests`, `breathing_sessions`, `favorites`, `reminders`, `user_consents`, `anonymized_research_sessions`, `suite_activities`, `wearable_biometrics`, `referrals`, `custom_notifications`, `device_push_tokens`, `closed_beta_testers`) with strict `(select auth.uid()) = user_id` RLS.
  - Edge Functions: `supabase/functions/send-email/index.ts` (5 HTML templates) and `supabase/functions/send-custom-notification/index.ts` (admin notification dispatcher).
- **Native Home Screen Widgets & Permissions:**
  - Android: `MainActivity.kt`, `HorizonBreathScoreWidgetProvider.kt`, `HorizonStreakWidgetProvider.kt`, XML layouts/providers, and `AndroidManifest.xml` permissions/receivers.
  - iOS: `AppDelegate.swift` (`widgets` + `wearables` HealthKit channels), `ios/HorizonWidgets/HorizonWidgets.swift`, `Info.plist` permissions, and App Group `group.com.example.appHorizon` entitlements.
- **GitHub Pages Landing & Admin Console (`docs/`):**
  - `docs/index.html`: Public landing page + Android Closed Testing (12 testers / 14 days) signup.
  - `docs/admin.html`: Supabase-connected admin dashboard for aggregate user/research insights and database-driven custom notifications.

---

## 2. Remaining Manual Environment Steps
1. **Apply Supabase Migrations & Edge Functions:**
   ```bash
   cd app_horizon
   supabase link --project-ref wyuyhcuucslruazybahj
   supabase db push
   supabase functions deploy send-email
   supabase functions deploy send-custom-notification
   ```
   Set `RESEND_API_KEY` in Supabase Edge Function secrets for HTML email delivery, and set `app_metadata.role = "admin"` on your admin user in Supabase Auth.
2. **Run with Runtime Keys:**
   ```bash
   flutter run --dart-define=SUPABASE_URL=https://wyuyhcuucslruazybahj.supabase.co --dart-define=SUPABASE_ANON_KEY=<YOUR_KEY>
   ```
3. **Add Audio Track Assets:** Download CC0 tracks (links in `DOCS.md`), save under `app_horizon/assets/audio/`, declare `- assets/audio/` in `pubspec.yaml`, and wire `just_audio` in `GuidedAudioPlayerScreen`.
4. **Xcode Signing (Paid Account Only for WidgetKit/TestFlight):** Open `ios/Runner.xcworkspace`, set your Team ID on `Runner`, and add the `HorizonWidgets` extension target to `Runner` if distributing with native iOS widgets.
