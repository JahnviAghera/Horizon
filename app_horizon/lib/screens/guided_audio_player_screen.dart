import 'dart:async';
import 'package:app_horizon/models/horizon_app_state.dart';
import 'package:app_horizon/screens/horizon_primary_button.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:flutter/material.dart';

/// Guided class audio player screen ("Breathe Easy" with Coach Eli Navarro).
class GuidedAudioPlayerScreen extends StatefulWidget {
  final GuidedClassItem item;
  final bool initiallyFavorited;

  const GuidedAudioPlayerScreen({
    super.key,
    required this.item,
    this.initiallyFavorited = false,
  });

  @override
  State<GuidedAudioPlayerScreen> createState() =>
      _GuidedAudioPlayerScreenState();
}

class _GuidedAudioPlayerScreenState extends State<GuidedAudioPlayerScreen> {
  late bool _favorited;
  bool _isPlaying = true;
  int _positionSeconds = 24;
  late final int _totalSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _favorited = widget.initiallyFavorited;
    _totalSeconds = widget.item.minutes * 60 + 1;
    _startTicker();
  }

  void _startTicker() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || !_isPlaying) return;
      if (_positionSeconds + 1 >= _totalSeconds) {
        setState(() {
          _positionSeconds = _totalSeconds;
          _isPlaying = false;
        });
      } else {
        setState(() => _positionSeconds++);
      }
    });
  }

  void _seekBy(int delta) {
    setState(() {
      _positionSeconds = (_positionSeconds + delta).clamp(0, _totalSeconds);
    });
  }

  String _format(int s) {
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final rem = (s % 60).toString().padLeft(2, '0');
    return '$m:$rem';
  }

  void _showInfoSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1A1B3E),
              Color(0xFF0A0B1D),
            ],
          ),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.item.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              widget.item.description,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
                height: 1.38,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.12),
                ),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'FOR YOUR SAFETY',
                    style: TextStyle(
                      color: HorizonColors.accentAmber,
                      fontSize: 10,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Practice sitting or lying down. Stop if lightheaded. Don’t practice while driving or in water.',
                    style: TextStyle(
                      color: HorizonColors.secondaryText,
                      fontSize: 13.5,
                      fontFamily: 'Inter',
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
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
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress =
        (_totalSeconds == 0 ? 0.0 : _positionSeconds / _totalSeconds)
            .clamp(0.0, 1.0);
    const totalTicks = 28;
    final activeTick = (progress * (totalTicks - 1)).round();

    return Scaffold(
      backgroundColor: HorizonColors.skyBottom,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Warm sunset water atmosphere matching the Breathe Easy screen
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 500,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.0, 0.25, 0.55, 0.85, 1.0],
                  colors: [
                    Color(0xFFB58652),
                    Color(0xFF42454B),
                    Color(0xFF4E4039),
                    Color(0xFF14111D),
                    HorizonColors.skyBottom,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context, _favorited),
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                      IconButton(
                        onPressed: _showInfoSheet,
                        tooltip: 'Class info',
                        icon: const Icon(
                          Icons.info_outline_rounded,
                          color: Colors.white,
                          size: 21,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(flex: 3),

                // Title, coach, and favorite heart
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.item.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.6,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'with ${widget.item.coach}',
                              style: const TextStyle(
                                color: HorizonColors.secondaryText,
                                fontSize: 13.5,
                                fontFamily: 'Inter',
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () =>
                            setState(() => _favorited = !_favorited),
                        icon: Icon(
                          _favorited
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: _favorited
                              ? HorizonColors.accentPink
                              : Colors.white,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Timestamp badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: HorizonColors.cardFill,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.16),
                    ),
                  ),
                  child: Text(
                    _format(_positionSeconds),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Tick scrubber
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(totalTicks, (i) {
                    final selected = i == activeTick;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _positionSeconds =
                              ((i / (totalTicks - 1)) * _totalSeconds).round();
                        });
                      },
                      child: Container(
                        width: 10,
                        alignment: Alignment.center,
                        child: Container(
                          width: selected ? 10 : 2,
                          height: selected ? 26 : 12,
                          decoration: BoxDecoration(
                            color: selected
                                ? const Color(0xFF454664)
                                : (i < activeTick
                                    ? HorizonColors.accentBlue
                                    : Colors.white.withValues(alpha: 0.2)),
                            borderRadius:
                                BorderRadius.circular(selected ? 5 : 2),
                            border: selected
                                ? Border.all(
                                    color: Colors.white.withValues(alpha: 0.35),
                                  )
                                : null,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _format(_positionSeconds),
                        style: const TextStyle(
                          color: HorizonColors.mutedText,
                          fontSize: 11,
                          fontFamily: 'Inter',
                        ),
                      ),
                      Text(
                        _format(_totalSeconds),
                        style: const TextStyle(
                          color: HorizonColors.mutedText,
                          fontSize: 11,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Audio playback controls
                if (_isPlaying)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _PlayerCircleButton(
                        icon: Icons.replay_10_rounded,
                        size: 46,
                        onTap: () => _seekBy(-15),
                      ),
                      const SizedBox(width: 22),
                      _PlayerCircleButton(
                        icon: Icons.pause_rounded,
                        size: 64,
                        onTap: () => setState(() => _isPlaying = false),
                      ),
                      const SizedBox(width: 22),
                      _PlayerCircleButton(
                        icon: Icons.forward_10_rounded,
                        size: 46,
                        onTap: () => _seekBy(15),
                      ),
                    ],
                  )
                else
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _PlayerCircleButton(
                        icon: Icons.stop_rounded,
                        size: 52,
                        onTap: () => Navigator.pop(context, _favorited),
                      ),
                      const SizedBox(width: 20),
                      GestureDetector(
                        onTap: () => setState(() => _isPlaying = true),
                        child: Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.white.withValues(alpha: 0.35),
                                blurRadius: 24,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            color: Color(0xFF101028),
                            size: 32,
                          ),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 22),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayerCircleButton extends StatelessWidget {
  final IconData icon;
  final double size;
  final VoidCallback onTap;

  const _PlayerCircleButton({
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
        child: Icon(icon, color: Colors.white, size: size * 0.46),
      ),
    );
  }
}
