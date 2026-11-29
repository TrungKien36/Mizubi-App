import 'dart:convert';
import 'package:flutter/material.dart';
import 'water_log.dart';

/// Giới tính nhân vật (chỉ ảnh hưởng tới kiểu tóc, trang phục khởi đầu & chi tiết nhỏ; không giới hạn tính năng)
enum CharacterGender {
  female,
  male,
}

extension CharacterGenderExt on CharacterGender {
  String get id => name;

  String get label => this == CharacterGender.male ? 'Nam' : 'Nữ';

  static CharacterGender fromId(String? id) {
    if (id == 'male') return CharacterGender.male;
    return CharacterGender.female;
  }
}

/// Tùy chọn kiểu tóc cơ bản khi tạo nhân vật (4 kiểu Nam + 4 kiểu Nữ)
class BaseHairOption {
  final String id;
  final String name;
  final CharacterGender gender;

  const BaseHairOption({
    required this.id,
    required this.name,
    required this.gender,
  });
}

/// Tùy chọn màu tóc cơ bản (5 màu)
class HairColorOption {
  final String id;
  final String name;
  final Color color;

  const HairColorOption({
    required this.id,
    required this.name,
    required this.color,
  });
}

/// Tùy chọn tông da nhân vật (4 tông)
class SkinToneOption {
  final String id;
  final String name;
  final Color skinColor;
  final Color shadowColor;

  const SkinToneOption({
    required this.id,
    required this.name,
    required this.skinColor,
    required this.shadowColor,
  });
}

/// Danh mục tùy chọn tạo nhân vật cá nhân hóa
class CharacterCreationCatalog {
  static const List<BaseHairOption> baseHairs = [
    // 4 kiểu tóc Nam
    BaseHairOption(
      id: 'hair_m_short',
      name: 'Tóc ngắn gọn',
      gender: CharacterGender.male,
    ),
    BaseHairOption(
      id: 'hair_m_parted',
      name: 'Tóc rẽ ngôi',
      gender: CharacterGender.male,
    ),
    BaseHairOption(
      id: 'hair_m_wavy',
      name: 'Tóc xoăn nhẹ',
      gender: CharacterGender.male,
    ),
    BaseHairOption(
      id: 'hair_m_fringe',
      name: 'Tóc mái',
      gender: CharacterGender.male,
    ),
    // 4 kiểu tóc Nữ
    BaseHairOption(
      id: 'hair_f_bob',
      name: 'Tóc bob',
      gender: CharacterGender.female,
    ),
    BaseHairOption(
      id: 'hair_f_long',
      name: 'Tóc dài thẳng',
      gender: CharacterGender.female,
    ),
    BaseHairOption(
      id: 'hair_f_tied',
      name: 'Tóc buộc nhẹ',
      gender: CharacterGender.female,
    ),
    BaseHairOption(
      id: 'hair_f_fringe',
      name: 'Tóc mái',
      gender: CharacterGender.female,
    ),
  ];

  static const List<HairColorOption> hairColors = [
    HairColorOption(id: 'black', name: 'Đen', color: Color(0xFF262429)),
    HairColorOption(id: 'brown', name: 'Nâu', color: Color(0xFF634636)),
    HairColorOption(id: 'navy', name: 'Xanh than', color: Color(0xFF293552)),
    HairColorOption(id: 'ash', name: 'Bạc tro', color: Color(0xFF8C939E)),
    HairColorOption(id: 'auburn', name: 'Đỏ nâu', color: Color(0xFF7D3B32)),
  ];

  static const List<SkinToneOption> skinTones = [
    SkinToneOption(
      id: 'fair',
      name: 'Sáng kem',
      skinColor: Color(0xFFF7EFE6),
      shadowColor: Color(0xFFE6D5C3),
    ),
    SkinToneOption(
      id: 'warm',
      name: ' Ấm dịu',
      skinColor: Color(0xFFF0DEC9),
      shadowColor: Color(0xFFDCC3A8),
    ),
    SkinToneOption(
      id: 'honey',
      name: 'Mật ong',
      skinColor: Color(0xFFE1C1A1),
      shadowColor: Color(0xFFC9A481),
    ),
    SkinToneOption(
      id: 'tan',
      name: 'Nâu nắng',
      skinColor: Color(0xFFC8A180),
      shadowColor: Color(0xFFAE8665),
    ),
  ];

  static List<BaseHairOption> hairsForGender(CharacterGender gender) {
    return baseHairs.where((h) => h.gender == gender).toList();
  }

  static BaseHairOption getHairById(String id) {
    return baseHairs.firstWhere(
      (h) => h.id == id,
      orElse: () => baseHairs[5], // hair_f_long
    );
  }

  static HairColorOption getHairColorById(String id) {
    return hairColors.firstWhere(
      (c) => c.id == id,
      orElse: () => hairColors[2], // navy
    );
  }

  static SkinToneOption getSkinToneById(String id) {
    return skinTones.firstWhere(
      (s) => s.id == id,
      orElse: () => skinTones.first,
    );
  }
}

/// Cấu hình diện mạo cơ bản của nhân vật Chibi (tách độc lập để dễ truyền vào ChibiCharacterWidget)
class CharacterAppearance {
  final String characterName;
  final CharacterGender gender;
  final String baseHairId;
  final String baseHairColor;
  final String skinToneId;

  const CharacterAppearance({
    this.characterName = 'Đồng nghiệp mới',
    this.gender = CharacterGender.female,
    this.baseHairId = 'hair_f_long',
    this.baseHairColor = 'navy',
    this.skinToneId = 'fair',
  });

  Color get resolvedHairColor =>
      CharacterCreationCatalog.getHairColorById(baseHairColor).color;

  SkinToneOption get resolvedSkinTone =>
      CharacterCreationCatalog.getSkinToneById(skinToneId);

  BaseHairOption get resolvedBaseHair =>
      CharacterCreationCatalog.getHairById(baseHairId);
}

/// Model lưu trữ hồ sơ người dùng, diện mạo cá nhân hóa, lịch sử mục tiêu ngày, sự kiện thưởng và trang bị
class UserProfile {
  double weightKg;
  int dailyGoalMl;
  int wakeUpHour;
  int sleepHour;
  int streakDays; // Chuỗi ngày liên tiếp ĐẠT MỤC TIÊU NƯỚC (không tăng khi chỉ mở app)
  int checkInDays; // Số ngày đăng nhập (Check-in) riêng biệt
  String lastCheckInDate;
  int gachaTickets;
  int intimacyPoints;
  int ssrPityCount; // Bộ đếm bảo hiểm SSR (đạt 20 roll chắc chắn ra SSR)
  int lastUsedPresetMl; // Lượng nước vừa chọn gần nhất cho nút CTA chính
  List<String> unlockedItemIds;
  String equippedOutfitId;
  String equippedHairId;
  String equippedAccessoryId; // '' hoặc 'acc_none' = không đeo phụ kiện mặc định
  List<String> unlockedDeskIds;
  String equippedDeskId;
  Map<String, DailyProgress> dailyHistory;
  List<RewardEvent> rewardEvents;

  // Thuộc tính cá nhân hóa nhân vật
  String characterName;
  String characterGender; // 'male' | 'female'
  String baseHairId;
  String baseHairColor;
  String skinToneId;
  bool hasCompletedCharacterSetup;

  // Thuộc tính mở rộng (Lịch sử Gacha, Thành tựu, Lịch nhắc chi tiết, Kỷ lục chuỗi & Onboarding)
  int bestStreakDays;
  List<GachaHistoryEntry> gachaHistory;
  List<String> claimedAchievementIds;
  List<int> disabledReminderHours;
  bool eyeRestReminderEnabled;
  bool hasSeenOnboarding;

  UserProfile({
    this.weightKg = 60.0,
    this.dailyGoalMl = 1800,
    this.wakeUpHour = 7,
    this.sleepHour = 22,
    this.streakDays = 0,
    this.checkInDays = 1,
    this.lastCheckInDate = '',
    this.gachaTickets = 3,
    this.intimacyPoints = 0,
    this.ssrPityCount = 0,
    this.lastUsedPresetMl = 250,
    List<String>? unlockedItemIds,
    this.equippedOutfitId = 'outfit_intern_shirt',
    this.equippedHairId = 'hair_neat_black',
    this.equippedAccessoryId = '',
    List<String>? unlockedDeskIds,
    this.equippedDeskId = 'desk_cozy_wood',
    Map<String, DailyProgress>? dailyHistory,
    List<RewardEvent>? rewardEvents,
    this.characterName = 'Đồng nghiệp mới',
    this.characterGender = 'female',
    this.baseHairId = 'hair_f_long',
    this.baseHairColor = 'navy',
    this.skinToneId = 'fair',
    this.hasCompletedCharacterSetup = false,
    this.bestStreakDays = 0,
    List<GachaHistoryEntry>? gachaHistory,
    List<String>? claimedAchievementIds,
    List<int>? disabledReminderHours,
    this.eyeRestReminderEnabled = true,
    this.hasSeenOnboarding = false,
  })  : unlockedItemIds = unlockedItemIds ??
            [
              'outfit_intern_shirt',
              'hair_neat_black',
            ],
        unlockedDeskIds = unlockedDeskIds ?? ['desk_cozy_wood'],
        dailyHistory = dailyHistory ?? {},
        rewardEvents = rewardEvents ?? [],
        gachaHistory = gachaHistory ?? [],
        claimedAchievementIds = claimedAchievementIds ?? [],
        disabledReminderHours = disabledReminderHours ?? [];

  /// Trả về cấu hình diện mạo nhân vật hiện tại
  CharacterAppearance get appearance => CharacterAppearance(
        characterName:
            characterName.trim().isEmpty ? 'Đồng nghiệp mới' : characterName,
        gender: CharacterGenderExt.fromId(characterGender),
        baseHairId: baseHairId,
        baseHairColor: baseHairColor,
        skinToneId: skinToneId,
      );

  Map<String, dynamic> toMap() {
    return {
      'weightKg': weightKg,
      'dailyGoalMl': dailyGoalMl,
      'wakeUpHour': wakeUpHour,
      'sleepHour': sleepHour,
      'streakDays': streakDays,
      'checkInDays': checkInDays,
      'lastCheckInDate': lastCheckInDate,
      'gachaTickets': gachaTickets,
      'intimacyPoints': intimacyPoints,
      'ssrPityCount': ssrPityCount,
      'lastUsedPresetMl': lastUsedPresetMl,
      'unlockedItemIds': unlockedItemIds,
      'equippedOutfitId': equippedOutfitId,
      'equippedHairId': equippedHairId,
      'equippedAccessoryId': equippedAccessoryId,
      'unlockedDeskIds': unlockedDeskIds,
      'equippedDeskId': equippedDeskId,
      'dailyHistory':
          dailyHistory.map((key, value) => MapEntry(key, value.toMap())),
      'rewardEvents': rewardEvents.map((e) => e.toMap()).toList(),
      'characterName': characterName,
      'characterGender': characterGender,
      'baseHairId': baseHairId,
      'baseHairColor': baseHairColor,
      'skinToneId': skinToneId,
      'hasCompletedCharacterSetup': hasCompletedCharacterSetup,
      'bestStreakDays': bestStreakDays,
      'gachaHistory': gachaHistory.map((e) => e.toMap()).toList(),
      'claimedAchievementIds': claimedAchievementIds,
      'disabledReminderHours': disabledReminderHours,
      'eyeRestReminderEnabled': eyeRestReminderEnabled,
      'hasSeenOnboarding': hasSeenOnboarding,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    final rawHistory = map['dailyHistory'] as Map<String, dynamic>?;
    final parsedHistory = <String, DailyProgress>{};
    if (rawHistory != null) {
      for (final entry in rawHistory.entries) {
        if (entry.value is Map<String, dynamic>) {
          parsedHistory[entry.key] =
              DailyProgress.fromMap(entry.value as Map<String, dynamic>);
        }
      }
    }

    final rawRewards = map['rewardEvents'] as List?;
    final parsedRewards = <RewardEvent>[];
    if (rawRewards != null) {
      for (final item in rawRewards) {
        if (item is Map<String, dynamic>) {
          parsedRewards.add(RewardEvent.fromMap(item));
        }
      }
    }

    final rawGachaHistory = map['gachaHistory'] as List?;
    final parsedGachaHistory = <GachaHistoryEntry>[];
    if (rawGachaHistory != null) {
      for (final item in rawGachaHistory) {
        if (item is Map<String, dynamic>) {
          parsedGachaHistory.add(GachaHistoryEntry.fromMap(item));
        }
      }
    }

    // Migration an toàn cho dữ liệu cũ: nếu bản ghi cũ đã có lịch sử sử dụng nhưng chưa có cờ
    // hasCompletedCharacterSetup, tự động đánh dấu = true để người dùng cũ vào thẳng app bình thường.
    final bool isLegacyExistingUser =
        !map.containsKey('hasCompletedCharacterSetup') &&
            (map.containsKey('unlockedItemIds') ||
                map.containsKey('lastCheckInDate') ||
                map.containsKey('lastActiveDate') ||
                parsedHistory.isNotEmpty);

    final rawName = (map['characterName'] as String?)?.trim() ?? '';
    final safeName = rawName.isEmpty
        ? 'Đồng nghiệp mới'
        : (rawName.length > 16 ? rawName.substring(0, 16) : rawName);

    final genderStr = (map['characterGender'] as String?) == 'male'
        ? 'male'
        : 'female';
    final defaultHairForGender =
        genderStr == 'male' ? 'hair_m_parted' : 'hair_f_long';

    return UserProfile(
      weightKg: (map['weightKg'] as num?)?.toDouble() ?? 60.0,
      dailyGoalMl: (map['dailyGoalMl'] as int?) ?? 1800,
      wakeUpHour: (map['wakeUpHour'] as int?) ?? 7,
      sleepHour: (map['sleepHour'] as int?) ?? 22,
      streakDays: (map['streakDays'] as int?) ?? 0,
      checkInDays: (map['checkInDays'] as int?) ?? 1,
      lastCheckInDate: (map['lastCheckInDate'] as String?) ??
          (map['lastActiveDate'] as String?) ??
          '',
      gachaTickets: (map['gachaTickets'] as int?) ?? 3,
      intimacyPoints: (map['intimacyPoints'] as int?) ?? 0,
      ssrPityCount: (map['ssrPityCount'] as int?) ?? 0,
      lastUsedPresetMl: (map['lastUsedPresetMl'] as int?) ?? 250,
      unlockedItemIds: map['unlockedItemIds'] != null
          ? List<String>.from(map['unlockedItemIds'] as List)
          : [
              'outfit_intern_shirt',
              'hair_neat_black',
            ],
      equippedOutfitId:
          (map['equippedOutfitId'] as String?) ?? 'outfit_intern_shirt',
      equippedHairId: (map['equippedHairId'] as String?) ?? 'hair_neat_black',
      // Kính không là diện mạo mặc định; chỉ đeo khi người dùng chủ động trang bị
      equippedAccessoryId: (map['equippedAccessoryId'] as String?) ?? '',
      unlockedDeskIds: map['unlockedDeskIds'] != null
          ? List<String>.from(map['unlockedDeskIds'] as List)
          : ['desk_cozy_wood'],
      equippedDeskId: (map['equippedDeskId'] as String?) ?? 'desk_cozy_wood',
      dailyHistory: parsedHistory,
      rewardEvents: parsedRewards,
      characterName: safeName,
      characterGender: genderStr,
      baseHairId: (map['baseHairId'] as String?) ?? defaultHairForGender,
      baseHairColor: (map['baseHairColor'] as String?) ?? 'navy',
      skinToneId: (map['skinToneId'] as String?) ?? 'fair',
      hasCompletedCharacterSetup:
          (map['hasCompletedCharacterSetup'] as bool?) ?? isLegacyExistingUser,
      bestStreakDays: (map['bestStreakDays'] as int?) ??
          ((map['streakDays'] as int?) ?? 0),
      gachaHistory: parsedGachaHistory,
      claimedAchievementIds: map['claimedAchievementIds'] != null
          ? List<String>.from(map['claimedAchievementIds'] as List)
          : [],
      disabledReminderHours: map['disabledReminderHours'] != null
          ? List<int>.from(map['disabledReminderHours'] as List)
          : [],
      eyeRestReminderEnabled: (map['eyeRestReminderEnabled'] as bool?) ?? true,
      hasSeenOnboarding: (map['hasSeenOnboarding'] as bool?) ??
          ((map['hasCompletedCharacterSetup'] as bool?) ?? isLegacyExistingUser),
    );
  }

  String toJson() => json.encode(toMap());

  factory UserProfile.fromJson(String source) =>
      UserProfile.fromMap(json.decode(source) as Map<String, dynamic>);
}
