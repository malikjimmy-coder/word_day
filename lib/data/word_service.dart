import 'dart:convert';
import 'package:flutter/services.dart';
import '../core/constants.dart';

class WordService {
  static List<String>? _wordList;
  static Set<String>? _validGuesses;

  /// Returns today's target word (UTC-based day index mod 365).
  static Future<String> getTodaysWord() async {
    final words = await _loadWordList();
    final dayIndex = _daysSinceEpoch();
    return words[dayIndex % words.length].toLowerCase();
  }

  /// Returns true if [word] is a valid 5-letter guess.
  static Future<bool> isValidWord(String word) async {
    final guesses = await _loadValidGuesses();
    final words   = await _loadWordList();
    final w = word.toLowerCase();
    print("Word is $w");
    return guesses.contains(w) || words.contains(w);
  }

  static Future<List<String>> _loadWordList() async {
    if (_wordList != null) return _wordList!;
    final json = await rootBundle.loadString('assets/data/words.json');
    _wordList = (jsonDecode(json) as List).cast<String>();
    return _wordList!;
  }

  static Future<Set<String>> _loadValidGuesses() async {
    if (_validGuesses != null) return _validGuesses!;
    final json = await rootBundle.loadString('assets/data/valid_guesses.json');
    _validGuesses = Set<String>.from(
      (jsonDecode(json) as List).cast<String>().map((w) => w.toLowerCase()),
    );
    return _validGuesses!;
  }

  /// Days elapsed since the epoch date (UTC).
  static int _daysSinceEpoch() {
    final now = DateTime.now().toUtc();
    final today = DateTime.utc(now.year, now.month, now.day);
    return today.difference(kEpoch).inDays.abs();
  }

  /// ISO date string for today (UTC) — used to detect same-day replays.
  static String todayIso() {
    final now = DateTime.now().toUtc();
    return '${now.year.toString().padLeft(4, '0')}-'
           '${now.month.toString().padLeft(2, '0')}-'
           '${now.day.toString().padLeft(2, '0')}';
  }
}
