import 'dart:math' as math;
import 'package:app_horizon/models/horizon_app_state.dart';
import 'package:app_horizon/screens/horizon_primary_button.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

/// Modal bottom sheet for managing daily breathing reminders.
Future<List<ReminderItem>?> showRemindersSheet(
  BuildContext context, {
  required List<ReminderItem> current,
}) {
  return showModalBottomSheet<List<ReminderItem>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _RemindersSheet(initial: current),
  );
}

class _RemindersSheet extends StatefulWidget {
  final List<ReminderItem> initial;

  const _RemindersSheet({required this.initial});

  @override
  State<_RemindersSheet> createState() => _RemindersSheetState();
}

class _RemindersSheetState extends State<_RemindersSheet> {
  static const List<ReminderItem> _presets = [
    ReminderItem(
      label: 'Morning',
      icon: LucideIcons.sunrise,
      timeLabel: '9:00 AM',
    ),
    ReminderItem(
      label: 'Afternoon',
      icon: LucideIcons.sun,
      timeLabel: '2:30 PM',
    ),
    ReminderItem(
      label: 'Night',
      icon: LucideIcons.moon,
      timeLabel: '9:30 PM',
    ),
  ];

  late List<ReminderItem> _reminders;
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    _reminders = List<ReminderItem>.from(widget.initial);
  }

  void _addNextReminder() {
    final next = _presets[_reminders.length % _presets.length];
    setState(() => _reminders.add(next));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF141736), Color(0xFF070815)],
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: () => setState(() => _editing = !_editing),
                child: Text(
                  _editing ? 'Done' : 'Edit',
                  style: const TextStyle(
                    color: HorizonColors.mutedText,
                    fontSize: 14,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const Text(
                'Reminders',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                ),
              ),
              InkWell(
                onTap: _addNextReminder,
                customBorder: const CircleBorder(),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.08),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.14),
                    ),
                  ),
                  child: const Icon(
                    LucideIcons.plus,
                    color: Colors.white,
                    size: 17,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Expanded(
            child: _reminders.isEmpty
                ? const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      HorizonGlassOrbCard(scale: 0.88),
                      SizedBox(height: 22),
                      Text(
                        'No reminders yet',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Tap + to pick a time and we’ll nudge you to breathe.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: HorizonColors.mutedText,
                          fontSize: 12.5,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ],
                  )
                : ListView(
                    physics: const BouncingScrollPhysics(),
                    children: [
                      ..._reminders.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final r = entry.value;
                        final parts = r.timeLabel.split(' ');
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.06),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.14),
                              ),
                            ),
                            child: Row(
                              children: [
                                if (_editing)
                                  IconButton(
                                    onPressed: () => setState(
                                      () => _reminders.removeAt(idx),
                                    ),
                                    icon: const Icon(
                                      LucideIcons.minusCircle,
                                      color: HorizonColors.accentPink,
                                      size: 20,
                                    ),
                                  ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            r.icon,
                                            color: HorizonColors.accentAmber,
                                            size: 16,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            r.label,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 15,
                                              fontFamily: 'Inter',
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        r.frequency,
                                        style: const TextStyle(
                                          color: HorizonColors.mutedText,
                                          fontSize: 12,
                                          fontFamily: 'Inter',
                                        ),
                                      ),
                                      if (r.automatic) ...[
                                        const SizedBox(height: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white
                                                .withValues(alpha: 0.08),
                                            borderRadius:
                                                BorderRadius.circular(999),
                                          ),
                                          child: const Text(
                                            'automatic',
                                            style: TextStyle(
                                              color:
                                                  HorizonColors.secondaryText,
                                              fontSize: 10,
                                              fontFamily: 'Inter',
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      parts.first,
                                      style: const TextStyle(
                                        color: HorizonColors.accentAmber,
                                        fontSize: 28,
                                        fontFamily: 'Inter',
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    if (parts.length > 1)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          top: 4,
                                          left: 3,
                                        ),
                                        child: Text(
                                          parts.last,
                                          style: const TextStyle(
                                            color: HorizonColors.accentAmber,
                                            fontSize: 10,
                                            fontFamily: 'Inter',
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      }),

                      Container(
                        height: 86,
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFFFFD84D),
                              Color(0xFFF3A712),
                            ],
                          ),
                        ),
                        child: Row(
                          children: [
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'NEXT BREATH',
                                  style: TextStyle(
                                    color: Color(0xFF423107),
                                    fontSize: 9.5,
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                Text(
                                  'Scheduled',
                                  style: TextStyle(
                                    color: Color(0xFF171203),
                                    fontSize: 20,
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 18),
                            Expanded(
                              child: CustomPaint(
                                size: const Size(double.infinity, 40),
                                painter: _ReminderWavePainter(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),

          const SizedBox(height: 14),
          HorizonPrimaryButton(
            label: 'Save',
            onPressed: () => Navigator.pop(context, _reminders),
          ),
        ],
      ),
    );
  }
}

class _ReminderWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final dotPaint =
        Paint()..color = const Color(0xFF171203).withValues(alpha: 0.5);
    const int count = 16;
    for (int i = 0; i < count; i++) {
      final t = i / (count - 1);
      final x = t * size.width;
      final y = size.height * 0.5 - math.sin(t * math.pi * 1.4) * 12;
      canvas.drawCircle(Offset(x, y), 1.3, dotPaint);
    }
    const selT = 0.52;
    canvas.drawCircle(
      Offset(
        selT * size.width,
        size.height * 0.5 - math.sin(selT * math.pi * 1.4) * 12,
      ),
      4.5,
      Paint()..color = const Color(0xFF171203),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
