import 'package:flutter/material.dart';

/// Custom vector icon set engineered to match Lucide's exact design specification.
///
/// Design rules replicated from Lucide (`https://lucide.dev/guide/design/icon-design-guide`):
/// - Canvas / ViewBox: fixed `24 × 24` coordinate system scaled uniformly to `size`.
/// - Live area: `20 × 20` inside a `2px` perimeter padding (`2..22`).
/// - Stroke width: `2.0` logical pixels in the 24×24 grid (`2.0 * (size / 24)`).
/// - Stroke caps & joins: `StrokeCap.round` and `StrokeJoin.round`.
/// - Minimum gap between distinct strokes: `2px` in the 24×24 grid.
/// - Corner radius: `2px` on primary geometric containers, `1px` on small inner details.
enum HorizonCustomGlyph {
  /// Closed relaxed eyes & soft smile (replaces relaxed-face emoji).
  calmRelief,

  /// Heavy-lidded crescent eyes & yawning mouth (replaces sleepy-face emoji).
  sleepyFace,

  /// Two-pan balance beam representing equilibrium (replaces scales emoji).
  balanceScale,

  /// Symmetrical lungs & trachea outline for calibration/lung health.
  lungs,

  /// Gentle concentric breathwave / exhale ripple for guided pacing.
  breathWave,

  /// Three-petal meditative lotus for mindfulness collections.
  calmLotus,

  /// Crescent moon with four-point star for sleep & guided calm.
  moonStar,

  /// Cloud with crescent moon (replaces cloudMoon).
  cloudMoon,

  /// Smiling face (replaces smile).
  smile,

  /// Lightning bolt (replaces zap).
  zap,

  /// Simplified brain lobes (replaces brain).
  brain,

  /// Speech / cognition bubble (replaces messageSquare).
  messageSquare,

  /// Wind currents (replaces wind).
  wind,

  /// Heart outline (replaces heart).
  heart,

  /// Pulse activity waveform (replaces activity).
  activity,

  /// Botanical leaf (replaces leaf).
  leaf,

  /// Heart with pulse line (replaces heartPulse).
  heartPulse,

  /// Upward trend arrow (replaces trendingUp).
  trendingUp,

  /// Document / Terms sheet icon (replaces fileText).
  fileText,

  /// Shield with checkmark for Privacy Policy (replaces shieldCheck).
  shieldCheck,

  /// Conical flask for optional Research Opt-In (replaces flaskConical).
  flaskConical,
}

/// Renders a custom Lucide-matched monochrome stroke icon on a 24×24 grid.
class HorizonLucideIcon extends StatelessWidget {
  final HorizonCustomGlyph glyph;
  final double size;
  final Color color;
  final double strokeWidth;

  const HorizonLucideIcon(
    this.glyph, {
    super.key,
    this.size = 24,
    this.color = Colors.white,
    this.strokeWidth = 2.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _HorizonLucidePainter(
          glyph: glyph,
          color: color,
          baseStrokeWidth: strokeWidth,
        ),
      ),
    );
  }
}

class _HorizonLucidePainter extends CustomPainter {
  final HorizonCustomGlyph glyph;
  final Color color;
  final double baseStrokeWidth;

  const _HorizonLucidePainter({
    required this.glyph,
    required this.color,
    required this.baseStrokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Scale normalized 24×24 Lucide coordinates onto the widget's render box.
    final scale = size.width / 24.0;
    canvas.save();
    canvas.scale(scale, size.height / 24.0);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = baseStrokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (glyph) {
      case HorizonCustomGlyph.calmRelief:
        // Outer circle within 2px padding: center (12, 12), radius 10.
        canvas.drawCircle(const Offset(12, 12), 10, paint);
        // Relaxed closed eyes (downward arcs with 2px spacing).
        final leftEye = Path()
          ..moveTo(7.5, 10)
          ..quadraticBezierTo(9, 11.4, 10.5, 10);
        final rightEye = Path()
          ..moveTo(13.5, 10)
          ..quadraticBezierTo(15, 11.4, 16.5, 10);
        // Gentle peaceful smile.
        final smile = Path()
          ..moveTo(8.8, 14.8)
          ..quadraticBezierTo(12, 17.2, 15.2, 14.8);
        canvas.drawPath(leftEye, paint);
        canvas.drawPath(rightEye, paint);
        canvas.drawPath(smile, paint);

      case HorizonCustomGlyph.sleepyFace:
        // Outer circle on 24×24 grid.
        canvas.drawCircle(const Offset(12, 12), 10, paint);
        // Closed sleepy crescents.
        final leftSleep = Path()
          ..moveTo(7.5, 10.5)
          ..quadraticBezierTo(9, 9.2, 10.5, 10.5);
        final rightSleep = Path()
          ..moveTo(13.5, 10.5)
          ..quadraticBezierTo(15, 9.2, 16.5, 10.5);
        // Small circular yawning mouth.
        canvas.drawCircle(const Offset(12, 15.6), 1.6, paint);
        canvas.drawPath(leftSleep, paint);
        canvas.drawPath(rightSleep, paint);

      case HorizonCustomGlyph.balanceScale:
        // Central pillar + base line (2px inside bottom edge).
        canvas.drawLine(const Offset(12, 3), const Offset(12, 20), paint);
        canvas.drawLine(const Offset(7, 20), const Offset(17, 20), paint);
        // Horizontal balance crossbar.
        canvas.drawLine(const Offset(4, 7), const Offset(20, 7), paint);
        // Left & right triangular slings + curved pans.
        final leftPan = Path()
          ..moveTo(4, 7)
          ..lineTo(2.5, 13.5)
          ..quadraticBezierTo(5.5, 15.8, 8.5, 13.5)
          ..lineTo(7, 7);
        final rightPan = Path()
          ..moveTo(17, 7)
          ..lineTo(15.5, 13.5)
          ..quadraticBezierTo(18.5, 15.8, 21.5, 13.5)
          ..lineTo(20, 7);
        canvas.drawPath(leftPan, paint);
        canvas.drawPath(rightPan, paint);

      case HorizonCustomGlyph.lungs:
        // Central trachea bifurcating into left and right bronchi.
        canvas.drawLine(const Offset(12, 3), const Offset(12, 10), paint);
        final bronchi = Path()
          ..moveTo(8.5, 12.5)
          ..lineTo(12, 9.5)
          ..lineTo(15.5, 12.5);
        canvas.drawPath(bronchi, paint);
        // Left lung lobe (clean 2px margin).
        final leftLobe = Path()
          ..moveTo(9.8, 6.2)
          ..cubicTo(5.2, 6.2, 3, 10.8, 3, 16.2)
          ..quadraticBezierTo(3, 20, 6.5, 20)
          ..lineTo(9.2, 19.6)
          ..quadraticBezierTo(10.2, 19.4, 10.2, 17.5)
          ..lineTo(10.2, 7.2)
          ..quadraticBezierTo(10.2, 6.2, 9.8, 6.2);
        // Right lung lobe (mirrored symmetrically).
        final rightLobe = Path()
          ..moveTo(14.2, 6.2)
          ..cubicTo(18.8, 6.2, 21, 10.8, 21, 16.2)
          ..quadraticBezierTo(21, 20, 17.5, 20)
          ..lineTo(14.8, 19.6)
          ..quadraticBezierTo(13.8, 19.4, 13.8, 17.5)
          ..lineTo(13.8, 7.2)
          ..quadraticBezierTo(13.8, 6.2, 14.2, 6.2);
        canvas.drawPath(leftLobe, paint);
        canvas.drawPath(rightLobe, paint);

      case HorizonCustomGlyph.breathWave:
        // Three stacked sinusoidal air currents spaced by 4px vertically.
        for (final y in [7.5, 12.0, 16.5]) {
          final wave = Path()
            ..moveTo(3, y)
            ..cubicTo(6.5, y - 2.6, 8.5, y - 2.6, 12, y)
            ..cubicTo(15.5, y + 2.6, 17.5, y + 2.6, 21, y);
          canvas.drawPath(wave, paint);
        }

      case HorizonCustomGlyph.calmLotus:
        // Center petal + two symmetric outer petals + resting horizon line.
        final centerPetal = Path()
          ..moveTo(12, 4)
          ..cubicTo(15, 7.5, 15, 12.5, 12, 17)
          ..cubicTo(9, 12.5, 9, 7.5, 12, 4);
        final leftPetal = Path()
          ..moveTo(11, 16.8)
          ..cubicTo(6.2, 16.2, 3.8, 12.4, 4.5, 8.2)
          ..cubicTo(7.4, 9.2, 9.5, 11.4, 10.5, 14.5);
        final rightPetal = Path()
          ..moveTo(13, 16.8)
          ..cubicTo(17.8, 16.2, 20.2, 12.4, 19.5, 8.2)
          ..cubicTo(16.6, 9.2, 14.5, 11.4, 13.5, 14.5);
        canvas.drawPath(centerPetal, paint);
        canvas.drawPath(leftPetal, paint);
        canvas.drawPath(rightPetal, paint);
        canvas.drawLine(const Offset(5, 20), const Offset(19, 20), paint);

      case HorizonCustomGlyph.moonStar:
        // Lucide moon-star crescent (24x24 grid) + 4-point sparkle top-right.
        final moon = Path()
          ..moveTo(12, 3)
          ..cubicTo(7.0, 3, 3, 7.0, 3, 12)
          ..cubicTo(3, 17.0, 7.0, 21, 12, 21)
          ..cubicTo(15.6, 21, 18.7, 18.9, 20.1, 15.8)
          ..cubicTo(19.0, 16.2, 17.8, 16.4, 16.5, 16.4)
          ..cubicTo(11.6, 16.4, 7.6, 12.4, 7.6, 7.5)
          ..cubicTo(7.6, 6.2, 7.8, 5.0, 8.2, 3.9)
          ..cubicTo(9.4, 3.3, 10.7, 3, 12, 3);
        canvas.drawPath(moon, paint);
        canvas.drawLine(const Offset(18, 4), const Offset(18, 9), paint);
        canvas.drawLine(const Offset(15.5, 6.5), const Offset(20.5, 6.5), paint);

      case HorizonCustomGlyph.cloudMoon:
        final cloud = Path()
          ..moveTo(7, 19)
          ..lineTo(15.5, 19)
          ..cubicTo(18, 19, 19.5, 17.2, 19.5, 15.2)
          ..cubicTo(19.5, 13.3, 18, 11.7, 16, 11.6)
          ..cubicTo(15.3, 8.9, 12.9, 7, 10, 7)
          ..cubicTo(6.7, 7, 4, 9.7, 4, 13)
          ..cubicTo(4, 16.3, 5.3, 19, 7, 19);
        canvas.drawPath(cloud, paint);
        final miniMoon = Path()
          ..moveTo(16.5, 4.2)
          ..cubicTo(15.2, 5.5, 15.5, 7.8, 17.2, 8.8)
          ..cubicTo(18.5, 9.5, 19.8, 9.2, 20.5, 8.4);
        canvas.drawPath(miniMoon, paint);

      case HorizonCustomGlyph.smile:
        canvas.drawCircle(const Offset(12, 12), 10, paint);
        canvas.drawCircle(const Offset(9, 9.5), 0.7, paint);
        canvas.drawCircle(const Offset(15, 9.5), 0.7, paint);
        final happy = Path()
          ..moveTo(8, 14)
          ..quadraticBezierTo(12, 17.5, 16, 14);
        canvas.drawPath(happy, paint);

      case HorizonCustomGlyph.zap:
        final bolt = Path()
          ..moveTo(13, 2)
          ..lineTo(4, 14)
          ..lineTo(12, 14)
          ..lineTo(11, 22)
          ..lineTo(20, 10)
          ..lineTo(12, 10)
          ..close();
        canvas.drawPath(bolt, paint);

      case HorizonCustomGlyph.brain:
        canvas.drawLine(const Offset(12, 4.5), const Offset(12, 19.5), paint);
        final left = Path()
          ..moveTo(12, 5)
          ..cubicTo(8, 4.2, 5, 6.8, 5.5, 10)
          ..cubicTo(4, 11.5, 4.5, 15, 7, 15.8)
          ..cubicTo(7.2, 18.5, 9.5, 19.8, 12, 19);
        final right = Path()
          ..moveTo(12, 5)
          ..cubicTo(16, 4.2, 19, 6.8, 18.5, 10)
          ..cubicTo(20, 11.5, 19.5, 15, 17, 15.8)
          ..cubicTo(16.8, 18.5, 14.5, 19.8, 12, 19);
        canvas.drawPath(left, paint);
        canvas.drawPath(right, paint);

      case HorizonCustomGlyph.messageSquare:
        final box = Path()
          ..moveTo(21, 15)
          ..cubicTo(21, 16.1, 20.1, 17, 19, 17)
          ..lineTo(7, 17)
          ..lineTo(3, 21)
          ..lineTo(3, 5)
          ..cubicTo(3, 3.9, 3.9, 3, 5, 3)
          ..lineTo(19, 3)
          ..cubicTo(20.1, 3, 21, 3.9, 21, 5)
          ..close();
        canvas.drawPath(box, paint);

      case HorizonCustomGlyph.wind:
        final topWind = Path()
          ..moveTo(3, 8)
          ..lineTo(15.5, 8)
          ..cubicTo(17.5, 8, 18.5, 6.2, 17.5, 4.8)
          ..cubicTo(16.7, 3.7, 15, 3.8, 14.3, 4.8);
        final midWind = Path()
          ..moveTo(3, 12)
          ..lineTo(18.5, 12)
          ..cubicTo(20.2, 12, 21, 13.8, 20, 15)
          ..cubicTo(19.2, 16, 17.5, 15.8, 17, 14.8);
        final botWind = Path()
          ..moveTo(3, 16)
          ..lineTo(11.5, 16)
          ..cubicTo(13, 16, 13.8, 17.5, 13, 18.6)
          ..cubicTo(12.2, 19.6, 10.7, 19.5, 10.2, 18.6);
        canvas.drawPath(topWind, paint);
        canvas.drawPath(midWind, paint);
        canvas.drawPath(botWind, paint);

      case HorizonCustomGlyph.heart:
        final heartPath = Path()
          ..moveTo(12, 20.5)
          ..cubicTo(12, 20.5, 3.5, 14.6, 3.5, 8.8)
          ..cubicTo(3.5, 5.8, 5.9, 3.8, 8.5, 3.8)
          ..cubicTo(10.2, 3.8, 11.4, 4.7, 12, 6.0)
          ..cubicTo(12.6, 4.7, 13.8, 3.8, 15.5, 3.8)
          ..cubicTo(18.1, 3.8, 20.5, 5.8, 20.5, 8.8)
          ..cubicTo(20.5, 14.6, 12, 20.5, 12, 20.5);
        canvas.drawPath(heartPath, paint);

      case HorizonCustomGlyph.activity:
        final pulse = Path()
          ..moveTo(2.5, 12)
          ..lineTo(6.5, 12)
          ..lineTo(9.5, 4.5)
          ..lineTo(14.5, 19.5)
          ..lineTo(17.5, 12)
          ..lineTo(21.5, 12);
        canvas.drawPath(pulse, paint);

      case HorizonCustomGlyph.leaf:
        final leafPath = Path()
          ..moveTo(11, 20)
          ..cubicTo(5, 20, 4, 14, 4, 11)
          ..cubicTo(4, 6, 10, 4, 19, 4)
          ..cubicTo(19, 13, 17, 20, 11, 20);
        canvas.drawPath(leafPath, paint);
        canvas.drawLine(const Offset(4, 20), const Offset(13, 11), paint);

      case HorizonCustomGlyph.heartPulse:
        final hp = Path()
          ..moveTo(12, 20.5)
          ..cubicTo(12, 20.5, 3.5, 14.6, 3.5, 8.8)
          ..cubicTo(3.5, 5.8, 5.9, 3.8, 8.5, 3.8)
          ..cubicTo(10.2, 3.8, 11.4, 4.7, 12, 6.0)
          ..cubicTo(12.6, 4.7, 13.8, 3.8, 15.5, 3.8)
          ..cubicTo(18.1, 3.8, 20.5, 5.8, 20.5, 8.8)
          ..cubicTo(20.5, 14.6, 12, 20.5, 12, 20.5);
        canvas.drawPath(hp, paint);
        final beat = Path()
          ..moveTo(6.5, 12)
          ..lineTo(9.2, 12)
          ..lineTo(10.8, 9.2)
          ..lineTo(13.2, 14.5)
          ..lineTo(14.8, 12)
          ..lineTo(17.5, 12);
        canvas.drawPath(beat, paint);

      case HorizonCustomGlyph.trendingUp:
        final trend = Path()
          ..moveTo(3, 17)
          ..lineTo(9.5, 10.5)
          ..lineTo(13.5, 14.5)
          ..lineTo(21, 7);
        canvas.drawPath(trend, paint);
        final arrow = Path()
          ..moveTo(15.5, 7)
          ..lineTo(21, 7)
          ..lineTo(21, 12.5);
        canvas.drawPath(arrow, paint);

      case HorizonCustomGlyph.fileText:
        final doc = Path()
          ..moveTo(14.5, 2)
          ..lineTo(6, 2)
          ..cubicTo(4.9, 2, 4, 2.9, 4, 4)
          ..lineTo(4, 20)
          ..cubicTo(4, 21.1, 4.9, 22, 6, 22)
          ..lineTo(18, 22)
          ..cubicTo(19.1, 22, 20, 21.1, 20, 20)
          ..lineTo(20, 7.5)
          ..close();
        canvas.drawPath(doc, paint);
        final fold = Path()
          ..moveTo(14, 2)
          ..lineTo(14, 8)
          ..lineTo(20, 8);
        canvas.drawPath(fold, paint);
        canvas.drawLine(const Offset(8, 13), const Offset(16, 13), paint);
        canvas.drawLine(const Offset(8, 17), const Offset(13, 17), paint);

      case HorizonCustomGlyph.shieldCheck:
        final shield = Path()
          ..moveTo(12, 2.5)
          ..lineTo(19.5, 5.5)
          ..lineTo(19.5, 11.5)
          ..cubicTo(19.5, 16.5, 16.2, 19.8, 12, 21.5)
          ..cubicTo(7.8, 19.8, 4.5, 16.5, 4.5, 11.5)
          ..lineTo(4.5, 5.5)
          ..close();
        canvas.drawPath(shield, paint);
        final check = Path()
          ..moveTo(9, 12)
          ..lineTo(11, 14)
          ..lineTo(15.2, 9.8);
        canvas.drawPath(check, paint);

      case HorizonCustomGlyph.flaskConical:
        canvas.drawLine(const Offset(9, 3), const Offset(15, 3), paint);
        final flask = Path()
          ..moveTo(10, 3)
          ..lineTo(10, 9.5)
          ..lineTo(5.2, 18.2)
          ..cubicTo(4.5, 19.5, 5.4, 21, 6.9, 21)
          ..lineTo(17.1, 21)
          ..cubicTo(18.6, 21, 19.5, 19.5, 18.8, 18.2)
          ..lineTo(14, 9.5)
          ..lineTo(14, 3);
        canvas.drawPath(flask, paint);
        canvas.drawLine(const Offset(7.5, 15.5), const Offset(16.5, 15.5), paint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HorizonLucidePainter oldDelegate) =>
      oldDelegate.glyph != glyph ||
      oldDelegate.color != color ||
      oldDelegate.baseStrokeWidth != baseStrokeWidth;
}
