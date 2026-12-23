import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';

class StorageService {
  Future<SharedPreferences> get _prefs async => SharedPreferences.getInstance();

  Future<Map<String, dynamic>?> loadState() async {
    try {
      final prefs = await _prefs;
      final raw = prefs.getString(AppConstants.storageKey);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> saveState(Map<String, dynamic> state) async {
    try {
      final prefs = await _prefs;
      return await prefs.setString(AppConstants.storageKey, jsonEncode(state));
    } catch (_) {
      return false;
    }
  }

  Future<bool> clear() async {
    try {
      final prefs = await _prefs;
      return await prefs.remove(AppConstants.storageKey);
    } catch (_) {
      return false;
    }
  }
}
