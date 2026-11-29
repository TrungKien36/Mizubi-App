import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';
import '../models/water_log.dart';

/// Service xử lý đọc/ghi dữ liệu cục bộ bằng SharedPreferences (100% Offline)
class StorageService {
  static const String _profileKey = 'user_profile_v1';
  static const String _waterLogsKey = 'water_logs_v1';

  /// Tải thông tin hồ sơ người dùng từ bộ nhớ máy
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

  /// Lưu thông tin hồ sơ người dùng xuống bộ nhớ máy
  Future<void> saveUserProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, profile.toJson());
  }

  /// Tải lịch sử các lần uống nước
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

  /// Lưu danh sách lịch sử uống nước
  Future<void> saveWaterLogs(List<WaterLog> logs) async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = logs.map((log) => log.toJson()).toList();
    await prefs.setStringList(_waterLogsKey, rawList);
  }
}
