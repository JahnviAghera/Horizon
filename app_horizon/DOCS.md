# Horizon (`app_horizon`) — Architecture & Research Documentation

## 1. Architecture Overview
Horizon is an offline-first Flutter breathwork application (`lib/main.dart`) paired with a Supabase Postgres backend (`supabase/migrations/0001..0005`), native Android AppWidgets / Health Connect bridge, native iOS WidgetKit / HealthKit bridge, and a static GitHub Pages landing & admin portal (`https://jahnviaghera.github.io/Horizon/`).

### Key Modules
- **Theme & Custom Icons:** `lib/widgets/horizon_background.dart`, `lib/widgets/horizon_lucide_icons.dart` (24×24 viewBox, `2.0px` stroke, round caps/joins).
- **Calibration & Scoring (`lib/models/onboarding_flow_data.dart`):**
  - `computeLungScore(double seconds)` maps controlled exhale duration to `12–100` using `100 * (1 - e^(-0.118 * s))`.
  - `computeCompositeReadiness(...)` weights lung baseline (`60%`), 14-day streak (`25%`), and today's goal completion (`15%`).
- **Offline-First Repository (`lib/services/supabase_service.dart`):**
  - Every write updates `_progress`, `_consent`, `_reminders`, and `_favorites` immediately in `SharedPreferences` + refreshes native widgets via `HorizonWidgetBridge.syncMetrics(...)`, while appending idempotent sync jobs to `horizon_sync_queue_v1`.
- **Legal & Research Consent (`lib/screens/research_consent_screen.dart`):**
  - Separates mandatory Terms & Privacy from optional `research_opt_in` (default `false`), withdrawable anytime from Settings.

---

## 2. Research Paper Methodology (Honest Cohort Design)
Horizon supports a two-cohort longitudinal study **without requiring users to own a smartwatch**:
- **Cohort A (All Users — No Wearable Required):**
  1. **Controlled Exhale Endurance (`lung_tests.exhale_seconds`):** Touch-and-hold timing yielding a reproducible `0–100` baseline & follow-up trajectory.
  2. **Protocol Adherence & Dose (`breathing_sessions.completion_ratio`, `adherence_status`, `breaths_count`, `inhale_seconds`, `exhale_seconds`):** Measures real completed vs. target seconds.
  3. **Pre/Post Autonomic Shift (`pre_stress_rating`, `post_stress_rating` 1–5):** Direct Ecological Momentary Assessment (EMA) stress delta (`pre - post`).
- **Cohort B (Optional Smartwatch Subgroup via `wearable_biometrics`):**
  - Users with Apple Watch, Wear OS, Samsung, Garmin, or BLE HR monitors (`0x180D`) optionally contribute resting HR, HRV (`hrv_rmssd_ms`), respiratory rate, and `SpO2`.
- **Anonymization View:** `public.anonymized_research_sessions` (`security_invoker = true`) exports only salted participant hashes for opted-in users, never emails or names.

---

## 3. Royalty-Free CC0 Audio Sources for Guided Tracks
- **Freesound.org (Filter: License = Creative Commons 0 / CC0):**
  - Singing bowls, ocean waves, rain ambience, and river loops: `https://freesound.org/search/?q=singing+bowl+meditation&f=license:%22Creative+Commons+0%22`
  - Rain / ocean CC0 search: `https://freesound.org/search/?q=ocean+waves+rain+ambient&f=license:%22Creative+Commons+0%22`
- **Pixabay Audio (Pixabay Content License — Commercial Safe, No Attribution Required):**
  - Ambient & meditation loops: `https://pixabay.com/music/search/meditation/` and `https://pixabay.com/music/search/ambient%20calm/`
- **Mixkit (Free Sound Effects & Ambient):** `https://mixkit.co/free-sound-effects/meditation/`
