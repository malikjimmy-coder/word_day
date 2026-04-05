import 'dart:async';
import 'dart:io' show Platform;
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../data/firebase_service.dart';
import '../models/game_state.dart';
import '../providers/game_provider.dart';
import '../widgets/game_board.dart';
import '../widgets/keyboard.dart';
import 'settings_screen.dart';
import 'stats_screen.dart';

// TODO: Replace test IDs with real AdMob IDs before publishing.
// Android test IDs
const _kBannerAdUnitAndroid       = 'ca-app-pub-3940256099942544/6300978111';
const _kInterstitialAdUnitAndroid = 'ca-app-pub-3940256099942544/1033173712';
const _kRewardedAdUnitAndroid     = 'ca-app-pub-3940256099942544/5224354917';
// iOS test IDs
const _kBannerAdUnitIos           = 'ca-app-pub-3940256099942544/2934735716';
const _kInterstitialAdUnitIos     = 'ca-app-pub-3940256099942544/4411468910';
const _kRewardedAdUnitIos         = 'ca-app-pub-3940256099942544/1712485313';

String get _bannerAdUnit       => Platform.isIOS ? _kBannerAdUnitIos       : _kBannerAdUnitAndroid;
String get _interstitialAdUnit => Platform.isIOS ? _kInterstitialAdUnitIos : _kInterstitialAdUnitAndroid;
String get _rewardedAdUnit     => Platform.isIOS ? _kRewardedAdUnitIos     : _kRewardedAdUnitAndroid;

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  // ─── Ads ──────────────────────────────────────────────────────────────────
  BannerAd?       _bannerAd;
  bool            _bannerLoaded = false;
  InterstitialAd? _interstitialAd;
  RewardedAd?     _rewardedAd;

  // ─── Confetti ─────────────────────────────────────────────────────────────
  late ConfettiController _confetti;

  // ─── Countdown timer ──────────────────────────────────────────────────────
  Timer? _countdownTimer;
  String _countdown = '';

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 3));
    _loadBannerAd();
    _loadInterstitialAd();
    _loadRewardedAd();
  }

  @override
  void dispose() {
    _confetti.dispose();
    _bannerAd?.dispose();
    _countdownTimer?.cancel();
    super.dispose();
  }

  // ─── Ad loading ───────────────────────────────────────────────────────────

  void _loadBannerAd() {
    _bannerAd = BannerAd(
      adUnitId: _bannerAdUnit,
      size:     AdSize.banner,
      request:  const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) => setState(() => _bannerLoaded = true),
        onAdFailedToLoad: (ad, _) { ad.dispose(); _bannerAd = null; },
      ),
    )..load();
  }

  void _loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: _interstitialAdUnit,
      request:  const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded:       (ad) => _interstitialAd = ad,
        onAdFailedToLoad: (_)  => _interstitialAd = null,
      ),
    );
  }

  void _showInterstitialAd() {
    _interstitialAd?.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _interstitialAd = null;
        _loadInterstitialAd(); // pre-load next
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        _interstitialAd = null;
        _loadInterstitialAd();
      },
    );
    _interstitialAd?.show();
  }

  void _loadRewardedAd() {
    RewardedAd.load(
      adUnitId: _rewardedAdUnit,
      request:  const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded:       (ad) => _rewardedAd = ad,
        onAdFailedToLoad: (_)  => _rewardedAd = null,
      ),
    );
  }

  void _showRewardedAd(VoidCallback onEarned) {
    if (_rewardedAd == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ad not ready, try again shortly')),
      );
      return;
    }
    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _rewardedAd = null;
        _loadRewardedAd();
      },
    );
    _rewardedAd!.show(
      onUserEarnedReward: (_, __) => onEarned(),
    );
  }

  // ─── Game actions ─────────────────────────────────────────────────────────

  void _onKey(String key) {
    final gp = context.read<GameProvider>();
    if (gp.state.status != GameStatus.playing) return;

    if (key == '⌫') {
      gp.deleteLetter();
    } else if (key == 'ENTER') {
      _submitGuess();
    } else {
      gp.addLetter(key);
    }
  }

  Future<void> _submitGuess() async {
    final gp = context.read<GameProvider>();
    final result = await gp.submitGuess();

    switch (result) {
      case SubmitResult.notEnoughLetters:
        _showToast(AppStrings.notEnough);
        gp.triggerShake();
        break;
      case SubmitResult.notAWord:
        _showToast(AppStrings.notAWord);
        gp.triggerShake();
        break;
      case SubmitResult.hardModeViolation:
        _showToast(AppStrings.hardModeViolation);
        gp.triggerShake();
        break;
      case SubmitResult.won:
        _onGameOver(won: true);
        break;
      case SubmitResult.lost:
        _onGameOver(won: false);
        break;
      case SubmitResult.ok:
        break;
    }
  }

  void _onGameOver({required bool won}) {
    if (won) {
      _confetti.play();
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) _showStatsSheet();
      });
    } else {
      _showToast(
        context.read<GameProvider>().state.targetWord.toUpperCase(),
        duration: const Duration(seconds: 3),
      );
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (mounted) _showStatsSheet();
      });
    }
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) _showInterstitialAd();
    });
    _startCountdown();
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final now = DateTime.now();
      final tomorrow = DateTime(now.year, now.month, now.day + 1);
      final diff = tomorrow.difference(now);
      setState(() {
        _countdown =
            '${diff.inHours.toString().padLeft(2, '0')}:'
            '${(diff.inMinutes % 60).toString().padLeft(2, '0')}:'
            '${(diff.inSeconds % 60).toString().padLeft(2, '0')}';
      });
    });
  }

  void _showStatsSheet() {
    final gp    = context.read<GameProvider>();
    final state = gp.state;
    final stats = gp.stats;
    final int? guessCount = state.status == GameStatus.won ? state.currentRow : null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => StatsScreen(
        stats: stats,
        highlightGuess: guessCount,
        isDark: gp.isDark,
        emojiGrid: _buildEmojiGrid(state),
        countdown: _countdown,
      ),
    );
  }

  String _buildEmojiGrid(GameState state) {
    final sb = StringBuffer('${AppStrings.appName}\n\n');
    for (int r = 0; r < state.currentRow; r++) {
      for (final tile in state.board[r]) {
        switch (tile.state) {
          case TileState.correct: sb.write('🟩'); break;
          case TileState.present: sb.write('🟨'); break;
          default:                sb.write('⬛'); break;
        }
      }
      sb.write('\n');
    }
    return sb.toString().trimRight();
  }

  void _showToast(String msg, {Duration? duration}) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        content: Text(msg, textAlign: TextAlign.center),
        duration: duration ?? const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey.shade700
            : Colors.grey.shade800,
      ));
  }

  void _onHintTapped() {
    final gp = context.read<GameProvider>();
    if (gp.hintUsedToday) {
      _showToast('Hint already used today');
      return;
    }
    _showRewardedAd(() async {
      await gp.useHint();
      FirebaseService.logHintUsed();
    });
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, gp, _) {
        final state   = gp.state;
        final isDark  = gp.isDark;
        final isOver  = state.status == GameStatus.won ||
                        state.status == GameStatus.lost;

        return Scaffold(
          appBar: AppBar(
            title: const Text(AppStrings.appName),
            actions: [
              IconButton(
                icon: const Icon(Icons.bar_chart),
                onPressed: _showStatsSheet,
                tooltip: 'Statistics',
              ),
              IconButton(
                icon: const Icon(Icons.settings),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                ),
                tooltip: 'Settings',
              ),
            ],
          ),
          body: Stack(
            children: [
              SafeArea(
                child: Column(
                  children: [
                    // Game board
                    Expanded(
                      child: Center(
                        child: GameBoard(
                          state:      state,
                          isDark:     isDark,
                          shakingRow: gp.isShaking,
                          winRow:     state.status == GameStatus.won
                                      ? state.currentRow - 1
                                      : null,
                        ),
                      ),
                    ),

                    // Already-played banner
                    if (isOver && _countdown.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Next word in $_countdown',
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark ? Colors.white70 : Colors.black54,
                          ),
                        ),
                      ),
                    ],

                    // Hint button (shown only while playing)
                    if (state.status == GameStatus.playing) ...[
                      TextButton.icon(
                        onPressed: _onHintTapped,
                        icon: const Icon(Icons.lightbulb_outline, size: 18),
                        label: Text(
                          gp.hintUsedToday ? 'Hint used' : 'Get a hint',
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.present,
                        ),
                      ),
                    ],

                    // Keyboard
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.of(context).padding.bottom + 8,
                      ),
                      child: GameKeyboard(
                        keyStates: state.keyStates,
                        isDark:    isDark,
                        onKey:     _onKey,
                      ),
                    ),

                    // Banner ad — shown only after game ends
                    if (isOver && _bannerLoaded && _bannerAd != null)
                      SizedBox(
                        height: _bannerAd!.size.height.toDouble(),
                        child:  AdWidget(ad: _bannerAd!),
                      ),
                  ],
                ),
              ),

              // Confetti overlay
              Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confetti,
                  blastDirectionality: BlastDirectionality.explosive,
                  particleDrag:  0.05,
                  emissionFrequency: 0.05,
                  numberOfParticles: 20,
                  gravity: 0.2,
                  colors: const [
                    AppColors.correct,
                    AppColors.present,
                    Colors.blue,
                    Colors.red,
                    Colors.purple,
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
