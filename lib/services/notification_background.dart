import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vovofacil/data/prefs_repository.dart';
import 'package:vovofacil/logic/doses.dart';

/// Runs when the user taps TOMEI and the app UI is not open.
///
/// Must stay a top-level function annotated for the Dart compiler.
@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse response) {
  if (response.actionId != tookActionId) return;
  final payload = response.payload;
  if (payload == null || payload.isEmpty) return;
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  _persistTaken(payload);
}

Future<void> _persistTaken(String payload) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final repository = PrefsRepository(prefs);
    final current = await repository.load();
    final next = applyTakenPayload(current, payload, DateTime.now());
    if (next == null || next.takenDoses.length == current.takenDoses.length) {
      return;
    }
    await repository.save(next);
  } catch (_) {}
}
