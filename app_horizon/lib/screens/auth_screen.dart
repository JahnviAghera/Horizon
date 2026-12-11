import 'package:app_horizon/models/onboarding_flow_data.dart';
import 'package:app_horizon/screens/custom_plan_screen.dart';
// Paywall temporarily disconnected; re-enable import when subscriptions go live.
// import 'package:app_horizon/screens/paywall_screen.dart';
import 'package:app_horizon/screens/practice_home_screen.dart';
import 'package:app_horizon/screens/registerscreen.dart';
import 'package:app_horizon/screens/research_consent_screen.dart';
import 'package:app_horizon/services/supabase_service.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

/// Screen 12 of the flow: Account creation, consent verification, and sign-in.
class AuthScreen extends StatelessWidget {
  final OnboardingFlowData flowData;

  const AuthScreen({
    super.key,
    this.flowData = const OnboardingFlowData(),
  });

  Future<void> _enterApp(
    BuildContext context, {
    required bool isReturning,
  }) async {
    await HorizonSupabaseService.instance.saveOnboardingCalibration(flowData);
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => PracticeHomeScreen(
          flowData: flowData,
          isReturningUser: isReturning,
        ),
      ),
      (route) => false,
    );
  }

  Future<void> _ensureConsentThenEnter(BuildContext context) async {
    if (!HorizonSupabaseService.instance.consent.hasRequiredAcceptance) {
      final accepted = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => const ResearchConsentScreen()),
      );
      if (accepted != true || !context.mounted) return;
    }
    await _enterApp(context, isReturning: false);
  }

  void _showLoginSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _LoginModalSheet(
        onLoggedIn: () {
          Navigator.of(context).pop();
          // Paywall bypassed on login for now:
          // Navigator.pushReplacement(
          //   context,
          //   MaterialPageRoute(
          //     builder: (_) => PaywallScreen(
          //       flowData: flowData,
          //       isUpgradeVariant: true,
          //     ),
          //   ),
          // );
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (_) => PracticeHomeScreen(
                flowData: flowData,
                isReturningUser: true,
              ),
            ),
            (route) => false,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return HorizonBackground(
      child: HorizonResponsiveColumn(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () {
                  // Paywall bypassed; return to CustomPlanScreen:
                  // Navigator.pushReplacement(
                  //   context,
                  //   MaterialPageRoute(
                  //     builder: (_) => PaywallScreen(flowData: flowData),
                  //   ),
                  // );
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CustomPlanScreen(flowData: flowData),
                    ),
                  );
                },
                icon: const Icon(
                  LucideIcons.chevronLeft,
                  color: HorizonColors.secondaryText,
                  size: 20,
                ),
              ),
              const HorizonLogo(),
              TextButton(
                onPressed: () => _ensureConsentThenEnter(context),
                child: const Text(
                  'Skip',
                  style: TextStyle(
                    color: HorizonColors.mutedText,
                    fontSize: 13.5,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          const Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Backed by\n',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                    letterSpacing: -0.7,
                  ),
                ),
                TextSpan(
                  text: 'neuroscience',
                  style: TextStyle(
                    color: HorizonColors.portalWarm,
                    fontSize: 34,
                    fontStyle: FontStyle.italic,
                    fontFamily: 'InstrumentSerif',
                    fontWeight: FontWeight.w400,
                    height: 1.1,
                    letterSpacing: -0.4,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),

          const HorizonGlassOrbCard(scale: 0.96),
          const SizedBox(height: 18),

          // Balanced science context chips so the screen feels grounded rather than empty
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: const [
              _ScienceTag(label: 'Exhale Baseline'),
              _ScienceTag(label: '6-BPM Pacing'),
              _ScienceTag(label: 'Offline Ready'),
            ],
          ),
          const Spacer(),

          // "Continue with" divider
          Row(
            children: [
              Expanded(
                child: Divider(
                  color: Colors.white.withValues(alpha: 0.14),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 14),
                child: Text(
                  'Continue with',
                  style: TextStyle(
                    color: HorizonColors.secondaryText,
                    fontSize: 12.5,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Expanded(
                child: Divider(
                  color: Colors.white.withValues(alpha: 0.14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Privacy-consent quick access and Email registration buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _SocialCircleButton(
                onTap: () => _ensureConsentThenEnter(context),
                child: const Icon(
                  LucideIcons.lock,
                  color: Colors.white,
                  size: 21,
                ),
              ),
              const SizedBox(width: 18),
              _SocialCircleButton(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => Registerscreen(flowData: flowData),
                    ),
                  );
                },
                child: const Icon(
                  LucideIcons.mail,
                  color: Colors.white,
                  size: 21,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const ResearchConsentScreen(standaloneManageMode: true),
                ),
              );
            },
            child: const Text(
              'Review Terms, Privacy & Research Consent',
              style: TextStyle(
                color: HorizonColors.mutedText,
                fontSize: 12,
                fontFamily: 'Inter',
              ),
            ),
          ),

          // "Or" divider
          Row(
            children: [
              Expanded(
                child: Divider(
                  color: Colors.white.withValues(alpha: 0.14),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 14),
                child: Text(
                  'Or',
                  style: TextStyle(
                    color: HorizonColors.mutedText,
                    fontSize: 12.5,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
              Expanded(
                child: Divider(
                  color: Colors.white.withValues(alpha: 0.14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          GestureDetector(
            onTap: () => _showLoginSheet(context),
            child: const Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'Have another account? ',
                    style: TextStyle(
                      color: HorizonColors.mutedText,
                      fontSize: 13.5,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  TextSpan(
                    text: 'Log in',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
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

class _SocialCircleButton extends StatelessWidget {
  final VoidCallback onTap;
  final Widget child;

  const _SocialCircleButton({
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF171734),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.16),
              width: 1.2,
            ),
          ),
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );
  }
}

class _LoginModalSheet extends StatefulWidget {
  final VoidCallback onLoggedIn;

  const _LoginModalSheet({required this.onLoggedIn});

  @override
  State<_LoginModalSheet> createState() => _LoginModalSheetState();
}

class _LoginModalSheetState extends State<_LoginModalSheet> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _resetSent = false;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await HorizonSupabaseService.instance.signInWithEmail(
        email: _emailController.text,
        password: _passwordController.text,
      );
      if (mounted) {
        widget.onLoggedIn();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _error = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final hasInput = _emailController.text.trim().isNotEmpty &&
        _passwordController.text.isNotEmpty;

    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      padding: EdgeInsets.fromLTRB(24, 16, 24, 24 + bottomInset),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1B193D),
            Color(0xFF0A091B),
          ],
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(
                    LucideIcons.chevronLeft,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
              const Text(
                'Log in',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'Welcome back. Pick up your streak where\nyou left off.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: HorizonColors.secondaryText,
              fontSize: 13.5,
              fontFamily: 'Inter',
              height: 1.4,
            ),
          ),
          const SizedBox(height: 28),
          _sheetField(
            controller: _emailController,
            hint: 'Email',
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 12),
          _sheetField(
            controller: _passwordController,
            hint: 'Password',
            obscureText: true,
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(
              _error!,
              style: const TextStyle(
                color: Color(0xFFFF6663),
                fontSize: 12,
              ),
            ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: _submitting ? null : _submit,
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor:
                    hasInput ? Colors.white : const Color(0xFF5D5E74),
                foregroundColor: hasInput
                    ? const Color(0xFF0B0A24)
                    : const Color(0xFF17162A),
                shape: const StadiumBorder(),
              ),
              child: Text(
                _submitting ? 'Signing in...' : 'Log in',
                style: const TextStyle(
                  fontSize: 15.5,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () async {
              await HorizonSupabaseService.instance
                  .sendPasswordReset(_emailController.text);
              if (mounted) {
                setState(() => _resetSent = true);
              }
            },
            child: Text(
              _resetSent ? 'Password reset link sent' : 'Reset Password',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sheetField({
    required TextEditingController controller,
    required String hint,
    TextInputType? keyboardType,
    bool obscureText = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      onChanged: (_) => setState(() {}),
      style: const TextStyle(
        color: Colors.white,
        fontSize: 14.5,
        fontFamily: 'Inter',
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: HorizonColors.mutedText),
        filled: true,
        fillColor: const Color(0xFF252442),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: Colors.white.withValues(alpha: 0.14),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: HorizonColors.accentBlue),
        ),
      ),
    );
  }
}

class _ScienceTag extends StatelessWidget {
  final String label;

  const _ScienceTag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: HorizonColors.cardFill.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: HorizonColors.secondaryText,
          fontSize: 11.5,
          fontFamily: 'Inter',
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
