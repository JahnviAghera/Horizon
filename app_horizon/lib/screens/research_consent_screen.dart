import 'package:app_horizon/screens/horizon_primary_button.dart';
import 'package:app_horizon/services/supabase_service.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:app_horizon/widgets/horizon_lucide_icons.dart';
import 'package:flutter/material.dart';

/// Consent, Terms & Conditions, Privacy Policy, and optional Research Participation screen.
///
/// Enforces explicit separation between:
/// 1. Required Terms & Privacy acceptance for operating the user account.
/// 2. Strictly optional (unchecked by default) pseudonymous research data opt-in.
class ResearchConsentScreen extends StatefulWidget {
  final bool standaloneManageMode;
  final VoidCallback? onAccepted;

  const ResearchConsentScreen({
    super.key,
    this.standaloneManageMode = false,
    this.onAccepted,
  });

  @override
  State<ResearchConsentScreen> createState() => _ResearchConsentScreenState();
}

class _ResearchConsentScreenState extends State<ResearchConsentScreen> {
  late bool _termsAccepted;
  late bool _privacyAccepted;
  late bool _researchOptIn;

  @override
  void initState() {
    super.initState();
    final consent = HorizonSupabaseService.instance.consent;
    _termsAccepted = consent.termsAccepted;
    _privacyAccepted = consent.privacyAccepted;
    _researchOptIn = consent.researchOptIn;
  }

  Future<void> _saveAndContinue() async {
    await HorizonSupabaseService.instance.saveConsent(
      HorizonConsentState(
        termsAccepted: _termsAccepted,
        privacyAccepted: _privacyAccepted,
        researchOptIn: _researchOptIn,
        consentedAt: DateTime.now(),
      ),
    );
    if (!mounted) return;
    if (widget.onAccepted != null) {
      widget.onAccepted!();
    } else {
      Navigator.pop(context, true);
    }
  }

  void _showDocumentSheet({
    required String title,
    required List<({String heading, String body})> sections,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        height: MediaQuery.of(context).size.height * 0.78,
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF141A3D), Color(0xFF060814)],
          ),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(width: 36),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.close_rounded,
                    color: HorizonColors.secondaryText,
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.separated(
                physics: const BouncingScrollPhysics(),
                itemCount: sections.length,
                separatorBuilder: (_, _) => const SizedBox(height: 14),
                itemBuilder: (_, i) {
                  final s = sections[i];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.heading,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        s.body,
                        style: const TextStyle(
                          color: HorizonColors.secondaryText,
                          fontSize: 13,
                          fontFamily: 'Inter',
                          height: 1.45,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            HorizonPrimaryButton(
              label: 'Close',
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canContinue = _termsAccepted && _privacyAccepted;

    return HorizonBackground(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                  const HorizonLogo(),
                  const SizedBox(width: 48),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Privacy & Research Consent',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'You control your breathwork data. Review our policies and choose whether to share anonymized metrics for research.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: HorizonColors.secondaryText,
                  fontSize: 13,
                  fontFamily: 'Inter',
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 18),

              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _ConsentTile(
                      glyph: HorizonCustomGlyph.fileText,
                      title: 'Terms & Conditions (Required)',
                      subtitle:
                          'Horizon is a wellness and guided breathwork tool, not a medical device. Stop if you feel lightheaded.',
                      value: _termsAccepted,
                      onChanged: (v) => setState(() => _termsAccepted = v),
                      onReadMore: () => _showDocumentSheet(
                        title: 'Terms & Conditions (v1.0)',
                        sections: const [
                          (
                            heading: '1. Wellness Purpose Only',
                            body:
                                'Horizon provides paced breathing guidance and self-reported lung exhale timing for general wellness. It does not diagnose, treat, cure, or prevent any medical condition.',
                          ),
                          (
                            heading: '2. Safe Practice',
                            body:
                                'Always practice seated or lying down. Never perform breath-hold or exhale tests while driving, operating machinery, or in water.',
                          ),
                          (
                            heading: '3. Account Ownership',
                            body:
                                'You may export or permanently delete your account and associated records at any time from Settings → Delete Account.',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    _ConsentTile(
                      glyph: HorizonCustomGlyph.shieldCheck,
                      title: 'Privacy Policy (Required)',
                      subtitle:
                          'Your sessions and lung scores are isolated under PostgreSQL Row Level Security. We never sell personal data.',
                      value: _privacyAccepted,
                      onChanged: (v) => setState(() => _privacyAccepted = v),
                      onReadMore: () => _showDocumentSheet(
                        title: 'Privacy Policy (v1.0)',
                        sections: const [
                          (
                            heading: '1. Data We Store',
                            body:
                                'Account email (if registered), goals, exhale calibration durations, breathing session durations, optional pre/post stress ratings, reminders, and customization settings.',
                          ),
                          (
                            heading: '2. Security & Isolation',
                            body:
                                'All database tables enforce PostgreSQL Row Level Security scoped strictly to your authenticated user ID, plus on-device shared storage for Home Screen widgets.',
                          ),
                          (
                            heading: '3. Deletion & Rights',
                            body:
                                'Deleting your account immediately removes your profile, lung tests, sessions, favorites, reminders, and consent entries.',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    _ConsentTile(
                      glyph: HorizonCustomGlyph.flaskConical,
                      title: 'Research Data Contribution (Optional)',
                      subtitle:
                          'Share pseudonymous breath metrics (never your name or email) to help validate respiratory & stress-reduction protocols.',
                      value: _researchOptIn,
                      highlightBorder: _researchOptIn,
                      onChanged: (v) => setState(() => _researchOptIn = v),
                      onReadMore: () => _showDocumentSheet(
                        title: 'Research Data Protocol (v1.0)',
                        sections: const [
                          (
                            heading: 'Included Variables (Pseudonymous Only)',
                            body:
                                '• Salted SHA-256 participant hash (no email or name)\n• Exhale hold duration (seconds) & Lung Score (0–100)\n• Session cadence (inhale/exhale sec), target vs. actual duration, completion ratio\n• Pre- & post-session 1–5 stress ratings (when provided)\n• Local hour-of-day & timezone offset for circadian adherence analysis',
                          ),
                          (
                            heading: 'Excluded Data',
                            body:
                                'Email address, display name, password hashes, and device identifiers are strictly excluded from the anonymized research export view.',
                          ),
                          (
                            heading: 'Voluntary Participation & Withdrawal',
                            body:
                                'Opting in is completely optional and never required to use Horizon. You can withdraw research consent anytime from Settings → Privacy.',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              HorizonPrimaryButton(
                label: widget.standaloneManageMode
                    ? 'Save Preferences'
                    : 'Agree & Continue',
                onPressed: canContinue ? _saveAndContinue : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConsentTile extends StatelessWidget {
  final HorizonCustomGlyph glyph;
  final String title;
  final String subtitle;
  final bool value;
  final bool highlightBorder;
  final ValueChanged<bool> onChanged;
  final VoidCallback onReadMore;

  const _ConsentTile({
    required this.glyph,
    required this.title,
    required this.subtitle,
    required this.value,
    this.highlightBorder = false,
    required this.onChanged,
    required this.onReadMore,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: HorizonColors.cardFill.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: highlightBorder || value
              ? HorizonColors.accentBlue.withValues(alpha: 0.7)
              : Colors.white.withValues(alpha: 0.14),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: HorizonLucideIcon(
                  glyph,
                  color: HorizonColors.portalIce,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: HorizonColors.mutedText,
                        fontSize: 12,
                        fontFamily: 'Inter',
                        height: 1.38,
                      ),
                    ),
                  ],
                ),
              ),
              Checkbox(
                value: value,
                onChanged: (v) => onChanged(v ?? false),
                activeColor: HorizonColors.accentBlue,
                side: BorderSide(color: Colors.white.withValues(alpha: 0.4)),
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: onReadMore,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Read full details',
                style: TextStyle(
                  color: HorizonColors.portalIce,
                  fontSize: 11.5,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
