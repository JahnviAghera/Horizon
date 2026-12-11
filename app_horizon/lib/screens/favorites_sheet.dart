import 'package:app_horizon/models/horizon_app_state.dart';
import 'package:app_horizon/screens/class_collection_screen.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

/// Modal bottom sheet displaying saved Exercises and Guided Classes.
Future<void> showFavoritesSheet(
  BuildContext context, {
  required Set<String> favoriteExercises,
  required Set<String> favoriteClasses,
  required VoidCallback onAddExercise,
  required VoidCallback onAddClass,
  required ValueChanged<String> onOpenExercise,
  required ValueChanged<GuidedClassItem> onOpenClass,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _FavoritesSheet(
      favoriteExercises: favoriteExercises,
      favoriteClasses: favoriteClasses,
      onAddExercise: onAddExercise,
      onAddClass: onAddClass,
      onOpenExercise: onOpenExercise,
      onOpenClass: onOpenClass,
    ),
  );
}

class _FavoritesSheet extends StatefulWidget {
  final Set<String> favoriteExercises;
  final Set<String> favoriteClasses;
  final VoidCallback onAddExercise;
  final VoidCallback onAddClass;
  final ValueChanged<String> onOpenExercise;
  final ValueChanged<GuidedClassItem> onOpenClass;

  const _FavoritesSheet({
    required this.favoriteExercises,
    required this.favoriteClasses,
    required this.onAddExercise,
    required this.onAddClass,
    required this.onOpenExercise,
    required this.onOpenClass,
  });

  @override
  State<_FavoritesSheet> createState() => _FavoritesSheetState();
}

class _FavoritesSheetState extends State<_FavoritesSheet> {
  int _filter = 0; // 0: All, 1: Exercises, 2: Classes

  @override
  Widget build(BuildContext context) {
    final showExercises = _filter == 0 || _filter == 1;
    final showClasses = _filter == 0 || _filter == 2;
    final matchedClasses = kGuidedClasses
        .where((c) => widget.favoriteClasses.contains(c.title))
        .toList();
    final isEmpty =
        widget.favoriteExercises.isEmpty && widget.favoriteClasses.isEmpty;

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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              const Text(
                'Your Favorites',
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
                      LucideIcons.x,
                      color: Color(0xFFD5EB78),
                      size: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final tab in [(0, 'All'), (1, 'Exercises'), (2, 'Classes')])
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: GestureDetector(
                    onTap: () => setState(() => _filter = tab.$1),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: _filter == tab.$1
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: _filter == tab.$1
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.14),
                        ),
                      ),
                      child: Text(
                        tab.$2,
                        style: TextStyle(
                          color: _filter == tab.$1
                              ? const Color(0xFF0E0D28)
                              : Colors.white,
                          fontSize: 12.5,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 22),

          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              children: [
                if (showExercises) ...[
                  const Text(
                    'Exercises',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...widget.favoriteExercises.map(
                    (title) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        onTap: () {
                          Navigator.pop(context);
                          widget.onOpenExercise(title);
                        },
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.12),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                LucideIcons.wind,
                                color: HorizonColors.portalIce,
                                size: 17,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14.5,
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  _AddMoreRow(
                    onTap: () {
                      Navigator.pop(context);
                      widget.onAddExercise();
                    },
                  ),
                  const SizedBox(height: 20),
                ],
                if (showClasses) ...[
                  const Text(
                    'Guided Classes',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...matchedClasses.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GuidedClassRowCard(
                        item: item,
                        onTap: () {
                          Navigator.pop(context);
                          widget.onOpenClass(item);
                        },
                      ),
                    ),
                  ),
                  _AddMoreRow(
                    onTap: () {
                      Navigator.pop(context);
                      widget.onAddClass();
                    },
                  ),
                ],
                if (isEmpty && _filter == 0) ...[
                  const SizedBox(height: 28),
                  const Center(child: HorizonGlassOrbCard(scale: 0.8)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AddMoreRow extends StatelessWidget {
  final VoidCallback onTap;

  const _AddMoreRow({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
                border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
              ),
              child: const Icon(LucideIcons.plus, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 10),
            const Text(
              'Add more',
              style: TextStyle(
                color: HorizonColors.secondaryText,
                fontSize: 13.5,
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
