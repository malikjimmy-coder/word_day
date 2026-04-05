import 'package:clipboard/clipboard.dart';
import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../data/firebase_service.dart';
import '../models/user_stats.dart';
import '../widgets/stats_bar_chart.dart';
import '../widgets/streak_badge.dart';

class StatsScreen extends StatelessWidget {
  final UserStats stats;
  final int?      highlightGuess;
  final bool      isDark;
  final String    emojiGrid;
  final String    countdown;

  const StatsScreen({
    super.key,
    required this.stats,
    required this.isDark,
    required this.emojiGrid,
    required this.countdown,
    this.highlightGuess,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? Colors.white : Colors.black;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      minChildSize:     0.5,
      maxChildSize:     0.92,
      builder: (_, controller) {
        return Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: ListView(
            controller: controller,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Title
              Text(
                'STATISTICS',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: textColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 20),

              // Stat badges row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  StreakBadge(value: stats.totalGames,    label: 'Played'),
                  StreakBadge(value: stats.winRate.round(), label: 'Win %'),
                  StreakBadge(
                    value: stats.currentStreak,
                    label: 'Current\nStreak 🔥',
                  ),
                  StreakBadge(
                    value: stats.bestStreak,
                    label: 'Best\nStreak',
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Distribution
              Text(
                'GUESS DISTRIBUTION',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: textColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 12),
              StatsBarChart(
                stats:          stats,
                isDark:         isDark,
                highlightGuess: highlightGuess,
              ),
              const SizedBox(height: 24),

              // Countdown
              if (countdown.isNotEmpty) ...[
                Text(
                  'NEXT WORD',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.6),
                    fontSize: 12,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  countdown,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Share button
              if (emojiGrid.isNotEmpty) ...[
                const Divider(),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.correct,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: const Icon(Icons.share),
                    label: const Text(
                      'SHARE',
                      style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 2),
                    ),
                    onPressed: () => _onShare(context),
                  ),
                ),
              ],
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Future<void> _onShare(BuildContext context) async {
    FirebaseService.logShareTapped();
    await FlutterClipboard.copy(emojiGrid);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppStrings.shareSuccess, textAlign: TextAlign.center),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }
}
