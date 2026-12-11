import 'dart:async';
import 'dart:math' as math;
import 'package:app_horizon/screens/session_complete_screen.dart';
import 'package:app_horizon/services/supabase_service.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

/// Active guided breathing session screen with pause, scrubber, mute, and
/// research-grade pre/post stress ratings.
class BreathingSessionScreen extends StatefulWidget {
  final int minutes;
  final int inhaleSeconds;
  final int exhaleSeconds;
  final int currentStreak;
  final int totalSessions;
  final String title;

  const BreathingSessionScreen({
    super.key,
    this.minutes = 5,
    this.inhaleSeconds = 4,
    this.exhaleSeconds = 6,
    this.currentStreak = 0,
    this.totalSessions = 0,
    this.title = 'Coherent',
  });

  @override
  State<BreathingSessionScreen> createState() => _BreathingSessionScreenState();
}

class _BreathingSessionScreenState extends State<BreathingSessionScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _cycleController;
  Timer? _sessionTimer;

  late int _totalSeconds;
  int _elapsedSeconds = 0;
  int _completedBreaths = 0;
  bool _isPaused = false;
  bool _showControls = false;
  bool _isMuted = false;
  int? _preStressRating;

  @override
  void initState() {
    super.initState();
    _totalSeconds = widget.minutes * 60;
    final cycleDuration =
        Duration(seconds: widget.inhaleSeconds + widget.exhaleSeconds);
    _cycleController = AnimationController(
      vsync: this,
      duration: cycleDuration,
    )
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted && !_isPaused) {
          setState(() => _completedBreaths++);
          _cycleController.forward(from: 0);
        }
      })
      ..forward();

    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _isPaused) return;
      if (_elapsedSeconds + 1 >= _totalSeconds) {
        timer.cancel();
        _finishSession();
      } else {
        setState(() => _elapsedSeconds++);
      }
    });
  }

  void _togglePause() {
    setState(() {
      _isPaused = !_isPaused;
      _showControls = true;
      if (_isPaused) {
        _cycleController.stop();
      } else {
        _cycleController.forward();
      }
    });
  }

  Future<void> _finishSession() async {
    _sessionTimer?.cancel();
    _cycleController.stop();
    final actualDuration = math.max(1, _elapsedSeconds);
    final breaths = math.max(
      _completedBreaths,
      math.max(1, (actualDuration / (widget.inhaleSeconds + widget.exhaleSeconds)).round()),
    );

    final postRating = await Navigator.push<int?>(
      context,
      MaterialPageRoute(
        builder: (_) => SessionCompleteScreen(
          breathsCount: breaths,
          streakDays: HorizonSupabaseService.instance.progress.streakDays + 1,
          totalSessions:
              HorizonSupabaseService.instance.progress.totalSessions + 1,
          sessionTitle: widget.title,
        ),
      ),
    );

    await HorizonSupabaseService.instance.recordCompletedSession(
      title: widget.title,
      durationSeconds: actualDuration,
      targetDurationSeconds: _totalSeconds,
      breathsCount: breaths,
      inhaleSeconds: widget.inhaleSeconds,
      exhaleSeconds: widget.exhaleSeconds,
      preStressRating: _preStressRating,
      postStressRating: postRating,
    );

    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  String _formatRemaining(int remaining) {
    final m = (remaining ~/ 60).toString().padLeft(2, '0');
    final s = (remaining % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    _sessionTimer?.cancel();
    _cycleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cycleLen = widget.inhaleSeconds + widget.exhaleSeconds;
    final inhaleRatio = widget.inhaleSeconds / cycleLen;
    final remaining = (_totalSeconds - _elapsedSeconds).clamp(0, _totalSeconds);

    return HorizonBackground(
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => setState(() => _showControls = !_showControls),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: HorizonColors.cardFill.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.14),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            LucideIcons.droplet,
                            size: 14,
                            color: HorizonColors.accentAmber,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${widget.inhaleSeconds}',
                            style: const TextStyle(
                              color: HorizonColors.accentAmber,
                              fontSize: 13,
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Icon(
                            LucideIcons.wind,
                            size: 14,
                            color: HorizonColors.accentPink,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${widget.exhaleSeconds}',
                            style: const TextStyle(
                              color: HorizonColors.accentPink,
                              fontSize: 13,
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        onPressed: _finishSession,
                        tooltip: 'Finish session',
                        icon: const Icon(
                          LucideIcons.x,
                          color: HorizonColors.mutedText,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),

                // Optional quick pre-session stress check-in (1-5) for research delta
                if (_elapsedSeconds < 12 && _preStressRating == null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: HorizonColors.cardFill.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Stress now:',
                          style: TextStyle(
                            color: HorizonColors.secondaryText,
                            fontSize: 11,
                            fontFamily: 'Inter',
                          ),
                        ),
                        const SizedBox(width: 8),
                        for (int r = 1; r <= 5; r++)
                          GestureDetector(
                            onTap: () => setState(() => _preStressRating = r),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: CircleAvatar(
                                radius: 11,
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.12),
                                child: Text(
                                  '$r',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],

                const Spacer(),

                AnimatedBuilder(
                  animation: _cycleController,
                  builder: (context, _) {
                    final t = _cycleController.value;
                    final isInhale = t < inhaleRatio;
                    final phaseProgress = isInhale
                        ? (t / inhaleRatio)
                        : (1.0 - (t - inhaleRatio) / (1.0 - inhaleRatio));
                    final curved = Curves.easeInOutSine.transform(
                      phaseProgress.clamp(0.0, 1.0),
                    );
                    final scale = 0.78 + (curved * 0.28);

                    return Column(
                      children: [
                        Opacity(
                          opacity: _isPaused ? 0.55 : 1.0,
                          child: Transform.scale(
                            scale: scale,
                            child: SizedBox(
                              width: 236,
                              height: 236,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Container(
                                    width: 236,
                                    height: 236,
                                    decoration: ShapeDecoration(
                                      color: const Color(0x0CB7BDFF),
                                      shape: OvalBorder(
                                        side: BorderSide(
                                          color: Colors.white
                                              .withValues(alpha: 0.08),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: 184,
                                    height: 184,
                                    decoration: ShapeDecoration(
                                      color: const Color(0x14B7BDFF),
                                      shape: OvalBorder(
                                        side: BorderSide(
                                          color: Colors.white
                                              .withValues(alpha: 0.08),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: 136,
                                    height: 136,
                                    decoration: const ShapeDecoration(
                                      color: Color(0x1EB7BDFF),
                                      shape: OvalBorder(),
                                    ),
                                  ),
                                  Container(
                                    width: 102,
                                    height: 102,
                                    decoration: const ShapeDecoration(
                                      gradient: RadialGradient(
                                        center: Alignment(0.35, 0.35),
                                        radius: 0.65,
                                        colors: [
                                          Colors.white,
                                          Color(0xFFD8DDFF),
                                          Color(0xFF909DF7),
                                        ],
                                      ),
                                      shape: OvalBorder(),
                                      shadows: [
                                        BoxShadow(
                                          color: Color(0x80BFCCFF),
                                          blurRadius: 36,
                                          spreadRadius: 4,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        Text(
                          _isPaused
                              ? 'Paused'
                              : (isInhale ? 'Inhale' : 'Exhale'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.6,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _isPaused
                              ? '${isInhale ? 'Inhale' : 'Exhale'} · ${isInhale ? widget.inhaleSeconds : widget.exhaleSeconds} sec'
                              : (isInhale
                                  ? 'through your nose · ${widget.inhaleSeconds} sec'
                                  : 'through your mouth · ${widget.exhaleSeconds} sec'),
                          style: const TextStyle(
                            color: HorizonColors.mutedText,
                            fontSize: 13.5,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    );
                  },
                ),

                const Spacer(),

                AnimatedBuilder(
                  animation: _cycleController,
                  builder: (context, _) {
                    final sessionProgress = (_elapsedSeconds +
                            _cycleController.value * cycleLen) /
                        _totalSeconds;
                    return Opacity(
                      opacity: _isPaused ? 0.45 : 1.0,
                      child: CustomPaint(
                        size: const Size(220, 82),
                        painter: _SessionArcPainter(
                          progress: sessionProgress.clamp(0.08, 0.96),
                        ),
                      ),
                    );
                  },
                ),

                if (_showControls || _isPaused) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: HorizonColors.cardFill,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.16),
                      ),
                    ),
                    child: Text(
                      _formatRemaining(remaining),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(24, (i) {
                      final active = ((_elapsedSeconds / _totalSeconds) * 24)
                              .round() ==
                          i;
                      return Container(
                        width: active ? 10 : 2,
                        height: active ? 22 : 10,
                        margin: const EdgeInsets.symmetric(horizontal: 2.5),
                        decoration: BoxDecoration(
                          color: active
                              ? const Color(0xFF454664)
                              : Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(active ? 5 : 2),
                          border: active
                              ? Border.all(
                                  color: Colors.white.withValues(alpha: 0.35),
                                )
                              : null,
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _ControlCircle(
                        icon: _isMuted
                            ? LucideIcons.volumeX
                            : LucideIcons.volume2,
                        size: 42,
                        onTap: () => setState(() => _isMuted = !_isMuted),
                      ),
                      const SizedBox(width: 14),
                      if (_isPaused) ...[
                        _ControlCircle(
                          icon: LucideIcons.square,
                          size: 48,
                          onTap: _finishSession,
                        ),
                        const SizedBox(width: 14),
                        GestureDetector(
                          onTap: _togglePause,
                          child: Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.white.withValues(alpha: 0.35),
                                  blurRadius: 20,
                                ),
                              ],
                            ),
                            child: const Icon(
                              LucideIcons.play,
                              color: Color(0xFF101028),
                              size: 24,
                            ),
                          ),
                        ),
                      ] else
                        _ControlCircle(
                          icon: LucideIcons.pause,
                          size: 54,
                          onTap: _togglePause,
                        ),
                      const SizedBox(width: 14),
                      _ControlCircle(
                        icon: LucideIcons.slidersHorizontal,
                        size: 42,
                        onTap: () => setState(() => _showControls = false),
                      ),
                    ],
                  ),
                ],
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ControlCircle extends StatelessWidget {
  final IconData icon;
  final double size;
  final VoidCallback onTap;

  const _ControlCircle({
    required this.icon,
    required this.size,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: HorizonColors.cardFill.withValues(alpha: 0.9),
          border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
        ),
        child: Icon(icon, color: Colors.white, size: size * 0.44),
      ),
    );
  }
}

class _SessionArcPainter extends CustomPainter {
  final double progress;

  const _SessionArcPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(
      10,
      -size.height * 0.72,
      size.width - 20,
      size.height * 1.56,
    );

    const gradient = LinearGradient(
      colors: [
        Color(0xFFF5A04A),
        Color(0xFF7BE495),
        Color(0xFFEF67AC),
      ],
    );

    canvas.drawArc(
      rect,
      0.08 * math.pi,
      0.84 * math.pi,
      false,
      Paint()
        ..shader = gradient.createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round,
    );

    final angle = math.pi * (0.92 - progress * 0.84);
    final center = rect.center;
    final rx = rect.width / 2;
    final ry = rect.height / 2;
    final knob = Offset(
      center.dx + rx * math.cos(angle),
      center.dy + ry * math.sin(angle),
    );

    canvas.drawCircle(knob, 8.5, Paint()..color = const Color(0xFFEF67AC));
    canvas.drawCircle(knob, 4.0, Paint()..color = const Color(0xFF14122E));
  }

  @override
  bool shouldRepaint(covariant _SessionArcPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
