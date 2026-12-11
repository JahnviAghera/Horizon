import 'dart:async';
import 'package:app_horizon/screens/breathing_session_screen.dart';
import 'package:app_horizon/screens/horizon_primary_button.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:flutter/material.dart';

/// Night wind-down routine intro screen ("Wind down for deeper sleep").
class WindDownScreen extends StatelessWidget {
  const WindDownScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return HorizonBackground(
      child: HorizonResponsiveColumn(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
              const Text(
                'Night routine',
                style: TextStyle(
                  color: HorizonColors.mutedText,
                  fontSize: 12.5,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Wind down',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w700,
              letterSpacing: -0.8,
            ),
          ),
          const Text(
            'for deeper sleep',
            style: TextStyle(
              color: HorizonColors.secondaryText,
              fontSize: 30,
              fontStyle: FontStyle.italic,
              fontFamily: 'InstrumentSerif',
            ),
          ),
          const Spacer(),

          // Glowing night portal oval window
          _PortalOvalWindow(isMorning: false),
          const SizedBox(height: 22),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: HorizonColors.cardFill,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
            ),
            child: const Text(
              '4-7-8 · 10 min',
              style: TextStyle(
                color: HorizonColors.secondaryText,
                fontSize: 12,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'A slow exhale breathing pattern that tells\nyour body it is time to rest.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: HorizonColors.mutedText,
              fontSize: 13,
              fontFamily: 'Inter',
              height: 1.4,
            ),
          ),
          const Spacer(),

          HorizonPrimaryButton(
            label: 'Start Wind Down',
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const SleepTimerScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Sleep Timer configurator, active countdown, and Good Morning summary flow.
class SleepTimerScreen extends StatefulWidget {
  const SleepTimerScreen({super.key});

  @override
  State<SleepTimerScreen> createState() => _SleepTimerScreenState();
}

class _SleepTimerScreenState extends State<SleepTimerScreen> {
  int _minutes = 30;
  String _soundscape = 'Rain';
  int _stage = 0; // 0: setup, 1: active countdown, 2: good morning
  int _remainingSeconds = 22 * 60 + 14;
  Timer? _timer;

  void _startTimer() {
    setState(() {
      _stage = 1;
      _remainingSeconds = _minutes * 60;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        t.cancel();
        setState(() => _stage = 2);
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  String _format(int s) {
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final r = (s % 60).toString().padLeft(2, '0');
    return '$m:$r';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_stage == 1) {
      return HorizonBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            child: Column(
              children: [
                const Spacer(),
                Container(
                  width: 82,
                  height: 82,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const RadialGradient(
                      colors: [Colors.white, Color(0xFFA7B5FF)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF8FA6FF).withValues(alpha: 0.45),
                        blurRadius: 34,
                        spreadRadius: 6,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'Breathe out slowly...',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontStyle: FontStyle.italic,
                    fontFamily: 'InstrumentSerif',
                  ),
                ),
                const Spacer(),
                Text(
                  _format(_remainingSeconds),
                  style: const TextStyle(
                    color: HorizonColors.secondaryText,
                    fontSize: 34,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$_soundscape · fading out',
                  style: const TextStyle(
                    color: HorizonColors.mutedText,
                    fontSize: 12.5,
                    fontFamily: 'Inter',
                  ),
                ),
                const Spacer(),
                InkWell(
                  onTap: () {
                    _timer?.cancel();
                    setState(() => _stage = 2);
                  },
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: HorizonColors.cardFill,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.16),
                      ),
                    ),
                    child: const Icon(
                      Icons.stop_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_stage == 2) {
      return HorizonBackground(
        warmHorizonGlow: true,
        child: HorizonResponsiveColumn(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
          children: [
            const Text(
              'Wednesday, 22 April',
              style: TextStyle(
                color: HorizonColors.mutedText,
                fontSize: 12,
                fontFamily: 'Inter',
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Good morning',
              style: TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w700,
                letterSpacing: -0.7,
              ),
            ),
            const Spacer(),
            const _PortalOvalWindow(isMorning: true),
            const SizedBox(height: 24),
            Row(
              children: const [
                Expanded(
                  child: _MorningStatCard(
                    label: 'SLEPT',
                    value: '7h 40',
                    colors: [Color(0xFF4267F6), Color(0xFF1F2764)],
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _MorningStatCard(
                    label: 'WIND DOWNS',
                    value: '5 NIGHTS',
                    colors: [Color(0xFFEA934E), Color(0xFFA73D2B)],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Text(
              'Start your day with a 3 minute energising\nbreath.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: HorizonColors.secondaryText,
                fontSize: 13.5,
                fontFamily: 'Inter',
                height: 1.4,
              ),
            ),
            const Spacer(),
            HorizonPrimaryButton(
              label: 'Wake Up Breath',
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const BreathingSessionScreen(
                      minutes: 3,
                      inhaleSeconds: 4,
                      exhaleSeconds: 4,
                      title: 'Wake Up Breath',
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      );
    }

    // Stage 0: Sleep Timer config
    return HorizonBackground(
      child: HorizonResponsiveColumn(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
              const Text(
                'Sleep Timer',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$_minutes',
                style: const TextStyle(
                  color: HorizonColors.accentPink,
                  fontSize: 54,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                  height: 1.0,
                ),
              ),
              const SizedBox(width: 4),
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'MIN',
                  style: TextStyle(
                    color: HorizonColors.accentPink,
                    fontSize: 10,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Audio fades out as you drift off',
            style: TextStyle(
              color: HorizonColors.mutedText,
              fontSize: 13,
              fontFamily: 'Inter',
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: HorizonColors.cardFill,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
            ),
            child: Text(
              '$_minutes min',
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
            children: [10, 15, 20, 25, 30, 35, 40, 45, 50, 60].map((m) {
              final selected = m == _minutes;
              return GestureDetector(
                onTap: () => setState(() => _minutes = m),
                child: Container(
                  width: 24,
                  alignment: Alignment.center,
                  child: Container(
                    width: selected ? 14 : 2.5,
                    height: selected ? 28 : 12,
                    decoration: BoxDecoration(
                      color: selected
                          ? const Color(0xFF454664)
                          : (m < _minutes
                              ? HorizonColors.accentBlue
                              : Colors.white.withValues(alpha: 0.22)),
                      borderRadius: BorderRadius.circular(selected ? 7 : 2),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const Spacer(),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Soundscape',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final s in ['Rain', 'Ocean', 'Forest', 'Off'])
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _soundscape = s),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: HorizonColors.cardFill,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _soundscape == s
                              ? HorizonColors.accentBlue
                              : Colors.white.withValues(alpha: 0.14),
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            s == 'Off'
                                ? Icons.remove_rounded
                                : Icons.waves_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            s,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontFamily: 'Inter',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const Spacer(),
          HorizonPrimaryButton(
            label: 'Start',
            onPressed: _startTimer,
          ),
        ],
      ),
    );
  }
}

class _PortalOvalWindow extends StatelessWidget {
  final bool isMorning;

  const _PortalOvalWindow({required this.isMorning});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 170,
      height: 220,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(85),
        color: const Color(0xFF1A2248),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(72),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isMorning
                ? const [
                    Color(0xFF203A76),
                    Color(0xFF7FA6D6),
                    Color(0xFFF3BF88),
                    Color(0xFF0A0D1E),
                  ]
                : const [
                    Color(0xFF0B112B),
                    Color(0xFF182A66),
                    Color(0xFF090B17),
                  ],
          ),
        ),
        child: Align(
          alignment: const Alignment(0, 0.45),
          child: Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Color(0x99FFD59B),
                  blurRadius: 18,
                  spreadRadius: 4,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MorningStatCard extends StatelessWidget {
  final String label;
  final String value;
  final List<Color> colors;

  const _MorningStatCard({
    required this.label,
    required this.value,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 82,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(colors: colors),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 9.5,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
