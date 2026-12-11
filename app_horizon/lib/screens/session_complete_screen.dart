import 'dart:math' as math;
import 'package:app_horizon/screens/horizon_primary_button.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

/// Session completion summary screen displaying breaths taken, streak,
/// total sessions, and optional post-session stress rating for research data.
class SessionCompleteScreen extends StatefulWidget {
  final int breathsCount;
  final int streakDays;
  final int totalSessions;
  final String sessionTitle;

  const SessionCompleteScreen({
    super.key,
    this.breathsCount = 1,
    this.streakDays = 1,
    this.totalSessions = 1,
    this.sessionTitle = 'Coherent',
  });

  @override
  State<SessionCompleteScreen> createState() => _SessionCompleteScreenState();
}

class _SessionCompleteScreenState extends State<SessionCompleteScreen> {
  bool _favorited = false;
  bool _sharedNotice = false;
  int? _postStressRating;

  @override
  Widget build(BuildContext context) {
    return HorizonBackground(
      child: HorizonResponsiveColumn(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 18),
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: InkWell(
                  onTap: () => setState(() => _favorited = !_favorited),
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: HorizonColors.cardFill.withValues(alpha: 0.85),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.14),
                      ),
                    ),
                    child: Icon(
                      LucideIcons.heart,
                      color: _favorited
                          ? HorizonColors.accentPink
                          : Colors.white,
                      size: 17,
                    ),
                  ),
                ),
              ),
              const HorizonLogo(),
            ],
          ),
          const Spacer(),

          SizedBox(
            width: 190,
            height: 190,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(190, 190),
                  painter: _BreathsDialPainter(),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${widget.breathsCount}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 46,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w700,
                        height: 1.0,
                        letterSpacing: -1.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Breaths',
                      style: TextStyle(
                        color: HorizonColors.secondaryText,
                        fontSize: 12.5,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          const Text(
            'Session complete.\nEvery breath builds steady calm.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w600,
              height: 1.38,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 16),

          // Post-session stress rating (1-5) for paired research delta
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: HorizonColors.cardFill,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Stress after (1–5):',
                  style: TextStyle(
                    color: HorizonColors.secondaryText,
                    fontSize: 12,
                    fontFamily: 'Inter',
                  ),
                ),
                const SizedBox(width: 8),
                for (int r = 1; r <= 5; r++)
                  GestureDetector(
                    onTap: () => setState(() => _postStressRating = r),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: CircleAvatar(
                        radius: 13,
                        backgroundColor: _postStressRating == r
                            ? HorizonColors.accentBlue
                            : Colors.white.withValues(alpha: 0.10),
                        child: Text(
                          '$r',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          Row(
            children: [
              Expanded(
                child: _SummaryStatCard(
                  label: 'STREAK',
                  value: '${widget.streakDays}',
                  unit: 'DAYS',
                  gradientColors: const [
                    Color(0xFFEA934E),
                    Color(0xFFA73D2B),
                  ],
                  trailing: Icon(
                    LucideIcons.flame,
                    color: Colors.white.withValues(alpha: 0.9),
                    size: 26,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SummaryStatCard(
                  label: 'TOTAL SESSIONS',
                  value: '${widget.totalSessions}',
                  gradientColors: const [
                    Color(0xFF4267F6),
                    Color(0xFF1F2764),
                  ],
                  trailing: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0.92),
                          const Color(0xFF8FA6FF).withValues(alpha: 0.35),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const Spacer(flex: 2),

          HorizonPrimaryButton(
            label: 'Continue',
            onPressed: () {
              Navigator.pop(context, _postStressRating);
            },
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => setState(() => _sharedNotice = true),
            child: Text(
              _sharedNotice ? 'Summary copied' : 'Share',
              style: const TextStyle(
                color: HorizonColors.mutedText,
                fontSize: 13.5,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryStatCard extends StatelessWidget {
  final String label;
  final String value;
  final String? unit;
  final List<Color> gradientColors;
  final Widget trailing;

  const _SummaryStatCard({
    required this.label,
    required this.value,
    this.unit,
    required this.gradientColors,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 86,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 9.5,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w700,
                  height: 1.0,
                ),
              ),
              if (unit != null) ...[
                const SizedBox(width: 4),
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text(
                    unit!,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 9.5,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              trailing,
            ],
          ),
        ],
      ),
    );
  }
}

class _BreathsDialPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2 - 4;
    const int tickCount = 60;

    for (int i = 0; i < tickCount; i++) {
      final angle = -math.pi / 2 + (i / tickCount) * math.pi * 2;
      final isMajor = i % 5 == 0;
      final innerRadius = outerRadius - (isMajor ? 14 : 9);
      final isHighlighted = i >= 54 || i <= 4;

      canvas.drawLine(
        Offset(
          center.dx + innerRadius * math.cos(angle),
          center.dy + innerRadius * math.sin(angle),
        ),
        Offset(
          center.dx + outerRadius * math.cos(angle),
          center.dy + outerRadius * math.sin(angle),
        ),
        Paint()
          ..color = isHighlighted
              ? Colors.white
              : Colors.white.withValues(alpha: 0.32)
          ..strokeWidth = isMajor ? 2.4 : 1.5
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
