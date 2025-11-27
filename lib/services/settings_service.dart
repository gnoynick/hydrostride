import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

class SettingsService {
  static const _keyNotificationsEnabled = 'notifications_enabled';
  static const _keyStepGoal = 'step_goal';
  static const _keyWaterIncrement = 'water_increment_ml';
  static const _keyActivity = 'default_activity';

  static final SettingsService _instance = SettingsService._internal();
  factory SettingsService() => _instance;
  SettingsService._internal();

  Future<SharedPreferences> get _prefs async => await SharedPreferences.getInstance();

  Future<bool> getNotificationsEnabled() async {
    try {
      final p = await _prefs;
      return p.getBool(_keyNotificationsEnabled) ?? false;
    } catch (e) {
      debugPrint('SettingsService getNotificationsEnabled error: $e');
      return false;
    }
  }

  Future<void> setNotificationsEnabled(bool value) async {
    final p = await _prefs;
    await p.setBool(_keyNotificationsEnabled, value);
  }

  Future<int> getStepGoal() async {
    try {
      final p = await _prefs;
      return p.getInt(_keyStepGoal) ?? 10000;
    } catch (e) {
      debugPrint('SettingsService getStepGoal error: $e');
      return 10000;
    }
  }

  Future<void> setStepGoal(int value) async {
    final p = await _prefs;
    await p.setInt(_keyStepGoal, value);
  }

  Future<int> getWaterIncrement() async {
    try {
      final p = await _prefs;
      return p.getInt(_keyWaterIncrement) ?? 250;
    } catch (e) {
      debugPrint('SettingsService getWaterIncrement error: $e');
      return 250;
    }
  }

  Future<void> setWaterIncrement(int value) async {
    final p = await _prefs;
    await p.setInt(_keyWaterIncrement, value);
  }

  Future<String> getActivity() async {
    try {
      final p = await _prefs;
      final raw = p.getString(_keyActivity) ?? 'walking';
      // Allow only 'walking' or 'running'. Fallback to 'walking'.
      if (raw == 'running' || raw == 'walking') return raw;
      return 'walking';
    } catch (e) {
      debugPrint('SettingsService getActivity error: $e');
      return 'walking';
    }
  }

  Future<void> setActivity(String activity) async {
    final p = await _prefs;
    final safe = (activity == 'running') ? 'running' : 'walking';
    await p.setString(_keyActivity, safe);
  }
}
