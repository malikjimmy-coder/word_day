import 'dart:convert';

enum TileState { empty, filled, correct, present, absent }

enum GameStatus { idle, playing, won, lost }

class TileData {
  final String letter;
  final TileState state;

  const TileData({this.letter = '', this.state = TileState.empty});

  TileData copyWith({String? letter, TileState? state}) =>
      TileData(letter: letter ?? this.letter, state: state ?? this.state);
}

class GameState {
  final List<List<TileData>> board;   // 6 rows × 5 tiles
  final Map<String, TileState> keyStates; // keyboard key colours
  final int currentRow;
  final int currentCol;
  final GameStatus status;
  final String targetWord;
  final String currentInput;          // letters typed in current row (not yet submitted)
  final bool hardMode;

  const GameState({
    required this.board,
    required this.keyStates,
    required this.currentRow,
    required this.currentCol,
    required this.status,
    required this.targetWord,
    required this.currentInput,
    required this.hardMode,
  });

  factory GameState.initial({required String targetWord, required bool hardMode}) {
    return GameState(
      board: List.generate(
        6,
        (_) => List.generate(5, (_) => const TileData()),
      ),
      keyStates: {},
      currentRow: 0,
      currentCol: 0,
      status: GameStatus.playing,
      targetWord: targetWord,
      currentInput: '',
      hardMode: hardMode,
    );
  }

  GameState copyWith({
    List<List<TileData>>? board,
    Map<String, TileState>? keyStates,
    int? currentRow,
    int? currentCol,
    GameStatus? status,
    String? targetWord,
    String? currentInput,
    bool? hardMode,
  }) {
    return GameState(
      board:        board        ?? this.board,
      keyStates:    keyStates    ?? this.keyStates,
      currentRow:   currentRow   ?? this.currentRow,
      currentCol:   currentCol   ?? this.currentCol,
      status:       status       ?? this.status,
      targetWord:   targetWord   ?? this.targetWord,
      currentInput: currentInput ?? this.currentInput,
      hardMode:     hardMode     ?? this.hardMode,
    );
  }

  /// Serialise to JSON for local persistence.
  Map<String, dynamic> toJson() {
    return {
      'board': board.map((row) => row.map((t) => {
        'letter': t.letter,
        'state': t.state.index,
      }).toList()).toList(),
      'keyStates': keyStates.map((k, v) => MapEntry(k, v.index)),
      'currentRow': currentRow,
      'currentCol': currentCol,
      'status': status.index,
      'targetWord': targetWord,
      'currentInput': currentInput,
      'hardMode': hardMode,
    };
  }

  factory GameState.fromJson(Map<String, dynamic> json) {
    final rawBoard = json['board'] as List;
    final board = rawBoard.map((row) {
      return (row as List).map((t) {
        return TileData(
          letter: t['letter'] as String,
          state:  TileState.values[t['state'] as int],
        );
      }).toList();
    }).toList();

    final rawKeys = json['keyStates'] as Map<String, dynamic>;
    final keyStates = rawKeys.map((k, v) => MapEntry(k, TileState.values[v as int]));

    return GameState(
      board:        board,
      keyStates:    keyStates,
      currentRow:   json['currentRow'] as int,
      currentCol:   json['currentCol'] as int,
      status:       GameStatus.values[json['status'] as int],
      targetWord:   json['targetWord'] as String,
      currentInput: json['currentInput'] as String,
      hardMode:     json['hardMode'] as bool,
    );
  }

  String toJsonString() => jsonEncode(toJson());

  factory GameState.fromJsonString(String s) =>
      GameState.fromJson(jsonDecode(s) as Map<String, dynamic>);
}
