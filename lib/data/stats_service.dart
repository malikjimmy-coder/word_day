import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_stats.dart';
import '../models/game_state.dart';

class StatsService {
  static const _kStats      = 'user_stats';
  static const _kGameState  = 'game_state';
  static const _kDarkMode   = 'dark_mode';
  static const _kHardMode   = 'hard_mode';
  static const _kLastPlayed = 'last_played_date';
  static const _kHintUsed   = 'hint_used_date';

  // ─── Stats ────────────────────────────────────────────────────────────────

  static Future<UserStats> loadStats() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kStats);
    if (raw == null) return const UserStats();
    try {
      return UserStats.fromJsonString(raw);
    } catch (_) {
      return const UserStats();
    }
  }

  static Future<void> saveStats(UserStats stats) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kStats, stats.toJsonString());
  }

  /// Record game result and return updated stats.
  static Future<UserStats> recordResult({
    required bool won,
    required int guessCount,   // 1-6
    required String todayIso,
  }) async {
    final stats = await loadStats();
    final wasYesterdayStreak = _wasYesterday(stats.lastPlayedDate, todayIso);

    final newStreak = won
        ? (wasYesterdayStreak ? stats.currentStreak + 1 : 1)
        : 0;

    final newDist = Map<int, int>.from(stats.guessDistribution);
    if (won) newDist[guessCount] = (newDist[guessCount] ?? 0) + 1;

    final updated = stats.copyWith(
      totalGames:        stats.totalGames + 1,
      wins:              stats.wins + (won ? 1 : 0),
      currentStreak:     newStreak,
      bestStreak:        newStreak > stats.bestStreak ? newStreak : stats.bestStreak,
      lastPlayedDate:    todayIso,
      guessDistribution: newDist,
    );
    await saveStats(updated);
    return updated;
  }

  static bool _wasYesterday(String lastPlayed, String todayIso) {
    if (lastPlayed.isEmpty) return false;
    try {
      final last  = DateTime.parse(lastPlayed);
      final today = DateTime.parse(todayIso);
      return today.difference(last).inDays == 1;
    } catch (_) {
      return false;
    }
  }

  // ─── Game State ───────────────────────────────────────────────────────────

  static Future<GameState?> loadGameState() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kGameState);
    if (raw == null) return null;
    try {
      return GameState.fromJsonString(raw);
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveGameState(GameState state) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kGameState, state.toJsonString());
  }

  static Future<void> clearGameState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kGameState);
  }

  // ─── Last played date ─────────────────────────────────────────────────────

  static Future<String?> loadLastPlayedDate() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kLastPlayed);
  }

  static Future<void> saveLastPlayedDate(String date) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLastPlayed, date);
  }

  // ─── Hint ─────────────────────────────────────────────────────────────────

  static Future<bool> hintUsedToday(String todayIso) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kHintUsed) == todayIso;
  }

  static Future<void> markHintUsed(String todayIso) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kHintUsed, todayIso);
  }

  // ─── Settings ─────────────────────────────────────────────────────────────

  static Future<bool> loadDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kDarkMode) ?? false;
  }

  static Future<void> saveDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kDarkMode, value);
  }

  static Future<bool> loadHardMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kHardMode) ?? false;
  }

  static Future<void> saveHardMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kHardMode, value);
  }
}
