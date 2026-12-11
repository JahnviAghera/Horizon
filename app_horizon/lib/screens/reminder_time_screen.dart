import 'dart:async';
import 'dart:math' as math;
import 'package:app_horizon/models/onboarding_flow_data.dart';
import 'package:app_horizon/screens/notification_permission_screen.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

/// Screens 5, 6, and 7 of the flow: Daily habit window selection + commit + confetti.
class ReminderTimeScreen extends StatefulWidget {
  final OnboardingFlowData flowData;

  const ReminderTimeScreen({
    super.key,
    this.flowData = const OnboardingFlowData(),
  });

  @override
  State<ReminderTimeScreen> createState() => _ReminderTimeScreenState();
}

class _ReminderTimeScreenState extends State<ReminderTimeScreen>
    with SingleTickerProviderStateMixin {
  static const List<({IconData icon, String label})> _options = [
    (icon: LucideIcons.sunrise, label: 'Morning'),
    (icon: LucideIcons.sun, label: 'Afternoon'),
    (icon: LucideIcons.moon, label: 'Night'),
  ];

  String? _selectedTime;
  bool _committed = false;

  late final AnimationController _confettiController;
  late final List<_ConfettiParticle> _particles;
  Timer? _nextScreenTimer;

  @override
  void initState() {
    super.initState();
    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    final rng = math.Random(42);
    const palette = [
      Color(0xFFEF67AC),
      Color(0xFFF5A04A),
      Color(0xFF36B8EA),
      Color(0xFF8FA6FF),
      Color(0xFF52E5A8),
      Colors.white,
    ];
    _particles = List.generate(46, (i) {
      return _ConfettiParticle(
        startX: 0.1 + rng.nextDouble() * 0.8,
        startY: 0.15 + rng.nextDouble() * 0.55,
        vx: (rng.nextDouble() - 0.5) * 0.45,
        vy: -0.25 - rng.nextDouble() * 0.4,
        size: 4.0 + rng.nextDouble() * 5.0,
        rotation: rng.nextDouble() * math.pi * 2,
        spin: (rng.nextDouble() - 0.5) * 10,
        color: palette[i % palette.length],
      );
    });
  }

  void _triggerCommitment() {
    if (!mounted) return;
    setState(() => _committed = true);
    _confettiController.forward(from: 0);

    _nextScreenTimer = Timer(const Duration(milliseconds: 1150), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => NotificationPermissionScreen(
            flowData: widget.flowData.copyWith(
              reminderTime: _selectedTime ?? 'Afternoon',
            ),
          ),
        ),
      );
    });
  }

  void _onHighFiveTap() {
    if (_committed || _selectedTime == null) return;
    _triggerCommitment();
  }

  @override
  void dispose() {
    _nextScreenTimer?.cancel();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HorizonBackground(
      child: Stack(
        fit: StackFit.expand,
        children: [
          HorizonResponsiveColumn(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            children: [
              const HorizonLogo(),
              const SizedBox(height: 36),
              const Text(
                'When would you like\nto do Horizon?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w700,
                  height: 1.22,
                  letterSpacing: -0.7,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'All you need is 5 minutes a day',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: HorizonColors.mutedText,
                  fontSize: 15,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 30),

              ..._options.map((option) {
                final isSelected = _selectedTime == option.label;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _TimeOptionCard(
                    icon: option.icon,
                    label: option.label,
                    isSelected: isSelected,
                    showCheck: isSelected,
                    onTap: _committed
                        ? null
                        : () {
                            setState(() {
                              _selectedTime = option.label;
                            });
                          },
                  ),
                );
              }),

              const Spacer(),

              AnimatedOpacity(
                opacity: _selectedTime != null ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 240),
                child: IgnorePointer(
                  ignoring: _selectedTime == null,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: _onHighFiveTap,
                        child: AnimatedScale(
                          scale: _committed ? 1.06 : 1.0,
                          duration: const Duration(milliseconds: 180),
                          child: Container(
                            width: 84,
                            height: 84,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.white.withValues(alpha: 0.38),
                                  blurRadius: 30,
                                  spreadRadius: 4,
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: const Icon(
                              LucideIcons.hand,
                              size: 32,
                              color: HorizonColors.accentAmber,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'High Five to Commit',
                        style: TextStyle(
                          color: HorizonColors.secondaryText,
                          fontSize: 13,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),

          if (_committed)
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _confettiController,
                  builder: (context, _) {
                    return CustomPaint(
                      painter: _ConfettiPainter(
                        progress: _confettiController.value,
                        particles: _particles,
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TimeOptionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final bool showCheck;
  final VoidCallback? onTap;

  const _TimeOptionCard({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.showCheck,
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
          curve: Curves.easeInOut,
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 18),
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
              Icon(icon, color: HorizonColors.accentAmber, size: 19),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              if (showCheck)
                const Icon(
                  LucideIcons.check,
                  color: Colors.white,
                  size: 18,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConfettiParticle {
  final double startX;
  final double startY;
  final double vx;
  final double vy;
  final double size;
  final double rotation;
  final double spin;
  final Color color;

  const _ConfettiParticle({
    required this.startX,
    required this.startY,
    required this.vx,
    required this.vy,
    required this.size,
    required this.rotation,
    required this.spin,
    required this.color,
  });
}

class _ConfettiPainter extends CustomPainter {
  final double progress;
  final List<_ConfettiParticle> particles;

  const _ConfettiPainter({
    required this.progress,
    required this.particles,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final fade = (1.0 - progress).clamp(0.0, 1.0);
    for (final p in particles) {
      final dx = (p.startX + p.vx * progress) * size.width;
      final dy =
          (p.startY + p.vy * progress + 0.55 * progress * progress) *
              size.height;

      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate(p.rotation + p.spin * progress);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size,
            height: p.size * 0.55,
          ),
          const Radius.circular(1.5),
        ),
        Paint()..color = p.color.withValues(alpha: fade),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
