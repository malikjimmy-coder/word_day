import 'dart:convert';

class UserStats {
  final int totalGames;
  final int wins;
  final int currentStreak;
  final int bestStreak;
  final String lastPlayedDate; // ISO date string yyyy-MM-dd
  final Map<int, int> guessDistribution; // key 1-6

  const UserStats({
    this.totalGames = 0,
    this.wins = 0,
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.lastPlayedDate = '',
    this.guessDistribution = const {1: 0, 2: 0, 3: 0, 4: 0, 5: 0, 6: 0},
  });

  double get winRate =>
      totalGames == 0 ? 0.0 : (wins / totalGames) * 100;

  UserStats copyWith({
    int? totalGames,
    int? wins,
    int? currentStreak,
    int? bestStreak,
    String? lastPlayedDate,
    Map<int, int>? guessDistribution,
  }) {
    return UserStats(
      totalGames:        totalGames        ?? this.totalGames,
      wins:              wins              ?? this.wins,
      currentStreak:     currentStreak     ?? this.currentStreak,
      bestStreak:        bestStreak        ?? this.bestStreak,
      lastPlayedDate:    lastPlayedDate    ?? this.lastPlayedDate,
      guessDistribution: guessDistribution ?? this.guessDistribution,
    );
  }

  Map<String, dynamic> toJson() => {
    'totalGames':        totalGames,
    'wins':              wins,
    'currentStreak':     currentStreak,
    'bestStreak':        bestStreak,
    'lastPlayedDate':    lastPlayedDate,
    'guessDistribution': guessDistribution.map((k, v) => MapEntry(k.toString(), v)),
  };

  factory UserStats.fromJson(Map<String, dynamic> json) {
    final rawDist = (json['guessDistribution'] as Map<String, dynamic>?) ?? {};
    final dist = <int, int>{1: 0, 2: 0, 3: 0, 4: 0, 5: 0, 6: 0};
    rawDist.forEach((k, v) {
      final key = int.tryParse(k);
      if (key != null) dist[key] = (v as int?) ?? 0;
    });
    return UserStats(
      totalGames:        (json['totalGames'] as int?) ?? 0,
      wins:              (json['wins'] as int?) ?? 0,
      currentStreak:     (json['currentStreak'] as int?) ?? 0,
      bestStreak:        (json['bestStreak'] as int?) ?? 0,
      lastPlayedDate:    (json['lastPlayedDate'] as String?) ?? '',
      guessDistribution: dist,
    );
  }

  String toJsonString() => jsonEncode(toJson());

  factory UserStats.fromJsonString(String s) =>
      UserStats.fromJson(jsonDecode(s) as Map<String, dynamic>);
}
