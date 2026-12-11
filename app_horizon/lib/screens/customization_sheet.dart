import 'package:app_horizon/models/horizon_app_state.dart';
import 'package:app_horizon/screens/horizon_primary_button.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:flutter/material.dart';

/// Modal bottom sheet for customizing background theme, soundscape, tone, vibration, and voice.
Future<HorizonCustomization?> showCustomizationSheet(
  BuildContext context, {
  required HorizonCustomization current,
}) {
  return showModalBottomSheet<HorizonCustomization>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _CustomizationSheet(initial: current),
  );
}

class _CustomizationSheet extends StatefulWidget {
  final HorizonCustomization initial;

  const _CustomizationSheet({required this.initial});

  @override
  State<_CustomizationSheet> createState() => _CustomizationSheetState();
}

class _CustomizationSheetState extends State<_CustomizationSheet> {
  late HorizonThemeMode _theme;
  late HorizonCustomization _config;

  @override
  void initState() {
    super.initState();
    _theme = horizonThemeNotifier.value;
    _config = widget.initial;
  }

  Color get _highlightColor => switch (_theme) {
        HorizonThemeMode.night => HorizonColors.accentBlue,
        HorizonThemeMode.moss => const Color(0xFF4CD97B),
        HorizonThemeMode.black => Colors.white,
      };

  @override
  Widget build(BuildContext context) {
    final bgTop = switch (_theme) {
      HorizonThemeMode.night => const Color(0xFF14193A),
      HorizonThemeMode.moss => const Color(0xFF0E2315),
      HorizonThemeMode.black => const Color(0xFF121218),
    };

    return Container(
      height: MediaQuery.of(context).size.height * 0.86,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [bgTop, const Color(0xFF070812)],
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              const Text(
                'Customization',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: InkWell(
                  onTap: () => Navigator.pop(context),
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      color: Color(0xFFD5EB78),
                      size: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              children: [
                const _GroupLabel('Background'),
                _OptionRowContainer(
                  children: [
                    _OrbOptionTile(
                      label: 'Night',
                      orbColors: const [Color(0xFF90BDFF), Color(0xFF113DBD)],
                      selected: _theme == HorizonThemeMode.night,
                      highlightColor: _highlightColor,
                      onTap: () {
                        setState(() => _theme = HorizonThemeMode.night);
                        horizonThemeNotifier.value = HorizonThemeMode.night;
                      },
                    ),
                    _OrbOptionTile(
                      label: 'Moss',
                      orbColors: const [Color(0xFF97E87A), Color(0xFF2B6B2E)],
                      selected: _theme == HorizonThemeMode.moss,
                      highlightColor: _highlightColor,
                      onTap: () {
                        setState(() => _theme = HorizonThemeMode.moss);
                        horizonThemeNotifier.value = HorizonThemeMode.moss;
                      },
                    ),
                    _OrbOptionTile(
                      label: 'Black',
                      orbColors: const [Color(0xFF424554), Color(0xFF0A0A10)],
                      selected: _theme == HorizonThemeMode.black,
                      highlightColor: _highlightColor,
                      onTap: () {
                        setState(() => _theme = HorizonThemeMode.black);
                        horizonThemeNotifier.value = HorizonThemeMode.black;
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                const _GroupLabel('Soundscape'),
                _OptionRowContainer(
                  children: [
                    for (final item in [
                      ('Forest', [const Color(0xFF63D06C), const Color(0xFF225C2A)]),
                      ('River', [const Color(0xFF8BD7FF), const Color(0xFF1B77B5)]),
                      ('Drone', [const Color(0xFFDDE2EB), const Color(0xFF687082)]),
                    ])
                      _OrbOptionTile(
                        label: item.$1,
                        orbColors: item.$2,
                        selected: _config.soundscape == item.$1,
                        highlightColor: _highlightColor,
                        onTap: () => setState(
                          () => _config = _config.copyWith(soundscape: item.$1),
                        ),
                      ),
                    _IconOptionTile(
                      label: 'Off',
                      icon: Icons.remove_rounded,
                      selected: _config.soundscape == 'Off',
                      highlightColor: _highlightColor,
                      onTap: () => setState(
                        () => _config = _config.copyWith(soundscape: 'Off'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                const _GroupLabel('Inhale / Exhale Tone'),
                _OptionRowContainer(
                  children: [
                    for (final item in [
                      ('Sine', Icons.waves_rounded),
                      ('Synth', Icons.music_note_rounded),
                      ('Bowl', Icons.auto_awesome_rounded),
                      ('Off', Icons.remove_rounded),
                    ])
                      _IconOptionTile(
                        label: item.$1,
                        icon: item.$2,
                        selected: _config.tone == item.$1,
                        highlightColor: _highlightColor,
                        onTap: () => setState(
                          () => _config = _config.copyWith(tone: item.$1),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),

                const _GroupLabel('Vibration'),
                _OptionRowContainer(
                  children: [
                    _IconOptionTile(
                      label: 'On',
                      icon: Icons.vibration_rounded,
                      selected: _config.vibration,
                      highlightColor: _highlightColor,
                      onTap: () => setState(
                        () => _config = _config.copyWith(vibration: true),
                      ),
                    ),
                    _IconOptionTile(
                      label: 'Off',
                      icon: Icons.mobile_off_rounded,
                      selected: !_config.vibration,
                      highlightColor: _highlightColor,
                      onTap: () => setState(
                        () => _config = _config.copyWith(vibration: false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                const _GroupLabel('Voice Guide'),
                _OptionRowContainer(
                  children: [
                    _OrbOptionTile(
                      label: 'Lexi',
                      orbColors: const [Color(0xFFFF7CD5), Color(0xFF9C168E)],
                      selected: _config.voiceGuide == 'Lexi',
                      highlightColor: _highlightColor,
                      onTap: () => setState(
                        () => _config = _config.copyWith(voiceGuide: 'Lexi'),
                      ),
                    ),
                    _OrbOptionTile(
                      label: 'Max',
                      orbColors: const [Color(0xFF7D8FFF), Color(0xFF282FB3)],
                      selected: _config.voiceGuide == 'Max',
                      highlightColor: _highlightColor,
                      onTap: () => setState(
                        () => _config = _config.copyWith(voiceGuide: 'Max'),
                      ),
                    ),
                    _IconOptionTile(
                      label: 'Off',
                      icon: Icons.remove_rounded,
                      selected: _config.voiceGuide == 'Off',
                      highlightColor: _highlightColor,
                      onTap: () => setState(
                        () => _config = _config.copyWith(voiceGuide: 'Off'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),

          const SizedBox(height: 12),
          HorizonPrimaryButton(
            label: 'Save',
            onPressed: () => Navigator.pop(context, _config),
          ),
        ],
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  final String text;

  const _GroupLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13.5,
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _OptionRowContainer extends StatelessWidget {
  final List<Widget> children;

  const _OptionRowContainer({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Row(
        children: children.map((c) => Expanded(child: c)).toList(),
      ),
    );
  }
}

class _OrbOptionTile extends StatelessWidget {
  final String label;
  final List<Color> orbColors;
  final bool selected;
  final Color highlightColor;
  final VoidCallback onTap;

  const _OrbOptionTile({
    required this.label,
    required this.orbColors,
    required this.selected,
    required this.highlightColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: selected
              ? highlightColor.withValues(alpha: 0.22)
              : Colors.transparent,
          border: Border.all(
            color: selected ? highlightColor : Colors.transparent,
            width: 1.4,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: orbColors),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : HorizonColors.mutedText,
                fontSize: 11,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IconOptionTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color highlightColor;
  final VoidCallback onTap;

  const _IconOptionTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.highlightColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: selected
              ? highlightColor.withValues(alpha: 0.22)
              : Colors.transparent,
          border: Border.all(
            color: selected ? highlightColor : Colors.transparent,
            width: 1.4,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.12),
              ),
              child: Icon(icon, color: Colors.white, size: 14),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : HorizonColors.mutedText,
                fontSize: 11,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
