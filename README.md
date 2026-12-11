<div align="center">
  <img src="app_horizon/ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png" width="110" height="110" alt="Horizon h monogram icon" style="border-radius: 26px;" />
  <h1>horizon</h1>
  <p><strong>Breathwork calibrated to your lungs.</strong><br/>Offline-first Flutter app, asymptotic exhale scoring, Supabase research backend, and native Home Screen widgets.</p>
  <p>
    <a href="https://jahnviaghera.github.io/Horizon/"><strong>Android Closed Beta Landing</strong></a> ·
    <a href="https://jahnviaghera.github.io/Horizon/admin.html"><strong>Insights &amp; Notifications Console</strong></a> ·
    <a href="https://jahnviaghera.github.io/Horizon/privacy.html"><strong>Privacy Policy</strong></a> ·
    <a href="https://jahnviaghera.github.io/Horizon/terms.html"><strong>Terms</strong></a>
  </p>
</div>

<hr />

<h2>Architecture &amp; Capabilities</h2>

<table>
  <thead>
    <tr>
      <th>Layer</th>
      <th>Implementation</th>
      <th>Key Files</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td><strong>Visual System</strong></td>
      <td>Dark &amp; Light Portal gradients, 10s smooth animated ambient glow, custom 24×24 Lucide-style <code>CustomPaint</code> vector glyphs, Inter <code>'h'</code> monogram splash &amp; launcher icons</td>
      <td><code>app_horizon/lib/widgets/horizon_background.dart</code><br/><code>app_horizon/lib/widgets/horizon_lucide_icons.dart</code></td>
    </tr>
    <tr>
      <td><strong>Lung Scoring</strong></td>
      <td>Asymptotic controlled-exhale curve (<code>0.5s–45s</code>) + weighted composite readiness (lung baseline, streak, daily goal)</td>
      <td><code>app_horizon/lib/models/onboarding_flow_data.dart</code></td>
    </tr>
    <tr>
      <td><strong>Offline-First Backend</strong></td>
      <td><code>SharedPreferences</code> cache + persistent FIFO outbox synced to Supabase Postgres (<code>wyuyhcuucslruazybahj</code>) with strict RLS, HTML email &amp; notification Edge Functions</td>
      <td><code>app_horizon/lib/services/supabase_service.dart</code><br/><code>app_horizon/supabase/migrations/0001..0005</code></td>
    </tr>
    <tr>
      <td><strong>Native OS Widgets &amp; Wearables</strong></td>
      <td>Android <code>AppWidgetProvider</code>s + Health Connect / BLE bridge; iOS <code>WidgetKit</code> extension + HealthKit bridge</td>
      <td><code>android/.../MainActivity.kt</code><br/><code>ios/HorizonWidgets/HorizonWidgets.swift</code></td>
    </tr>
    <tr>
      <td><strong>Automated Backups</strong></td>
      <td>Weekly GitHub Actions <code>pg_dump</code> + free-tier keep-alive workflow (set <code>SUPABASE_DB_URL</code> &amp; <code>SUPABASE_ANON_KEY</code> secrets)</td>
      <td><code>.github/workflows/supabase-backup.yml</code></td>
    </tr>
  </tbody>
</table>

<h2>Research Study Design (No Smartwatch Required)</h2>
<ul>
  <li><strong>Cohort A (Universal — All Phones):</strong> Timed controlled-exhale endurance (<code>lung_tests.exhale_seconds</code>), protocol adherence &amp; cadence (<code>completion_ratio</code>, <code>breaths_count</code>), and pre/post 1–5 stress ratings (<code>stress_delta</code>).</li>
  <li><strong>Cohort B (Optional Watch Subgroup):</strong> HealthKit / Health Connect / BLE heart rate, HRV, respiratory rate, and SpO₂ via <code>wearable_biometrics</code>.</li>
  <li><strong>Privacy-First Consent:</strong> Separate required Terms/Privacy from strictly opt-in pseudonymous research participation (<code>user_consents</code>).</li>
</ul>

<h2>Quickstart</h2>
<pre><code>cd app_horizon
flutter pub get
flutter analyze
flutter test
flutter run --dart-define=SUPABASE_URL=https://wyuyhcuucslruazybahj.supabase.co --dart-define=SUPABASE_ANON_KEY=&lt;YOUR_KEY&gt;</code></pre>

<p>See <a href="HANDOFF.md"><code>HANDOFF.md</code></a>, <a href="app_horizon/DOCS.md"><code>DOCS.md</code></a>, <a href="app_horizon/MARKETING_AND_APPSTORE.md"><code>MARKETING_AND_APPSTORE.md</code></a>, and <a href="IOS_AND_ANDROID_DISTRIBUTION.md"><code>IOS_AND_ANDROID_DISTRIBUTION.md</code></a> for full deployment instructions.</p>
