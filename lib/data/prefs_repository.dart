import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:vovofacil/data/app_repository.dart';
import 'package:vovofacil/models/app_state.dart';

class PrefsRepository implements AppRepository {
  PrefsRepository(this._prefs);

  static const String storageKey = 'app_state_v1';

  final SharedPreferences _prefs;

  @override
  Future<AppStateData> load() async {
    final raw = _prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return AppStateData.initial();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return AppStateData.initial();
      return AppStateData.fromJson(Map<String, dynamic>.from(decoded));
    } catch (_) {
      return AppStateData.initial();
    }
  }

  @override
  Future<void> save(AppStateData state) async {
    await _prefs.setString(storageKey, jsonEncode(state.toJson()));
  }
}
