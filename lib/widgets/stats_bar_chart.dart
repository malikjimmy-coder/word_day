import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../models/user_stats.dart';

class StatsBarChart extends StatelessWidget {
  final UserStats stats;
  final int? highlightGuess; // which bar to highlight (last game's guess count)
  final bool isDark;

  const StatsBarChart({
    super.key,
    required this.stats,
    required this.isDark,
    this.highlightGuess,
  });

  @override
  Widget build(BuildContext context) {
    final dist = stats.guessDistribution;
    final maxVal = dist.values.fold(0, (a, b) => a > b ? a : b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(6, (i) {
        final guess = i + 1;
        final count = dist[guess] ?? 0;
        final isHighlight = guess == highlightGuess;
        final frac = maxVal == 0 ? 0.0 : count / maxVal;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: [
              SizedBox(
                width: 16,
                child: Text(
                  '$guess',
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final barWidth = (constraints.maxWidth * frac).clamp(24.0, constraints.maxWidth);
                    return Align(
                      alignment: Alignment.centerLeft,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 600),
                        width: barWidth,
                        height: 24,
                        decoration: BoxDecoration(
                          color: isHighlight ? AppColors.correct : AppColors.absent,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text(
                          '$count',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
