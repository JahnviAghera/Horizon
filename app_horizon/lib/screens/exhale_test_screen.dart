import 'dart:math' as math;
import 'package:app_horizon/models/onboarding_flow_data.dart';
import 'package:app_horizon/screens/lung_score_screen.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Screen 3 of the flow: Interactive press-and-hold exhale timer.
class ExhaleTestScreen extends StatefulWidget {
  final OnboardingFlowData flowData;

  const ExhaleTestScreen({
    super.key,
    this.flowData = const OnboardingFlowData(),
  });

  @override
  State<ExhaleTestScreen> createState() => _ExhaleTestScreenState();
}

class _ExhaleTestScreenState extends State<ExhaleTestScreen>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  bool _isHolding = false;
  double _elapsedSeconds = 0.0;
  String? _hintMessage;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      if (!mounted || !_isHolding) return;
      setState(() {
        _elapsedSeconds = elapsed.inMilliseconds / 1000.0;
      });
    });
  }

  void _startHold() {
    _ticker.stop();
    setState(() {
      _isHolding = true;
      _elapsedSeconds = 0.0;
      _hintMessage = null;
    });
    _ticker.start();
  }

  void _endHold() {
    if (!_isHolding) return;
    _ticker.stop();

    final measured = _elapsedSeconds;
    setState(() {
      _isHolding = false;
    });

    if (measured < 0.6) {
      setState(() {
        _hintMessage = 'Press and hold until you finish exhaling';
      });
      return;
    }

    final rounded = double.parse(measured.toStringAsFixed(1));
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => LungScoreScreen(
          flowData: widget.flowData.copyWith(
            exhaleSeconds: rounded,
            optedOutLungTest: false,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Dot begins at bottom-left (~135 deg) and orbits clockwise as exhale progresses.
    final progressAngle =
        (math.pi * 0.72) + ((_elapsedSeconds / 15.0) * math.pi * 2);

    return HorizonBackground(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            children: [
              const Spacer(flex: 2),
              const Text(
                'Hold down the button to start\ntiming your exhale',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                  height: 1.32,
                  letterSpacing: -0.4,
                ),
              ),
              const Spacer(flex: 2),
              SizedBox(
                width: 260,
                height: 260,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(244, 244),
                      painter: _DottedOrbitPainter(dotAngle: progressAngle),
                    ),
                    AnimatedScale(
                      scale: _isHolding ? 1.08 : 1.0,
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOut,
                      child: Listener(
                        onPointerDown: (_) => _startHold(),
                        onPointerUp: (_) => _endHold(),
                        onPointerCancel: (_) => _endHold(),
                        child: Container(
                          width: 132,
                          height: 132,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFB7C4FF)
                                    .withValues(alpha: _isHolding ? 0.55 : 0.35),
                                blurRadius: _isHolding ? 48 : 34,
                                spreadRadius: _isHolding ? 8 : 4,
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.fingerprint_rounded,
                                size: 32,
                                color: const Color(0xFF15172E),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _isHolding
                                    ? '${_elapsedSeconds.toStringAsFixed(1)}s'
                                    : 'Hold here',
                                style: const TextStyle(
                                  color: Color(0xFF15172E),
                                  fontSize: 13,
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -0.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 22,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: _hintMessage != null
                      ? Text(
                          _hintMessage!,
                          key: ValueKey(_hintMessage),
                          style: const TextStyle(
                            color: HorizonColors.secondaryText,
                            fontSize: 13,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w500,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
              const Spacer(flex: 3),
            ],
          ),
        ),
      ),
    );
  }
}

class _DottedOrbitPainter extends CustomPainter {
  final double dotAngle;

  const _DottedOrbitPainter({required this.dotAngle});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;

    const int dotCount = 84;
    final dotPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.32)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < dotCount; i++) {
      final angle = (i / dotCount) * math.pi * 2;
      final point = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      canvas.drawCircle(point, 1.0, dotPaint);
    }

    final indicatorPos = Offset(
      center.dx + radius * math.cos(dotAngle),
      center.dy + radius * math.sin(dotAngle),
    );

    canvas.drawCircle(
      indicatorPos,
      8,
      Paint()..color = const Color(0xFF8C97F5).withValues(alpha: 0.28),
    );
    canvas.drawCircle(
      indicatorPos,
      4.5,
      Paint()..color = const Color(0xFF8C97F5),
    );
  }

  @override
  bool shouldRepaint(covariant _DottedOrbitPainter oldDelegate) =>
      oldDelegate.dotAngle != dotAngle;
}
