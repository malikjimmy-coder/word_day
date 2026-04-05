import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../models/game_state.dart';

class LetterTile extends StatefulWidget {
  final TileData data;
  final bool isDark;
  final bool animate;        // trigger flip animation
  final int animationDelay;  // ms before flip starts

  const LetterTile({
    super.key,
    required this.data,
    required this.isDark,
    this.animate = false,
    this.animationDelay = 0,
  });

  @override
  State<LetterTile> createState() => _LetterTileState();
}

class _LetterTileState extends State<LetterTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _flipAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _flipAnim = Tween<double>(begin: 0, end: math.pi / 2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
    if (widget.animate) _startFlip();
  }

  @override
  void didUpdateWidget(covariant LetterTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !oldWidget.animate) _startFlip();
  }

  void _startFlip() {
    Future.delayed(Duration(milliseconds: widget.animationDelay), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _bgColor() {
    switch (widget.data.state) {
      case TileState.correct: return AppColors.correct;
      case TileState.present: return AppColors.present;
      case TileState.absent:  return AppColors.absent;
      case TileState.filled:
        return widget.isDark ? Colors.transparent : Colors.transparent;
      case TileState.empty:
        return widget.isDark ? Colors.transparent : Colors.transparent;
    }
  }

  Color _borderColor() {
    switch (widget.data.state) {
      case TileState.correct:
      case TileState.present:
      case TileState.absent:
        return Colors.transparent;
      case TileState.filled:
        return widget.isDark ? AppColors.textDark : Colors.grey.shade500;
      case TileState.empty:
        return widget.isDark ? AppColors.headerBorderDark : AppColors.emptyLight;
    }
  }

  Color _textColor() {
    switch (widget.data.state) {
      case TileState.correct:
      case TileState.present:
      case TileState.absent:
        return Colors.white;
      default:
        return widget.isDark ? AppColors.textDark : AppColors.textLight;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _flipAnim,
      builder: (_, child) {
        // Front half: letter visible, not yet coloured
        // Back half: letter visible, coloured
        final angle = _flipAnim.value;
        final isFront = angle <= math.pi / 4;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateX(angle),
          child: _buildFace(isFront),
        );
      },
    );
  }

  Widget _buildFace(bool isFront) {
    final bg     = isFront ? _bgColorFront() : _bgColor();
    final border = isFront ? _borderColorFront() : Colors.transparent;
    final text   = isFront ? _textColorFront() : _textColor();

    return Container(
      width:  AppSizes.tileSize,
      height: AppSizes.tileSize,
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: border, width: AppSizes.tileBorder),
      ),
      alignment: Alignment.center,
      child: Text(
        widget.data.letter.toUpperCase(),
        style: TextStyle(
          color: text,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Color _bgColorFront() => Colors.transparent;
  Color _borderColorFront() => _borderColor();
  Color _textColorFront() => _textColor();
}

// ─── Bounce tile overlay used on win ───────────────────────────────────────

class BounceTile extends StatefulWidget {
  final Widget child;
  final int delayMs;

  const BounceTile({super.key, required this.child, this.delayMs = 0});

  @override
  State<BounceTile> createState() => _BounceTileState();
}

class _BounceTileState extends State<BounceTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _anim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -12), weight: 40),
      TweenSequenceItem(tween: Tween(begin: -12, end: 0),  weight: 60),
    ]).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    Future.delayed(Duration(milliseconds: widget.delayMs), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, child) => Transform.translate(
        offset: Offset(0, _anim.value),
        child: child,
      ),
      child: widget.child,
    );
  }
}
