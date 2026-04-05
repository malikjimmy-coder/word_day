import 'package:flutter/foundation.dart';
import '../core/constants.dart';
import '../data/firebase_service.dart';
import '../data/haptics_service.dart';
import '../data/stats_service.dart';
import '../data/word_service.dart';
import '../models/game_state.dart';
import '../models/user_stats.dart';

enum SubmitResult { ok, won, lost, notEnoughLetters, notAWord, hardModeViolation }

class GameProvider extends ChangeNotifier {
  GameState _state = GameState.initial(targetWord: '', hardMode: false);
  UserStats _stats = const UserStats();
  bool      _isDark       = false;
  bool      _isHardMode   = false;
  bool      _isShaking    = false;
  bool      _hintUsedToday = false;
  bool      _initialized  = false;

  GameState get state         => _state;
  UserStats get stats         => _stats;
  bool      get isDark        => _isDark;
  bool      get isHardMode    => _isHardMode;
  bool      get isShaking     => _isShaking;
  bool      get hintUsedToday => _hintUsedToday;
  bool      get initialized   => _initialized;

  // ─── Initialisation ───────────────────────────────────────────────────────

  Future<void> init() async {
    // Load settings
    _isDark     = await StatsService.loadDarkMode();
    _isHardMode = await StatsService.loadHardMode();

    // Load stats
    _stats = await StatsService.loadStats();

    // Load or start today's game
    final today      = WordService.todayIso();
    final todayWord  = await WordService.getTodaysWord();
    final savedState = await StatsService.loadGameState();

    if (savedState != null && savedState.targetWord == todayWord) {
      // Resume today's game
      _state = savedState.copyWith(hardMode: _isHardMode);
    } else {
      // New day — start fresh
      _state = GameState.initial(targetWord: todayWord, hardMode: _isHardMode);
      await StatsService.clearGameState();
    }

    _hintUsedToday = await StatsService.hintUsedToday(today);
    _initialized   = true;
    notifyListeners();
  }

  // ─── Letter input ─────────────────────────────────────────────────────────

  void addLetter(String letter) {
    if (_state.status != GameStatus.playing) return;
    if (_state.currentInput.length >= AppSizes.wordLength) return;

    HapticsService.tap();
    final newInput = _state.currentInput + letter.toLowerCase();
    final col      = newInput.length - 1;
    final newBoard = _cloneBoard();
    newBoard[_state.currentRow][col] = TileData(
      letter: letter.toUpperCase(),
      state:  TileState.filled,
    );
    _state = _state.copyWith(
      currentInput: newInput,
      currentCol:   col + 1,
      board:        newBoard,
    );
    _save();
    notifyListeners();
  }

  void deleteLetter() {
    if (_state.status != GameStatus.playing) return;
    if (_state.currentInput.isEmpty) return;

    final newInput = _state.currentInput.substring(0, _state.currentInput.length - 1);
    final col      = newInput.length;
    final newBoard = _cloneBoard();
    newBoard[_state.currentRow][col] = const TileData();
    _state = _state.copyWith(
      currentInput: newInput,
      currentCol:   col,
      board:        newBoard,
    );
    _save();
    notifyListeners();
  }

  // ─── Submit guess ─────────────────────────────────────────────────────────

  Future<SubmitResult> submitGuess() async {
    final input = _state.currentInput;

    if (input.length < AppSizes.wordLength) {
      HapticsService.error();
      return SubmitResult.notEnoughLetters;
    }

    final valid = await WordService.isValidWord(input);
    if (!valid) {
      HapticsService.error();
      return SubmitResult.notAWord;
    }

    if (_state.hardMode) {
      final violation = _checkHardModeViolation(input);
      if (violation != null) {
        HapticsService.warning();
        return SubmitResult.hardModeViolation;
      }
    }

    final evaluated = _evaluate(input);
    final newBoard   = _cloneBoard();
    newBoard[_state.currentRow] = evaluated;

    // Update key states (only upgrade: empty < absent < present < correct)
    final newKeys = Map<String, TileState>.from(_state.keyStates);
    for (final tile in evaluated) {
      final key = tile.letter.toLowerCase();
      final cur = newKeys[key];
      if (cur == null || _stateRank(tile.state) > _stateRank(cur)) {
        newKeys[key] = tile.state;
      }
    }

    final won  = evaluated.every((t) => t.state == TileState.correct);
    final lost = !won && _state.currentRow + 1 >= AppSizes.maxRows;
    final newStatus = won
        ? GameStatus.won
        : lost
            ? GameStatus.lost
            : GameStatus.playing;

    if (won) {
      HapticsService.celebration();
    } else if (lost) {
      HapticsService.error();
    } else {
      HapticsService.success();
    }

    _state = _state.copyWith(
      board:        newBoard,
      keyStates:    newKeys,
      currentRow:   _state.currentRow + 1,
      currentCol:   0,
      status:       newStatus,
      currentInput: '',
    );
    _save();
    notifyListeners();

    if (won || lost) {
      final today      = WordService.todayIso();
      final guessCount = _state.currentRow; // already incremented
      _stats = await StatsService.recordResult(
        won:        won,
        guessCount: guessCount,
        todayIso:   today,
      );
      notifyListeners();

      // Fire-and-forget cloud sync
      unawaited(FirebaseService.syncStats(_stats));
      if (won) {
        FirebaseService.logPuzzleCompleted(guessCount: guessCount);
      } else {
        FirebaseService.logPuzzleFailed();
      }
    }

    return won ? SubmitResult.won : lost ? SubmitResult.lost : SubmitResult.ok;
  }

  List<TileData> _evaluate(String guess) {
    final target = _state.targetWord.toLowerCase();
    final result = List<TileData>.filled(
      AppSizes.wordLength,
      const TileData(),
    );
    final targetChars = target.split('');
    final used = List<bool>.filled(AppSizes.wordLength, false);

    // First pass: correct positions
    for (int i = 0; i < AppSizes.wordLength; i++) {
      if (guess[i] == targetChars[i]) {
        result[i] = TileData(letter: guess[i].toUpperCase(), state: TileState.correct);
        used[i] = true;
      }
    }

    // Second pass: present / absent
    for (int i = 0; i < AppSizes.wordLength; i++) {
      if (result[i].state == TileState.correct) continue;
      bool found = false;
      for (int j = 0; j < AppSizes.wordLength; j++) {
        if (!used[j] && guess[i] == targetChars[j]) {
          result[i] = TileData(letter: guess[i].toUpperCase(), state: TileState.present);
          used[j] = true;
          found = true;
          break;
        }
      }
      if (!found) {
        result[i] = TileData(letter: guess[i].toUpperCase(), state: TileState.absent);
      }
    }
    return result;
  }

  String? _checkHardModeViolation(String guess) {
    // Collect revealed constraints from previous rows
    for (int r = 0; r < _state.currentRow; r++) {
      final row = _state.board[r];
      for (int c = 0; c < AppSizes.wordLength; c++) {
        final tile = row[c];
        if (tile.state == TileState.correct) {
          if (guess[c] != tile.letter.toLowerCase()) {
            return 'Position ${c + 1} must be ${tile.letter.toUpperCase()}';
          }
        } else if (tile.state == TileState.present) {
          if (!guess.contains(tile.letter.toLowerCase())) {
            return 'Guess must contain ${tile.letter.toUpperCase()}';
          }
        }
      }
    }
    return null;
  }

  int _stateRank(TileState s) {
    switch (s) {
      case TileState.empty:   return 0;
      case TileState.filled:  return 0;
      case TileState.absent:  return 1;
      case TileState.present: return 2;
      case TileState.correct: return 3;
    }
  }

  // ─── Hint ─────────────────────────────────────────────────────────────────

  Future<void> useHint() async {
    if (_hintUsedToday) return;
    if (_state.status != GameStatus.playing) return;

    final target = _state.targetWord;
    // Find a position not yet revealed as correct in any row
    final revealedPositions = <int>{};
    for (int r = 0; r < _state.currentRow; r++) {
      for (int c = 0; c < AppSizes.wordLength; c++) {
        if (_state.board[r][c].state == TileState.correct) {
          revealedPositions.add(c);
        }
      }
    }
    final unrevealed = List.generate(AppSizes.wordLength, (i) => i)
        .where((i) => !revealedPositions.contains(i))
        .toList();
    if (unrevealed.isEmpty) return;

    final pos    = unrevealed.first;
    final letter = target[pos].toUpperCase();

    // Flash the correct letter in the current input row
    final newBoard = _cloneBoard();
    newBoard[_state.currentRow][pos] = TileData(
      letter: letter,
      state:  TileState.correct,
    );

    _hintUsedToday = true;
    await StatsService.markHintUsed(WordService.todayIso());
    _state = _state.copyWith(board: newBoard);
    notifyListeners();
  }

  // ─── Shake ────────────────────────────────────────────────────────────────

  void triggerShake() {
    _isShaking = true;
    notifyListeners();
    Future.delayed(const Duration(milliseconds: 500), () {
      _isShaking = false;
      notifyListeners();
    });
  }

  // ─── Settings ─────────────────────────────────────────────────────────────

  void setDarkMode(bool value) {
    _isDark = value;
    StatsService.saveDarkMode(value);
    notifyListeners();
  }

  void setHardMode(bool value) {
    _isHardMode = value;
    _state = _state.copyWith(hardMode: value);
    StatsService.saveHardMode(value);
    notifyListeners();
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────

  List<List<TileData>> _cloneBoard() => _state.board
      .map((row) => List<TileData>.from(row))
      .toList();

  void _save() => unawaited(StatsService.saveGameState(_state));
}

/// Discard the future (fire-and-forget) without linter warnings.
void unawaited(Future<void> future) {}
