import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../models/game_state.dart';
import 'tile.dart';

class GameBoard extends StatefulWidget {
  final GameState state;
  final bool isDark;
  final bool shakingRow;     // whether the current row should shake
  final int? winRow;         // row index to bounce when won

  const GameBoard({
    super.key,
    required this.state,
    required this.isDark,
    this.shakingRow = false,
    this.winRow,
  });

  @override
  State<GameBoard> createState() => _GameBoardState();
}

class _GameBoardState extends State<GameBoard>
    with SingleTickerProviderStateMixin {
  late AnimationController _shakeCtrl;
  late Animation<double>   _shakeAnim;

  @override
  void initState() {
    super.initState();
    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0,   end: -8),  weight: 15),
      TweenSequenceItem(tween: Tween(begin: -8,  end: 8),   weight: 30),
      TweenSequenceItem(tween: Tween(begin: 8,   end: -8),  weight: 30),
      TweenSequenceItem(tween: Tween(begin: -8,  end: 0),   weight: 25),
    ]).animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.easeInOut));
  }

  @override
  void didUpdateWidget(covariant GameBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shakingRow && !oldWidget.shakingRow) {
      _shakeCtrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _shakeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(AppSizes.maxRows, (row) => _buildRow(row)),
    );
  }

  Widget _buildRow(int row) {
    final isCurrentRow = row == widget.state.currentRow &&
        widget.state.status == GameStatus.playing;
    final isWinRow     = row == widget.winRow;
    final rowData      = widget.state.board[row];

    // Determine if tiles in this row have been submitted (filled with state)
    final submitted = rowData.any(
      (t) => t.state == TileState.correct ||
             t.state == TileState.present  ||
             t.state == TileState.absent,
    );

    Widget rowWidget = Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.tileSpacing / 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(AppSizes.wordLength, (col) {
          final tile = rowData[col];

          // Use bounce wrapper on winning row
          Widget tileWidget = LetterTile(
            data: tile,
            isDark: widget.isDark,
            animate: submitted,
            animationDelay: col * 100,
          );
          if (isWinRow && submitted) {
            tileWidget = BounceTile(delayMs: col * 80, child: tileWidget);
          }
          return Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.tileSpacing / 2,
            ),
            child: tileWidget,
          );
        }),
      ),
    );

    // Shake invalid row
    if (isCurrentRow) {
      rowWidget = AnimatedBuilder(
        animation: _shakeAnim,
        builder: (_, child) => Transform.translate(
          offset: Offset(_shakeAnim.value, 0),
          child: child,
        ),
        child: rowWidget,
      );
    }

    return rowWidget;
  }
}
