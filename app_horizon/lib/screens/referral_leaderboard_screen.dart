import 'package:app_horizon/screens/horizon_primary_button.dart';
import 'package:app_horizon/services/supabase_service.dart';
import 'package:app_horizon/widgets/horizon_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';

/// Referral program & strictly opt-in community leaderboard screen.
class ReferralLeaderboardScreen extends StatefulWidget {
  const ReferralLeaderboardScreen({super.key});

  @override
  State<ReferralLeaderboardScreen> createState() =>
      _ReferralLeaderboardScreenState();
}

class _ReferralLeaderboardScreenState extends State<ReferralLeaderboardScreen> {
  final _redeemController = TextEditingController();
  final _aliasController = TextEditingController();

  late bool _leaderboardOptIn;
  List<LeaderboardEntry> _entries = const [];
  bool _loading = true;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    final progress = HorizonSupabaseService.instance.progress;
    _leaderboardOptIn = progress.leaderboardOptIn;
    _aliasController.text = progress.leaderboardAlias;
    _loadLeaderboard();
  }

  Future<void> _loadLeaderboard() async {
    final rows = await HorizonSupabaseService.instance.fetchOptedInLeaderboard();
    if (!mounted) return;
    setState(() {
      _entries = rows;
      _loading = false;
    });
  }

  Future<void> _toggleLeaderboard(bool value) async {
    setState(() => _leaderboardOptIn = value);
    await HorizonSupabaseService.instance.updateLeaderboardOptIn(
      optIn: value,
      alias: _aliasController.text,
    );
    await _loadLeaderboard();
  }

  Future<void> _redeem() async {
    final ok = await HorizonSupabaseService.instance
        .redeemReferralCode(_redeemController.text);
    if (!mounted) return;
    setState(() {
      _statusMessage = ok
          ? 'Referral code applied!'
          : 'Could not redeem code (check code or sign in online).';
    });
  }

  @override
  void dispose() {
    _redeemController.dispose();
    _aliasController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final code = HorizonSupabaseService.instance.progress.referralCode.isNotEmpty
        ? HorizonSupabaseService.instance.progress.referralCode
        : 'OFFLINE';

    return HorizonBackground(
      child: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      LucideIcons.chevronLeft,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
                const Text(
                  'Referrals & Leaderboard',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Referral invite card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: HorizonColors.cardFill,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: HorizonColors.accentBlue.withValues(alpha: 0.45),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        LucideIcons.gift,
                        color: HorizonColors.accentAmber,
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Invite Friends to Horizon',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Share your personal code so friends can link their practice with yours.',
                    style: TextStyle(
                      color: HorizonColors.mutedText,
                      fontSize: 12.5,
                      fontFamily: 'Inter',
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            code,
                            style: const TextStyle(
                              color: HorizonColors.portalIce,
                              fontSize: 16,
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.4,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      IconButton(
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: code));
                          setState(() => _statusMessage = 'Referral code copied');
                        },
                        icon: const Icon(
                          LucideIcons.copy,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _redeemController,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13.5,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Enter friend’s referral code',
                            hintStyle: const TextStyle(
                              color: HorizonColors.mutedText,
                            ),
                            isDense: true,
                            filled: true,
                            fillColor: Colors.white.withValues(alpha: 0.05),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: _redeem,
                        child: const Text('Apply'),
                      ),
                    ],
                  ),
                  if (_statusMessage != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _statusMessage!,
                      style: const TextStyle(
                        color: Color(0xFF52E5A8),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Opt-in community leaderboard section
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: HorizonColors.cardFill,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.14),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            LucideIcons.trophy,
                            color: HorizonColors.accentAmber,
                            size: 18,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Community Leaderboard',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      Switch(
                        value: _leaderboardOptIn,
                        onChanged: _toggleLeaderboard,
                        activeThumbColor: HorizonColors.accentBlue,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Strictly opt-in. Only your chosen alias and total mindful minutes appear when enabled.',
                    style: TextStyle(
                      color: HorizonColors.mutedText,
                      fontSize: 12,
                      fontFamily: 'Inter',
                    ),
                  ),
                  if (_leaderboardOptIn) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: _aliasController,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'Display alias (e.g. MorningBreather)',
                        hintStyle: const TextStyle(
                          color: HorizonColors.mutedText,
                        ),
                        isDense: true,
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.05),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    HorizonPrimaryButton(
                      label: 'Update Leaderboard Alias',
                      onPressed: () => _toggleLeaderboard(true),
                    ),
                  ],
                  const SizedBox(height: 16),
                  if (_loading)
                    const Center(child: CircularProgressIndicator())
                  else if (_entries.isEmpty)
                    const Text(
                      'No opted-in participants loaded yet. Opt in above or connect to Supabase to view live rankings.',
                      style: TextStyle(
                        color: HorizonColors.mutedText,
                        fontSize: 12.5,
                      ),
                    )
                  else
                    ..._entries.map(
                      (row) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: row.isMe
                                ? HorizonColors.accentBlue.withValues(alpha: 0.2)
                                : Colors.white.withValues(alpha: 0.04),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Text(
                                '#${row.rank}',
                                style: const TextStyle(
                                  color: HorizonColors.accentAmber,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  row.alias,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Text(
                                '${row.totalMinutes} min',
                                style: const TextStyle(
                                  color: HorizonColors.secondaryText,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
