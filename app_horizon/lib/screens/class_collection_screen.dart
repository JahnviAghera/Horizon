import 'package:app_horizon/models/horizon_app_state.dart';
import 'package:app_horizon/screens/guided_audio_player_screen.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:flutter/material.dart';

/// Guided class collection detail screen ("Calming Body and Mind").
class ClassCollectionScreen extends StatefulWidget {
  final String title;
  final String description;
  final Set<String> favoriteClasses;

  const ClassCollectionScreen({
    super.key,
    this.title = 'Calming Body and\nMind',
    this.description =
        'This guided class will help you calm your body and mind with the help of breathing. Feel rejuvenated on completing the class!',
    this.favoriteClasses = const {},
  });

  @override
  State<ClassCollectionScreen> createState() => _ClassCollectionScreenState();
}

class _ClassCollectionScreenState extends State<ClassCollectionScreen> {
  String _selectedClassTitle = kGuidedClasses.first.title;
  late final Set<String> _favorites;

  @override
  void initState() {
    super.initState();
    _favorites = Set<String>.from(widget.favoriteClasses);
  }

  Future<void> _openClass(GuidedClassItem item) async {
    setState(() => _selectedClassTitle = item.title);
    final updatedFavorite = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => GuidedAudioPlayerScreen(
          item: item,
          initiallyFavorited: _favorites.contains(item.title),
        ),
      ),
    );
    if (!mounted || updatedFavorite == null) return;
    setState(() {
      if (updatedFavorite) {
        _favorites.add(item.title);
      } else {
        _favorites.remove(item.title);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HorizonColors.skyBottom,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Misty forest upper backdrop fading into deep night
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 360,
            child: CustomPaint(painter: _CollectionForestBackdrop()),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: () => Navigator.pop(context, _favorites),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Text(
                    widget.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w700,
                      height: 1.16,
                      letterSpacing: -0.7,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    widget.description,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: HorizonColors.secondaryText,
                      fontSize: 12.5,
                      fontFamily: 'Inter',
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(999),
                    border:
                        Border.all(color: Colors.white.withValues(alpha: 0.22)),
                  ),
                  child: const Text(
                    '21 classes',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 22),

                Expanded(
                  child: ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                    itemCount: kGuidedClasses.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = kGuidedClasses[index];
                      final isSelected = item.title == _selectedClassTitle;
                      return GuidedClassRowCard(
                        item: item,
                        showActiveDot: isSelected,
                        onTap: () => _openClass(item),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Reusable coach-avatar guided class row shared by Discover and Class Collection.
class GuidedClassRowCard extends StatelessWidget {
  final GuidedClassItem item;
  final bool showActiveDot;
  final VoidCallback onTap;

  const GuidedClassRowCard({
    super.key,
    required this.item,
    this.showActiveDot = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: HorizonColors.cardFill.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: showActiveDot
                  ? HorizonColors.accentBlue.withValues(alpha: 0.65)
                  : Colors.white.withValues(alpha: 0.14),
            ),
          ),
          child: Stack(
            children: [
              if (showActiveDot)
                const Positioned(
                  left: 0,
                  top: 0,
                  child: CircleAvatar(
                    radius: 3.2,
                    backgroundColor: Color(0xFF36B8EA),
                  ),
                ),
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: item.avatarColor.withValues(alpha: 0.25),
                    child: Text(
                      item.initials,
                      style: TextStyle(
                        color: item.avatarColor,
                        fontSize: 13,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'with ${item.coach}',
                          style: const TextStyle(
                            color: HorizonColors.mutedText,
                            fontSize: 12,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${item.minutes}',
                        style: const TextStyle(
                          color: HorizonColors.accentAmber,
                          fontSize: 21,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w700,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Padding(
                        padding: EdgeInsets.only(top: 2),
                        child: Text(
                          'MIN',
                          style: TextStyle(
                            color: HorizonColors.accentAmber,
                            fontSize: 8.5,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CollectionForestBackdrop extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF475452),
            Color(0xFF283436),
            Color(0xFF0A0D18),
            HorizonColors.skyBottom,
          ],
          stops: [0.0, 0.45, 0.85, 1.0],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
