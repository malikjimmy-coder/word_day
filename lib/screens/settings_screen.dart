import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../data/firebase_service.dart';
import '../providers/game_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _version = '';

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) setState(() => _version = info.version);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, gp, _) {
        final gameStarted = gp.state.currentRow > 0;
        return Scaffold(
          appBar: AppBar(title: const Text('Settings')),
          body: ListView(
            children: [
              const _SectionHeader('APPEARANCE'),
              SwitchListTile(
                title: const Text('Dark Mode'),
                subtitle: const Text('Use dark color scheme'),
                value: gp.isDark,
                onChanged: (v) => gp.setDarkMode(v),
              ),
              const Divider(),
              const _SectionHeader('GAMEPLAY'),
              SwitchListTile(
                title: const Text('Hard Mode'),
                subtitle: Text(
                  gameStarted
                      ? 'Cannot change after starting today\'s puzzle'
                      : 'Revealed hints must be used in subsequent guesses',
                ),
                value: gp.isHardMode,
                onChanged: gameStarted
                    ? null
                    : (v) {
                        gp.setHardMode(v);
                        FirebaseService.logHardModeEnabled(enabled: v);
                      },
              ),
              const Divider(),
              const _SectionHeader('ABOUT'),
              ListTile(
                title: const Text(AppStrings.appName),
                subtitle: Text('Version $_version'),
                trailing: const Icon(Icons.info_outline),
              ),
              ListTile(
                title: const Text('How to Play'),
                trailing: const Icon(Icons.help_outline),
                onTap: () => _showHowToPlay(context),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showHowToPlay(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('How to Play'),
        content: const SingleChildScrollView(
          child: Text(
            'Guess the WORDLE in 6 tries.\n\n'
            '• Each guess must be a valid 5-letter word.\n'
            '• The color of the tiles will change to show how close your guess was.\n\n'
            '🟩 Green — correct letter, correct position.\n'
            '🟨 Yellow — correct letter, wrong position.\n'
            '⬛ Gray — letter not in the word.\n\n'
            'A new word is available every day at midnight (UTC).',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 2,
          color: isDark ? Colors.white54 : Colors.black45,
        ),
      ),
    );
  }
}
