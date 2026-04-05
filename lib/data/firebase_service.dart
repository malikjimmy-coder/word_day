// Firebase integration — all writes are fire-and-forget.
// Errors are swallowed so offline/network failures never crash the app.

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../models/user_stats.dart';

class FirebaseService {
  static final _auth      = FirebaseAuth.instance;
  static final _firestore = FirebaseFirestore.instance;
  static final _analytics = FirebaseAnalytics.instance;
  static final _messaging = FirebaseMessaging.instance;

  // ─── Auth ─────────────────────────────────────────────────────────────────

  /// Sign in anonymously on first launch. Safe to call multiple times.
  static Future<void> signInAnonymously() async {
    try {
      if (_auth.currentUser == null) {
        await _auth.signInAnonymously();
      }
    } catch (_) {
      // Silently ignore — app works offline
    }
  }

  static String? get currentUid => _auth.currentUser?.uid;

  // ─── FCM Token ────────────────────────────────────────────────────────────

  static Future<void> saveFcmToken() async {
    try {
      await _messaging.requestPermission(alert: true, badge: true, sound: true);
      final token = await _messaging.getToken();
      final uid   = currentUid;
      if (token == null || uid == null) return;
      _firestore.doc('users/$uid').set(
        {'fcmToken': token},
        SetOptions(merge: true),
      );
    } catch (_) {}
  }

  // ─── Stats sync ───────────────────────────────────────────────────────────

  /// Write stats to Firestore. Fire-and-forget, never awaited by callers.
  static Future<void> syncStats(UserStats stats) async {
    try {
      final uid = currentUid;
      if (uid == null) return;
      await _firestore.doc('users/$uid/stats/data').set(
        stats.toJson(),
        SetOptions(merge: true),
      );
    } catch (_) {}
  }

  /// Load stats from Firestore (used for cross-device restore).
  static Future<UserStats?> fetchStats() async {
    try {
      final uid = currentUid;
      if (uid == null) return null;
      final doc = await _firestore.doc('users/$uid/stats/data').get();
      if (!doc.exists) return null;
      return UserStats.fromJson(doc.data()!);
    } catch (_) {
      return null;
    }
  }

  // ─── Analytics events ─────────────────────────────────────────────────────

  static void logPuzzleCompleted({required int guessCount}) {
    try {
      _analytics.logEvent(
        name: 'puzzle_completed',
        parameters: {'guess_count': guessCount},
      );
    } catch (_) {}
  }

  static void logPuzzleFailed() {
    try {
      _analytics.logEvent(name: 'puzzle_failed');
    } catch (_) {}
  }

  static void logHardModeEnabled({required bool enabled}) {
    try {
      _analytics.logEvent(
        name: 'hard_mode_enabled',
        parameters: {'enabled': enabled},
      );
    } catch (_) {}
  }

  static void logHintUsed() {
    try {
      _analytics.logEvent(name: 'hint_used');
    } catch (_) {}
  }

  static void logShareTapped() {
    try {
      _analytics.logEvent(name: 'share_tapped');
    } catch (_) {}
  }
}
