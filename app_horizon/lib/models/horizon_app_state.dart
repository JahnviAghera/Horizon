import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

/// Guided class catalog entry shared across Discover, Class Collection, and Player.
class GuidedClassItem {
  final String title;
  final String coach;
  final int minutes;
  final String description;
  final Color avatarColor;
  final String initials;

  const GuidedClassItem({
    required this.title,
    required this.coach,
    required this.minutes,
    required this.description,
    required this.avatarColor,
    required this.initials,
  });
}

/// Reminder schedule entry displayed in the Reminders sheet and synced to Supabase.
class ReminderItem {
  final String label;
  final IconData icon;
  final String timeLabel;
  final String frequency;
  final bool automatic;

  const ReminderItem({
    required this.label,
    required this.icon,
    required this.timeLabel,
    this.frequency = 'Everyday',
    this.automatic = true,
  });

  /// Resolves a Lucide icon for a stored reminder window label.
  static IconData iconForLabel(String label) {
    return switch (label) {
      'Morning' => LucideIcons.sunrise,
      'Afternoon' => LucideIcons.sun,
      _ => LucideIcons.moon,
    };
  }
}

/// User customization preferences edited in the Customization sheet.
class HorizonCustomization {
  final String soundscape;
  final String tone;
  final bool vibration;
  final String voiceGuide;

  const HorizonCustomization({
    this.soundscape = 'River',
    this.tone = 'Sine',
    this.vibration = true,
    this.voiceGuide = 'Lexi',
  });

  HorizonCustomization copyWith({
    String? soundscape,
    String? tone,
    bool? vibration,
    String? voiceGuide,
  }) {
    return HorizonCustomization(
      soundscape: soundscape ?? this.soundscape,
      tone: tone ?? this.tone,
      vibration: vibration ?? this.vibration,
      voiceGuide: voiceGuide ?? this.voiceGuide,
    );
  }
}

/// Built-in guided classes matching the Horizon Discover and Class Collection screens.
const List<GuidedClassItem> kGuidedClasses = [
  GuidedClassItem(
    title: 'Breathe Easy',
    coach: 'Eli Navarro',
    minutes: 6,
    description:
        'Find inner calm with Coach Eli’s guided breathing exercises. Perfect for moments of overwhelm or needing serenity.',
    avatarColor: Color(0xFF72B9A5),
    initials: 'EN',
  ),
  GuidedClassItem(
    title: 'Breathing 101',
    coach: 'Mara Quinn',
    minutes: 9,
    description:
        'Master nasal diaphragmatic breathing fundamentals to strengthen your respiratory baseline.',
    avatarColor: Color(0xFFE09F7D),
    initials: 'MQ',
  ),
  GuidedClassItem(
    title: 'Breathing Through Crisis',
    coach: 'Sol Adeyemi',
    minutes: 11,
    description:
        'Rapid vagus-nerve down-regulation techniques designed for high-stress spikes.',
    avatarColor: Color(0xFF8FA6FF),
    initials: 'SA',
  ),
  GuidedClassItem(
    title: 'Breathing for Balance',
    coach: 'Eli Navarro',
    minutes: 4,
    description:
        'Restore autonomic equilibrium with symmetrical coherent cadence.',
    avatarColor: Color(0xFF72B9A5),
    initials: 'EN',
  ),
  GuidedClassItem(
    title: 'Evening Wind-Down',
    coach: 'Mara Quinn',
    minutes: 8,
    description:
        'Slow extended-exhale relaxation to prepare your nervous system for deep sleep.',
    avatarColor: Color(0xFFE09F7D),
    initials: 'MQ',
  ),
];
