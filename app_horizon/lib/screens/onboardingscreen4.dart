
import 'package:app_horizon/models/onboarding_flow_data.dart';
import 'package:app_horizon/screens/onboardingscreen5.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:app_horizon/widgets/horizon_lucide_icons.dart';
import 'package:flutter/material.dart';

/// Onboarding screen 4 allowing multi-selection of user breathwork goals.
class Onboarding4 extends StatefulWidget {
  final ValueChanged<Set<String>>? onContinue;

  const Onboarding4({
    super.key,
    this.onContinue,
  });

  @override
  State<Onboarding4> createState() => _Onboarding4State();
}

class _Onboarding4State extends State<Onboarding4> {
  static const Color secondaryText = HorizonColors.mutedText;

  final Set<String> selectedGoals = {};

  static const List<_GoalOption> goals = [
    _GoalOption(HorizonCustomGlyph.moonStar, 'Better Sleep'),
    _GoalOption(HorizonCustomGlyph.wind, 'Stress or Anxiety'),
    _GoalOption(HorizonCustomGlyph.trendingUp, 'Improve My Mood'),
    _GoalOption(HorizonCustomGlyph.zap, 'Energy & Focus'),
    _GoalOption(HorizonCustomGlyph.heart, 'Overall Health'),
  ];

  void toggleGoal(String goal) {
    setState(() {
      if (selectedGoals.contains(goal)) {
        selectedGoals.remove(goal);
      } else {
        selectedGoals.add(goal);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasSelection = selectedGoals.isNotEmpty;

    return HorizonBackground(
      child: SafeArea(
        child: Column(
          children: [
            // Horizon logo
            const Padding(
              padding: EdgeInsets.only(top: 20),
              child: HorizonLogo(fontSize: 20),
            ),

                // Main content
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      28, 36, 28, 20,
                    ),
                    child: Column(
                      children: [
                        // Heading
                        const Text(
                          'What are your goals\nwith Horizon?',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w700,
                            height: 1.22,
                            letterSpacing: -0.7,
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Subtitle
                        const Text(
                          'Choose all that apply',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: secondaryText,
                            fontSize: 16,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        const SizedBox(height: 32),

                        // Goal options
                        ...goals.map((goal) {
                          final isSelected =
                              selectedGoals.contains(goal.title);

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _GoalCard(
                              goal: goal,
                              isSelected: isSelected,
                              onTap: () => toggleGoal(goal.title),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),

                // Continue button
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    24, 12, 24, 20,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 62,
                    child: ElevatedButton(
                      onPressed: hasSelection
                          ? () {
                              widget.onContinue?.call(selectedGoals);
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => Onboarding5(
                                    flowData: OnboardingFlowData(
                                      goals: Set<String>.from(selectedGoals),
                                    ),
                                  ),
                                ),
                              );
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: Colors.white,
                        disabledBackgroundColor:
                            const Color(0xFF121123),
                        foregroundColor: const Color(0xFF080719),
                        disabledForegroundColor:
                            Colors.white.withValues(alpha: 0.45),
                        shape: const StadiumBorder(
                          side: BorderSide(
                            color: Color(0xFF242238),
                            width: 1,
                          ),
                        ),
                      ),
                      child: const Text(
                        'Continue',
                        style: TextStyle(
                          fontSize: 18,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
        ),
      ),
    );
  }
}

// ======================================================
// GOAL OPTION MODEL
// ======================================================

class _GoalOption {
  final HorizonCustomGlyph glyph;
  final String title;

  const _GoalOption(this.glyph, this.title);
}

// ======================================================
// GOAL SELECTION CARD
// ======================================================

class _GoalCard extends StatelessWidget {
  final _GoalOption goal;
  final bool isSelected;
  final VoidCallback onTap;

  const _GoalCard({
    required this.goal,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(21),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeInOut,
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(21),
            gradient: isSelected
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF1F3872),
                      Color(0xFF2B4B96),
                    ],
                  )
                : const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF0E1630),
                      Color(0xFF151E3C),
                    ],
                  ),
            border: Border.all(
              color: isSelected
                  ? HorizonColors.accentAmber
                  : Colors.white.withValues(alpha: 0.16),
              width: isSelected ? 1.8 : 1.1,
            ),
          ),
          child: Row(
            children: [
              HorizonLucideIcon(
                goal.glyph,
                color: isSelected
                    ? HorizonColors.accentAmber
                    : HorizonColors.secondaryText,
                size: 19,
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Text(
                  goal.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                    letterSpacing: -0.3,
                  ),
                ),
              ),

              if (isSelected)
                const Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 23,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

