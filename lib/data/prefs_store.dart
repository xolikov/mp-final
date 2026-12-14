import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/ai_suggestion.dart';
import '../models/auth_models.dart';

class PrefsStore {
  PrefsStore(this._prefs);

  final SharedPreferences _prefs;

  static const _kToken = 'auth_token';
  static const _kUser = 'auth_user';
  static const _kBaseUrl = 'api_base_url';
  static const _kGeminiKey = 'gemini_api_key';
  static const _kLastDistrict = 'last_district';
  static const _kSavedAi = 'saved_ai_suggestion';

  String? get token => _prefs.getString(_kToken);
  Future<void> setToken(String? value) {
    if (value == null || value.isEmpty) {
      return _prefs.remove(_kToken);
    }
    return _prefs.setString(_kToken, value);
  }

  AppUser? get savedUser {
    final raw = _prefs.getString(_kUser);
    if (raw == null || raw.isEmpty) return null;
    try {
      return AppUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> setSavedUser(AppUser? user) {
    if (user == null) {
      return _prefs.remove(_kUser);
    }
    return _prefs.setString(_kUser, jsonEncode(user.toJson()));
  }

  Future<void> clearAuth() async {
    await _prefs.remove(_kToken);
    await _prefs.remove(_kUser);
  }

  String? get baseUrl => _prefs.getString(_kBaseUrl);
  Future<void> setBaseUrl(String? url) {
    if (url == null || url.trim().isEmpty) {
      return _prefs.remove(_kBaseUrl);
    }
    return _prefs.setString(_kBaseUrl, url.trim());
  }

  String? get geminiApiKey => _prefs.getString(_kGeminiKey);
  Future<void> setGeminiApiKey(String? key) {
    if (key == null || key.trim().isEmpty) {
      return _prefs.remove(_kGeminiKey);
    }
    return _prefs.setString(_kGeminiKey, key.trim());
  }

  String? get lastDistrict => _prefs.getString(_kLastDistrict);
  Future<void> setLastDistrict(String? district) {
    if (district == null || district.isEmpty) {
      return _prefs.remove(_kLastDistrict);
    }
    return _prefs.setString(_kLastDistrict, district);
  }

  AiSuggestion? get savedAiSuggestion {
    final raw = _prefs.getString(_kSavedAi);
    if (raw == null || raw.isEmpty) return null;
    try {
      return AiSuggestion.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> setSavedAiSuggestion(AiSuggestion? suggestion) {
    if (suggestion == null) {
      return _prefs.remove(_kSavedAi);
    }
    return _prefs.setString(_kSavedAi, jsonEncode(suggestion.toJson()));
  }
}
