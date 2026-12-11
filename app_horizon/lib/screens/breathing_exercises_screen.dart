import 'package:app_horizon/screens/exercise_detail_screen.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

/// Exercise item displayed in the Breathing Exercises catalog grid.
class BreathingExerciseItem {
  final String title;
  final IconData? icon;
  final bool hasBlueDot;
  final int minutes;
  final int techniqueIndex;
  final int inhaleSeconds;
  final int exhaleSeconds;

  const BreathingExerciseItem({
    required this.title,
    this.icon,
    this.hasBlueDot = false,
    this.minutes = 5,
    this.techniqueIndex = 0,
    this.inhaleSeconds = 4,
    this.exhaleSeconds = 6,
  });
}

/// Shared catalog of all breathing exercises using Lucide vector icons.
const List<BreathingExerciseItem> kBreathingExercises = [
  BreathingExerciseItem(
    title: 'Calm',
    icon: LucideIcons.wind,
    hasBlueDot: true,
    minutes: 5,
    techniqueIndex: 0,
    inhaleSeconds: 4,
    exhaleSeconds: 6,
  ),
  BreathingExerciseItem(
    title: '3-Part Breath',
    minutes: 5,
    techniqueIndex: 0,
  ),
  BreathingExerciseItem(
    title: '4-7-8',
    minutes: 5,
    techniqueIndex: 2,
    inhaleSeconds: 4,
    exhaleSeconds: 8,
  ),
  BreathingExerciseItem(
    title: 'Air Hunger',
    minutes: 4,
    techniqueIndex: 1,
  ),
  BreathingExerciseItem(
    title: 'Allergies',
    minutes: 5,
    techniqueIndex: 0,
  ),
  BreathingExerciseItem(
    title: 'Alleviate',
    minutes: 6,
    techniqueIndex: 2,
  ),
  BreathingExerciseItem(
    title: 'Cool Down',
    minutes: 5,
    techniqueIndex: 0,
  ),
  BreathingExerciseItem(
    title: 'Lion’s Breath',
    minutes: 4,
    techniqueIndex: 1,
  ),
  BreathingExerciseItem(
    title: 'Stress Relief',
    minutes: 5,
    techniqueIndex: 0,
  ),
  BreathingExerciseItem(
    title: 'Stuffy Nose',
    minutes: 4,
    techniqueIndex: 1,
  ),
  BreathingExerciseItem(
    title: 'Tranquil',
    minutes: 7,
    techniqueIndex: 2,
  ),
  BreathingExerciseItem(
    title: 'Unwind',
    minutes: 6,
    techniqueIndex: 2,
  ),
  BreathingExerciseItem(
    title: 'Uplift',
    icon: LucideIcons.sprout,
    minutes: 4,
    techniqueIndex: 1,
  ),
  BreathingExerciseItem(
    title: 'Walking',
    minutes: 5,
    techniqueIndex: 0,
  ),
];

/// Full-screen catalog of breathing exercises reachable from "View all".
class BreathingExercisesScreen extends StatefulWidget {
  final Set<String> initialFavorites;
  final String? initialSelectedTitle;

  const BreathingExercisesScreen({
    super.key,
    this.initialFavorites = const {},
    this.initialSelectedTitle,
  });

  @override
  State<BreathingExercisesScreen> createState() =>
      _BreathingExercisesScreenState();
}

class _BreathingExercisesScreenState extends State<BreathingExercisesScreen> {
  late final Set<String> _favorites;
  String? _selectedTitle;
  bool _favoritesOnly = false;

  @override
  void initState() {
    super.initState();
    _favorites = Set<String>.from(widget.initialFavorites);
    _selectedTitle = widget.initialSelectedTitle;
  }

  Future<void> _openExerciseDetail(BreathingExerciseItem item) async {
    setState(() => _selectedTitle = item.title);
    final res = await Navigator.push<({bool favorited, bool completed})>(
      context,
      MaterialPageRoute(
        builder: (_) => ExerciseDetailScreen(
          exercise: item,
          initiallyFavorited: _favorites.contains(item.title),
        ),
      ),
    );
    if (!mounted || res == null) return;
    setState(() {
      if (res.favorited) {
        _favorites.add(item.title);
      } else {
        _favorites.remove(item.title);
      }
    });
    if (res.completed) {
      Navigator.pop(context, _favorites);
    }
  }

  @override
  Widget build(BuildContext context) {
    final visible = _favoritesOnly
        ? kBreathingExercises
            .where((e) => _favorites.contains(e.title))
            .toList()
        : kBreathingExercises;

    return HorizonBackground(
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => Navigator.pop(context, _favorites),
                  icon: const Icon(
                    LucideIcons.chevronLeft,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ),
            const Text(
              'Breathing Exercises',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w700,
                letterSpacing: -0.7,
              ),
            ),
            const SizedBox(height: 8),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 28),
              child: Text(
                'Find structured breathing protocols to practice anywhere, for any goal',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: HorizonColors.mutedText,
                  fontSize: 13.5,
                  fontFamily: 'Inter',
                  height: 1.38,
                ),
              ),
            ),
            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  _FilterChipPill(
                    label: 'All',
                    selected: !_favoritesOnly,
                    onTap: () => setState(() => _favoritesOnly = false),
                  ),
                  if (_favorites.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    _FilterChipPill(
                      label: 'Favorites',
                      selected: _favoritesOnly,
                      onTap: () => setState(() => _favoritesOnly = true),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),

            Expanded(
              child: GridView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.06,
                ),
                itemCount: visible.length,
                itemBuilder: (context, index) {
                  final item = visible[index];
                  final isSelected = _selectedTitle == item.title;
                  final isFavorite = _favorites.contains(item.title);
                  return _ExerciseGridCard(
                    item: item,
                    isSelected: isSelected,
                    isFavorite: isFavorite,
                    onToggleFavorite: () {
                      setState(() {
                        if (!_favorites.remove(item.title)) {
                          _favorites.add(item.title);
                        }
                      });
                    },
                    onTap: () => _openExerciseDetail(item),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? Colors.white : HorizonColors.cardFill,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? Colors.white
                : Colors.white.withValues(alpha: 0.16),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? const Color(0xFF0E0D28) : Colors.white,
            fontSize: 12.5,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _ExerciseGridCard extends StatelessWidget {
  final BreathingExerciseItem item;
  final bool isSelected;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final VoidCallback onTap;

  const _ExerciseGridCard({
    required this.item,
    required this.isSelected,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: isSelected
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF1A254B),
                      Color(0xFF284EA2),
                    ],
                  )
                : const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF171633),
                      Color(0xFF1E1C3B),
                    ],
                  ),
            border: Border.all(
              color: isSelected
                  ? HorizonColors.accentBlue
                  : Colors.white.withValues(alpha: 0.14),
              width: isSelected ? 1.8 : 1.0,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: HorizonColors.accentBlue.withValues(alpha: 0.25),
                      blurRadius: 18,
                    ),
                  ]
                : null,
          ),
          child: Stack(
            children: [
              if (item.hasBlueDot)
                const Align(
                  alignment: Alignment.topLeft,
                  child: CircleAvatar(
                    radius: 3.5,
                    backgroundColor: Color(0xFF36B8EA),
                  ),
                ),
              Align(
                alignment: Alignment.topRight,
                child: GestureDetector(
                  onTap: onToggleFavorite,
                  child: Icon(
                    LucideIcons.heart,
                    color: isFavorite
                        ? HorizonColors.accentPink
                        : HorizonColors.mutedText,
                    size: 16,
                  ),
                ),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (item.icon != null) ...[
                      Icon(
                        item.icon,
                        color: HorizonColors.portalIce,
                        size: 18,
                      ),
                      const SizedBox(height: 6),
                    ],
                    Text(
                      item.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
