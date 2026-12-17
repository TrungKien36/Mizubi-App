import 'package:shared_preferences/shared_preferences.dart';
import 'profile_data.dart';
import 'water_data.dart';

class LocalStorage {
  static const String _profileKey = 'user_profile_v1';
  static const String _waterLogsKey = 'water_logs_v1';

  Future<UserProfile> loadUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_profileKey);
    if (jsonString == null || jsonString.isEmpty) {
      return UserProfile();
    }
    try {
      return UserProfile.fromJson(jsonString);
    } catch (_) {
      return UserProfile();
    }
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, profile.toJson());
  }

  Future<List<WaterLog>> loadWaterLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_waterLogsKey);
    if (rawList == null) return [];
    try {
      return rawList.map((item) => WaterLog.fromJson(item)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveWaterLogs(List<WaterLog> logs) async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = logs.map((log) => log.toJson()).toList();
    await prefs.setStringList(_waterLogsKey, rawList);
  }
}
