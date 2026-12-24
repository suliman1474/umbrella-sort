import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'player_save.dart';

class SaveStore {
  static const key = 'umbrella_sort_save_v1';

  Future<SaveLoadResult> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) {
      return SaveLoadResult.fresh(PlayerSave());
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return SaveLoadResult.unreadable();
      }
      final save = PlayerSave.fromJson(Map<String, Object?>.from(decoded));
      return SaveLoadResult.ok(save);
    } catch (_) {
      return SaveLoadResult.unreadable();
    }
  }

  Future<bool> write(PlayerSave save) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(save.toJson());
      return await prefs.setString(key, encoded);
    } catch (_) {
      return false;
    }
  }

  Future<void> wipe() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }
}

class SaveLoadResult {
  SaveLoadResult._(this.save, this.status);

  factory SaveLoadResult.ok(PlayerSave save) => SaveLoadResult._(save, SaveLoadStatus.ok);
  factory SaveLoadResult.fresh(PlayerSave save) =>
      SaveLoadResult._(save, SaveLoadStatus.fresh);
  factory SaveLoadResult.unreadable() =>
      SaveLoadResult._(null, SaveLoadStatus.unreadable);

  final PlayerSave? save;
  final SaveLoadStatus status;
}

enum SaveLoadStatus { ok, fresh, unreadable }
