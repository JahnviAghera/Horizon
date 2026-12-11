import 'package:app_horizon/models/horizon_app_state.dart';
import 'package:app_horizon/screens/customization_sheet.dart';
import 'package:app_horizon/screens/horizon_primary_button.dart';
import 'package:app_horizon/screens/referral_leaderboard_screen.dart';
import 'package:app_horizon/screens/reminders_sheet.dart';
import 'package:app_horizon/screens/research_consent_screen.dart';
import 'package:app_horizon/screens/welcome_screen.dart';
import 'package:app_horizon/services/supabase_service.dart';
import 'package:app_horizon/services/wearable_service.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

/// Settings screen accessible from the `You` tab menu button.
class SettingsScreen extends StatefulWidget {
  final HorizonCustomization customization;
  final List<ReminderItem> reminders;
  final ValueChanged<HorizonCustomization>? onCustomizationChanged;
  final ValueChanged<List<ReminderItem>>? onRemindersChanged;

  const SettingsScreen({
    super.key,
    this.customization = const HorizonCustomization(),
    this.reminders = const [],
    this.onCustomizationChanged,
    this.onRemindersChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late HorizonCustomization _customization;
  late List<ReminderItem> _reminders;
  bool _healthSync = false;
  String _selectedIcon = 'Portal';

  @override
  void initState() {
    super.initState();
    _customization = widget.customization;
    _reminders = List<ReminderItem>.from(widget.reminders);
    _healthSync = HorizonWearableService.instance.isConnected;
  }

  void _showDeleteAccountSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1A1B3E), Color(0xFF090A18)],
          ),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const HorizonGlassOrbCard(scale: 0.78),
            const SizedBox(height: 14),
            const Text(
              'Delete your account?',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your streak, scores and favourites will be\nremoved. This can’t be undone.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: HorizonColors.mutedText,
                fontSize: 13,
                fontFamily: 'Inter',
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () async {
                  await HorizonSupabaseService.instance
                      .deleteAccountAndClearLocal();
                  if (!mounted) return;
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                    (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: const Color(0xFFFF6663),
                  foregroundColor: Colors.white,
                  shape: const StadiumBorder(),
                ),
                child: const Text(
                  'Delete Account',
                  style: TextStyle(
                    fontSize: 15,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Keep My Account',
                style: TextStyle(
                  color: HorizonColors.secondaryText,
                  fontSize: 13.5,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _initialsFromName(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'H';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final progress = HorizonSupabaseService.instance.progress;
    final initials = _initialsFromName(progress.displayName);

    return HorizonBackground(
      child: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      LucideIcons.chevronLeft,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
                const Text(
                  'Settings',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Profile card driven by real user state
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  colors: [Color(0xFF1F2B64), Color(0xFF161D46)],
                ),
                border: Border.all(
                  color: HorizonColors.accentBlue.withValues(alpha: 0.7),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: const Color(0xFF3878F7),
                    child: Text(
                      initials,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        progress.displayName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Level ${progress.level} · ${progress.totalMinutes} min practiced',
                        style: const TextStyle(
                          color: HorizonColors.secondaryText,
                          fontSize: 12,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            _SettingsGroup(
              children: [
                _SettingsRow(
                  icon: LucideIcons.bellRing,
                  iconBg: const Color(0xFFEA6E2C),
                  title: 'Reminders',
                  trailingText: '${_reminders.length} on',
                  onTap: () async {
                    final updated = await showRemindersSheet(
                      context,
                      current: _reminders,
                    );
                    if (updated != null && mounted) {
                      setState(() => _reminders = updated);
                      widget.onRemindersChanged?.call(updated);
                      await HorizonSupabaseService.instance
                          .saveReminders(updated);
                    }
                  },
                ),
                _SettingsRow(
                  icon: LucideIcons.slidersHorizontal,
                  iconBg: const Color(0xFFD67B2E),
                  title: 'Customization & Theme',
                  onTap: () async {
                    final updated = await showCustomizationSheet(
                      context,
                      current: _customization,
                    );
                    if (updated != null && mounted) {
                      setState(() => _customization = updated);
                      widget.onCustomizationChanged?.call(updated);
                      await HorizonSupabaseService.instance
                          .saveCustomization(updated);
                    }
                  },
                ),
                _SettingsRow(
                  icon: LucideIcons.watch,
                  iconBg: const Color(0xFFEC4B89),
                  title: 'Watch & Health sync',
                  trailingText: _healthSync
                      ? HorizonWearableService.instance.connectedDevice
                      : 'Connect',
                  onTap: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    final connected =
                        await HorizonWearableService.instance.connectWatch();
                    if (!mounted) return;
                    setState(() => _healthSync = connected);
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(
                          connected
                              ? 'Connected: ${HorizonWearableService.instance.connectedDevice}'
                              : 'Watch pairing opened in Health Connect / HealthKit',
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 14),

            _SettingsGroup(
              children: [
                _SettingsRow(
                  icon: LucideIcons.sparkles,
                  iconBg: const Color(0xFF3878F7),
                  title: 'App icon',
                  trailingText: _selectedIcon,
                  onTap: () async {
                    final chosen = await Navigator.push<String>(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AppIconScreen(initialIcon: _selectedIcon),
                      ),
                    );
                    if (chosen != null && mounted) {
                      setState(() => _selectedIcon = chosen);
                    }
                  },
                ),
                _SettingsRow(
                  icon: LucideIcons.star,
                  iconBg: const Color(0xFFF3B21A),
                  title: 'Membership',
                  trailingText: 'Early Access',
                  onTap: () {
                    // Paywall bypassed for now; show local status without billing gate.
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SubscriptionDetailScreen(),
                      ),
                    );
                  },
                ),
                _SettingsRow(
                  icon: LucideIcons.gift,
                  iconBg: const Color(0xFF3EC668),
                  title: 'Referrals & Leaderboard',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ReferralLeaderboardScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 14),

            _SettingsGroup(
              children: [
                _SettingsRow(
                  icon: LucideIcons.cloud,
                  iconBg: const Color(0xFF6B738F),
                  title: 'Cloud sync status',
                  trailingText:
                      HorizonSupabaseService.instance.pendingSyncCount == 0
                          ? 'Up to date'
                          : '${HorizonSupabaseService.instance.pendingSyncCount} queued',
                  onTap: () async {
                    await HorizonSupabaseService.instance
                        .flushPendingSyncQueue();
                    if (mounted) setState(() {});
                  },
                ),
                _SettingsRow(
                  icon: LucideIcons.shieldCheck,
                  iconBg: const Color(0xFF6B738F),
                  title: 'Privacy & Research Consent',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ResearchConsentScreen(
                          standaloneManageMode: true,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),

            TextButton(
              onPressed: _showDeleteAccountSheet,
              child: const Text(
                'Delete Account',
                style: TextStyle(
                  color: Color(0xFFFF6663),
                  fontSize: 13.5,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// App icon selector screen ("Portal", "Orb", "Window", "Dawn", "Moss", "Mono").
class AppIconScreen extends StatefulWidget {
  final String initialIcon;

  const AppIconScreen({super.key, this.initialIcon = 'Portal'});

  @override
  State<AppIconScreen> createState() => _AppIconScreenState();
}

class _AppIconScreenState extends State<AppIconScreen> {
  late String _selected;

  static const _icons = [
    (name: 'Portal', top: Color(0xFF3878F7), bottom: Color(0xFFF1D4B8)),
    (name: 'Orb', top: Color(0xFF1D4EE8), bottom: Color(0xFF040921)),
    (name: 'Window', top: Color(0xFF284EA2), bottom: Color(0xFFE7954E)),
    (name: 'Dawn', top: Color(0xFFD58646), bottom: Color(0xFF16131E)),
    (name: 'Moss', top: Color(0xFF62A34C), bottom: Color(0xFF09140B)),
    (name: 'Mono', top: Color(0xFFC5C9D4), bottom: Color(0xFF101219)),
  ];

  @override
  void initState() {
    super.initState();
    _selected = widget.initialIcon;
  }

  @override
  Widget build(BuildContext context) {
    final active = _icons.firstWhere(
      (e) => e.name == _selected,
      orElse: () => _icons.first,
    );

    return HorizonBackground(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                  const Text(
                    'App Icon',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              // Large icon preview
              Container(
                width: 96,
                height: 96,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [active.top, active.bottom],
                  ),
                  border:
                      Border.all(color: Colors.white.withValues(alpha: 0.25)),
                ),
                child: active.name == 'Portal'
                    ? Image.asset(
                        'assets/images/Light Portal.png',
                        fit: BoxFit.cover,
                      )
                    : const Center(child: HorizonMonogram(size: 40)),
              ),
              const SizedBox(height: 14),
              Text(
                _selected,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 28),

              Expanded(
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: _icons.length,
                  itemBuilder: (_, i) {
                    final item = _icons[i];
                    final selected = item.name == _selected;
                    return GestureDetector(
                      onTap: () => setState(() => _selected = item.name),
                      child: Column(
                        children: [
                          Expanded(
                            child: Container(
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [item.top, item.bottom],
                                ),
                                border: Border.all(
                                  color: selected
                                      ? Colors.white
                                      : Colors.white.withValues(alpha: 0.14),
                                  width: selected ? 2 : 1,
                                ),
                              ),
                              child: item.name == 'Portal'
                                  ? Image.asset(
                                      'assets/images/Light Portal.png',
                                      fit: BoxFit.cover,
                                    )
                                  : const Center(
                                      child: HorizonMonogram(size: 26),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.name,
                            style: const TextStyle(
                              color: HorizonColors.secondaryText,
                              fontSize: 11.5,
                              fontFamily: 'Inter',
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              HorizonPrimaryButton(
                label: 'Use $_selected',
                onPressed: () => Navigator.pop(context, _selected),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Horizon Pro subscription details screen backed by `Light Portal.png`.
class SubscriptionDetailScreen extends StatelessWidget {
  const SubscriptionDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HorizonColors.skyBottom,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/Light Portal.png',
              fit: BoxFit.cover,
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                  const Spacer(flex: 2),
                  const Text(
                    'HORIZON PRO',
                    style: TextStyle(
                      color: HorizonColors.secondaryText,
                      fontSize: 10,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'You’re all set',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.7,
                    ),
                  ),
                  const Spacer(),

                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: HorizonColors.cardFill.withValues(alpha: 0.78),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: HorizonColors.accentBlue.withValues(alpha: 0.65),
                      ),
                    ),
                    child: const Column(
                      children: [
                        _SubInfoRow(label: 'Plan', value: 'Annual'),
                        SizedBox(height: 12),
                        _SubInfoRow(label: 'Renews', value: '22 April 2027'),
                        SizedBox(height: 12),
                        _SubInfoRow(label: 'Price', value: '\$49.99 / year'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: HorizonColors.cardFill,
                        foregroundColor: Colors.white,
                        shape: const StadiumBorder(),
                      ),
                      child: const Text('Manage Subscription'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubInfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _SubInfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: HorizonColors.secondaryText,
            fontSize: 13,
            fontFamily: 'Inter',
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13.5,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  final List<Widget> children;

  const _SettingsGroup({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: HorizonColors.cardFill.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Column(
        children: [
          for (int i = 0; i < children.length; i++) ...[
            children[i],
            if (i < children.length - 1)
              Divider(
                height: 1,
                indent: 52,
                color: Colors.white.withValues(alpha: 0.08),
              ),
          ],
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final String title;
  final String? trailingText;
  final VoidCallback onTap;

  const _SettingsRow({
    required this.icon,
    required this.iconBg,
    required this.title,
    this.trailingText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: Colors.white, size: 15),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14.5,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (trailingText != null) ...[
              Text(
                trailingText!,
                style: const TextStyle(
                  color: HorizonColors.mutedText,
                  fontSize: 12.5,
                  fontFamily: 'Inter',
                ),
              ),
              const SizedBox(width: 6),
            ],
            const Icon(
              Icons.chevron_right_rounded,
              color: HorizonColors.mutedText,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
