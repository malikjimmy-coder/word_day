import 'package:flutter/material.dart';

class AppColors {
  // Tile states — match Wordle exactly
  static const Color correct = Color(0xFF538D4E);   // green
  static const Color present = Color(0xFFB59F3B);   // yellow
  static const Color absent  = Color(0xFF3A3A3C);   // dark gray
  static const Color empty   = Color(0xFF121213);   // near-black border (dark)
  static const Color emptyLight = Color(0xFFD3D6DA); // border (light)

  // Keyboard
  static const Color keyDefault      = Color(0xFF818384);
  static const Color keyDefaultLight = Color(0xFFD3D6DA);

  // Backgrounds
  static const Color bgDark  = Color(0xFF121213);
  static const Color bgLight = Color(0xFFFFFFFF);

  // Surface / card
  static const Color surfaceDark  = Color(0xFF1A1A1B);
  static const Color surfaceLight = Color(0xFFF9F9F9);

  // Text
  static const Color textDark  = Color(0xFFFFFFFF);
  static const Color textLight = Color(0xFF1A1A1B);

  // App bar / header
  static const Color headerBorderDark  = Color(0xFF3A3A3C);
  static const Color headerBorderLight = Color(0xFFD3D6DA);
}

class AppSizes {
  // Tile
  static const double tileSize    = 56.0;
  static const double tileSpacing = 5.0;
  static const double tileBorder  = 2.0;

  // Keyboard
  static const double keyHeight  = 56.0;
  static const double keySpacing = 6.0;
  static const double keyRadius  = 4.0;

  // Board
  static const int maxRows    = 6;
  static const int wordLength = 5;
}

class AppStrings {
  static const String appName      = 'WordDay';
  static const String notAWord     = 'Not in word list';
  static const String notEnough    = 'Not enough letters';
  static const String hardModeViolation = 'Must use revealed hints';
  static const String alreadyPlayed = 'Come back tomorrow!';
  static const String youWin       = 'Genius!';
  static const String youLose      = 'Better luck next day!';
  static const String shareSuccess = 'Copied to clipboard!';
}

/// Epoch used to calculate today's word index (2021-06-19 = Wordle launch)
final DateTime kEpoch = DateTime.utc(2021, 6, 19);
