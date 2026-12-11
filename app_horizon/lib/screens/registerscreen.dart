import 'package:app_horizon/models/onboarding_flow_data.dart';
import 'package:app_horizon/screens/horizon_primary_button.dart';
import 'package:app_horizon/screens/practice_home_screen.dart';
import 'package:app_horizon/screens/research_consent_screen.dart';
import 'package:app_horizon/services/supabase_service.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

/// Email registration screen requiring Terms & Privacy consent with optional research opt-in.
class Registerscreen extends StatefulWidget {
  final OnboardingFlowData flowData;

  const Registerscreen({
    super.key,
    this.flowData = const OnboardingFlowData(),
  });

  @override
  State<Registerscreen> createState() => _RegisterscreenState();
}

class _RegisterscreenState extends State<Registerscreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _termsAccepted = false;
  bool _researchOptIn = false;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final consent = HorizonSupabaseService.instance.consent;
    _termsAccepted = consent.hasRequiredAcceptance;
    _researchOptIn = consent.researchOptIn;
  }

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
      await HorizonSupabaseService.instance.saveConsent(
        HorizonConsentState(
          termsAccepted: _termsAccepted,
          privacyAccepted: _termsAccepted,
          researchOptIn: _researchOptIn,
          consentedAt: DateTime.now(),
        ),
      );
      await HorizonSupabaseService.instance.signUpWithEmail(
        email: _emailController.text,
        password: _passwordController.text,
        flowData: widget.flowData,
      );
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => PracticeHomeScreen(flowData: widget.flowData),
        ),
        (route) => false,
      );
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
    return HorizonBackground(
      child: HorizonResponsiveColumn(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(
                  LucideIcons.chevronLeft,
                  color: HorizonColors.secondaryText,
                  size: 20,
                ),
              ),
              const HorizonLogo(),
              const SizedBox(width: 48),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Create your account',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w700,
              letterSpacing: -0.7,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Save your lung score and custom daily plan',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: HorizonColors.secondaryText,
              fontSize: 14.5,
              fontFamily: 'Inter',
            ),
          ),
          const SizedBox(height: 28),
          _buildField(
            controller: _emailController,
            hint: 'Email address',
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 14),
          _buildField(
            controller: _passwordController,
            hint: 'Password',
            obscureText: true,
          ),
          const SizedBox(height: 16),

          CheckboxListTile(
            value: _termsAccepted,
            onChanged: (v) => setState(() => _termsAccepted = v ?? false),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: HorizonColors.accentBlue,
            title: GestureDetector(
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
              child: const Text(
                'I agree to the Terms & Conditions and Privacy Policy',
                style: TextStyle(
                  color: HorizonColors.secondaryText,
                  fontSize: 12.5,
                  fontFamily: 'Inter',
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
          CheckboxListTile(
            value: _researchOptIn,
            onChanged: (v) => setState(() => _researchOptIn = v ?? false),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: HorizonColors.accentBlue,
            title: const Text(
              'Optional: Share pseudonymous breathwork metrics for stress & adherence research',
              style: TextStyle(
                color: HorizonColors.mutedText,
                fontSize: 12,
                fontFamily: 'Inter',
              ),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: const TextStyle(color: Color(0xFFFF6663), fontSize: 12),
            ),
          ],
          const Spacer(),
          HorizonPrimaryButton(
            label: _submitting ? 'Creating Account...' : 'Create Account',
            onPressed: (_termsAccepted && !_submitting) ? _submit : null,
          ),
        ],
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    TextInputType? keyboardType,
    bool obscureText = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      style: const TextStyle(color: Colors.white, fontFamily: 'Inter'),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: HorizonColors.mutedText),
        filled: true,
        fillColor: HorizonColors.cardFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF474566)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: HorizonColors.accentBlue),
        ),
      ),
    );
  }
}
