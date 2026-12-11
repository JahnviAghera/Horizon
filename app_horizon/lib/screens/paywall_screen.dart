import 'package:app_horizon/models/onboarding_flow_data.dart';
import 'package:app_horizon/screens/auth_screen.dart';
import 'package:app_horizon/screens/horizon_primary_button.dart';
import 'package:app_horizon/screens/practice_home_screen.dart';
import 'package:app_horizon/screens/research_consent_screen.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

/// Screen 11 of the flow: Horizon Pro paywall (7-day trial or Premium Access variant).
///
/// Uses honest product copy with zero fabricated awards or user counts.
class PaywallScreen extends StatefulWidget {
  final OnboardingFlowData flowData;
  final bool isUpgradeVariant;

  const PaywallScreen({
    super.key,
    this.flowData = const OnboardingFlowData(),
    this.isUpgradeVariant = false,
  });

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  bool _annualSelected = true;

  void _proceed() {
    final updated = widget.flowData.copyWith(
      annualPlanSelected: _annualSelected,
    );
    if (widget.isUpgradeVariant) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => PracticeHomeScreen(
            flowData: updated,
            isReturningUser: true,
          ),
        ),
        (route) => false,
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => AuthScreen(flowData: updated),
      ),
    );
  }

  void _openLegalPolicies() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ResearchConsentScreen(standaloneManageMode: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isUpgradeVariant) {
      return _buildUpgradeVariant();
    }
    return _buildTrialVariant();
  }

  Widget _buildUpgradeVariant() {
    const benefits = [
      'Daily exercises that adapt to your calibration, mood, and schedule',
      'Guided breathwork sessions, soundscapes, and sleep routines',
      'Track your breath score, streaks, and progress over time',
    ];

    return HorizonBackground(
      child: HorizonResponsiveColumn(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: InkWell(
              onTap: _proceed,
              customBorder: const CircleBorder(),
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: HorizonColors.cardFill.withValues(alpha: 0.9),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.14),
                  ),
                ),
                child: const Icon(
                  LucideIcons.x,
                  color: Color(0xFFD5EB78),
                  size: 17,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const HorizonLogo(fontSize: 30),
          const SizedBox(height: 18),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Get Premium Access',
              style: TextStyle(
                color: Colors.white,
                fontSize: 25,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w700,
                letterSpacing: -0.6,
              ),
            ),
          ),
          const SizedBox(height: 14),
          ...benefits.map(
            (text) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      LucideIcons.check,
                      color: Color(0xFFD5EB78),
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      text,
                      style: const TextStyle(
                        color: HorizonColors.secondaryText,
                        fontSize: 13,
                        fontFamily: 'Inter',
                        height: 1.38,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          _PlanCard(
            title: 'Annual',
            subtitle: '\$4.17/mo · \$49.99/yr',
            badge: '54% OFF',
            isSelected: _annualSelected,
            onTap: () => setState(() => _annualSelected = true),
          ),
          const SizedBox(height: 10),
          _PlanCard(
            title: 'Monthly',
            subtitle: '\$9.00/mo',
            isSelected: !_annualSelected,
            onTap: () => setState(() => _annualSelected = false),
          ),
          const Spacer(),
          HorizonPrimaryButton(
            label: 'Start Now',
            onPressed: _proceed,
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: _openLegalPolicies,
            child: const Text(
              'Terms & Conditions  ·  Privacy Policy',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: HorizonColors.mutedText,
                fontSize: 10.5,
                fontFamily: 'Inter',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrialVariant() {
    return HorizonBackground(
      child: HorizonResponsiveColumn(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              const HorizonLogo(),
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  onPressed: _proceed,
                  icon: Icon(
                    LucideIcons.x,
                    color: Colors.white.withValues(alpha: 0.45),
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          const Text(
            'Try Horizon Pro for\nFREE this week',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w700,
              height: 1.18,
              letterSpacing: -0.7,
            ),
          ),
          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  LucideIcons.sparkles,
                  color: HorizonColors.accentAmber,
                  size: 13,
                ),
                SizedBox(width: 6),
                Text(
                  'No payment due now',
                  style: TextStyle(
                    color: HorizonColors.secondaryText,
                    fontSize: 12,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          const _FeatureRow(
            icon: LucideIcons.moonStar,
            title: 'Improve Your Sleep',
            description:
                'Guided breathing exercises to relax your mind and settle into rest',
          ),
          const SizedBox(height: 16),
          const _FeatureRow(
            icon: LucideIcons.wind,
            title: 'Manage Stress & Anxiety',
            description:
                'Structured pacing protocols, ambient soundscapes, and daily progress tracking',
          ),

          const Spacer(),

          _PlanCard(
            title: 'Annual · 7-day free trial',
            subtitle: '\$4.08/mo · \$49.00/yr',
            badge: '54% OFF',
            isSelected: _annualSelected,
            onTap: () => setState(() => _annualSelected = true),
          ),
          const SizedBox(height: 10),
          _PlanCard(
            title: 'Monthly',
            subtitle: '\$9.00/mo',
            isSelected: !_annualSelected,
            onTap: () => setState(() => _annualSelected = false),
          ),

          const SizedBox(height: 12),
          Text(
            _annualSelected
                ? '7 days free, then \$49.00 per year'
                : 'Billed \$9.00 per month',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: HorizonColors.mutedText,
              fontSize: 12,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),

          HorizonPrimaryButton(
            label: _annualSelected
                ? 'Start My 7-Day Free Trial'
                : 'Continue with Monthly',
            onPressed: _proceed,
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: _openLegalPolicies,
            child: const Text(
              'Terms & Conditions  ·  Privacy Policy',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: HorizonColors.mutedText,
                fontSize: 10.5,
                fontFamily: 'Inter',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _FeatureRow({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, color: HorizonColors.accentAmber, size: 19),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                description,
                style: const TextStyle(
                  color: HorizonColors.mutedText,
                  fontSize: 12.5,
                  fontFamily: 'Inter',
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? badge;
  final bool isSelected;
  final VoidCallback onTap;

  const _PlanCard({
    required this.title,
    required this.subtitle,
    this.badge,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: isSelected
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF233C79),
                      Color(0xFF354D94),
                    ],
                  )
                : const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF1A1932),
                      Color(0xFF24213D),
                    ],
                  ),
            border: Border.all(
              color: isSelected
                  ? HorizonColors.accentBlue
                  : const Color(0xFF474566),
              width: isSelected ? 1.8 : 1.1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                isSelected ? LucideIcons.shieldCheck : LucideIcons.circle,
                color: isSelected
                    ? const Color(0xFFD5EB78)
                    : HorizonColors.mutedText,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: HorizonColors.secondaryText,
                        fontSize: 12.5,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ],
                ),
              ),
              if (badge != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF52E5A8),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badge!,
                    style: const TextStyle(
                      color: Color(0xFF062316),
                      fontSize: 10,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
