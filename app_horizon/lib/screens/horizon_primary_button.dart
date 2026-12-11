import 'package:flutter/material.dart';

/// Shared primary button used across Horizon onboarding screens.
/// Keep this as the single source of truth for button height and styling.
class HorizonPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const HorizonPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  static const double height = 56;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF0B0A24),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          shape: const StadiumBorder(),
          minimumSize: const Size(0, height),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 16,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w600,
            letterSpacing: -0.20,
          ),
        ),
      ),
    );
  }
}
