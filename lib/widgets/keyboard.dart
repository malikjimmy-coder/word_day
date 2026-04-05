import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../models/game_state.dart';

const _kRows = [
  ['Q','W','E','R','T','Y','U','I','O','P'],
  ['A','S','D','F','G','H','J','K','L'],
  ['ENTER','Z','X','C','V','B','N','M','⌫'],
];

class GameKeyboard extends StatelessWidget {
  final Map<String, TileState> keyStates;
  final bool isDark;
  final void Function(String key) onKey;

  const GameKeyboard({
    super.key,
    required this.keyStates,
    required this.isDark,
    required this.onKey,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: _kRows.map((row) => _buildRow(row)).toList(),
    );
  }

  Widget _buildRow(List<String> keys) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.keySpacing / 2),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: keys.map((k) => _buildKey(k)).toList(),
        ),
      ),
    );
  }

  Widget _buildKey(String label) {
    final isWide = label == 'ENTER' || label == '⌫';
    final state  = keyStates[label.toLowerCase()];
    final bg     = _bgForState(state);
    final fg     = _fgForState(state);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.keySpacing / 2),
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(AppSizes.keyRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSizes.keyRadius),
          onTap: () => onKey(label),
          child: Container(
            width:  isWide ? 60 : 36,
            height: AppSizes.keyHeight,
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                color: fg,
                fontSize: label == 'ENTER' ? 11 : 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _bgForState(TileState? state) {
    switch (state) {
      case TileState.correct: return AppColors.correct;
      case TileState.present: return AppColors.present;
      case TileState.absent:  return AppColors.absent;
      default:
        return isDark ? AppColors.keyDefault : AppColors.keyDefaultLight;
    }
  }

  Color _fgForState(TileState? state) {
    switch (state) {
      case TileState.correct:
      case TileState.present:
      case TileState.absent:
        return Colors.white;
      default:
        return isDark ? Colors.white : Colors.black;
    }
  }
}
