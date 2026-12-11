import 'package:app_horizon/screens/auth_screen.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:flutter/material.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  void _openAuth(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const AuthScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return HorizonBackground(
      child: HorizonResponsiveColumn(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        children: [
          const HorizonLogo(),
          const Spacer(flex: 2),
          const SizedBox(
            width: 320,
            child: Text(
              'Horizon is free for\nPartner Club\nmembers.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w700,
                height: 1.20,
                letterSpacing: -0.80,
              ),
            ),
          ),
          const SizedBox(height: 18),
          const SizedBox(
            width: 320,
            child: Text(
              'Are you a Partner Club member?',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: HorizonColors.secondaryText,
                fontSize: 15,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w400,
                height: 1.40,
                letterSpacing: -0.10,
              ),
            ),
          ),
          const SizedBox(height: 42),
          _membershipOption(
            label: 'Yes',
            onTap: () => _openAuth(context),
          ),
          const SizedBox(height: 16),
          _membershipOption(
            label: 'No',
            onTap: () => _openAuth(context),
          ),
          const Spacer(flex: 3),
        ],
      ),
    );
  }

  Widget _membershipOption({
    required String label,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF1A1932),
                  Color(0xFF24213D),
                ],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: const Color(0xFF535073),
                width: 1.1,
              ),
            ),
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15.5,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w500,
                height: 1.40,
                letterSpacing: -0.10,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
