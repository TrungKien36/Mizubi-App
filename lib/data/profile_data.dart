import 'dart:convert';
import 'package:flutter/material.dart';
import '../constants.dart';
import 'water_data.dart';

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

class CharacterCreationCatalog {
  static const List<BaseHairOption> baseHairs = [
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
      name: 'Ấm dịu',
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
      orElse: () => baseHairs.firstWhere(
        (h) => h.id == ProfileDefaults.defaultFemaleBaseHairId,
        orElse: () => baseHairs.first,
      ),
    );
  }

  static HairColorOption getHairColorById(String id) {
    return hairColors.firstWhere(
      (c) => c.id == id,
      orElse: () => hairColors.firstWhere(
        (c) => c.id == ProfileDefaults.defaultHairColorId,
        orElse: () => hairColors.first,
      ),
    );
  }

  static SkinToneOption getSkinToneById(String id) {
    return skinTones.firstWhere(
      (s) => s.id == id,
      orElse: () => skinTones.first,
    );
  }
}

class CharacterAppearance {
  final String characterName;
  final CharacterGender gender;
  final String baseHairId;
  final String baseHairColor;
  final String skinToneId;

  const CharacterAppearance({
    this.characterName = ProfileDefaults.defaultCharacterName,
    this.gender = CharacterGender.female,
    this.baseHairId = ProfileDefaults.defaultFemaleBaseHairId,
    this.baseHairColor = ProfileDefaults.defaultHairColorId,
    this.skinToneId = ProfileDefaults.defaultSkinToneId,
  });

  Color get resolvedHairColor =>
      CharacterCreationCatalog.getHairColorById(baseHairColor).color;

  SkinToneOption get resolvedSkinTone =>
      CharacterCreationCatalog.getSkinToneById(skinToneId);

  BaseHairOption get resolvedBaseHair =>
      CharacterCreationCatalog.getHairById(baseHairId);
}

class UserProfile {
  double weightKg;
  int dailyGoalMl;
  int wakeUpHour;
  int sleepHour;
  int streakDays;
  int checkInDays;
  String lastCheckInDate;
  int gachaTickets;
  int intimacyPoints;
  int ssrPityCount;
  int lastUsedPresetMl;
  List<String> unlockedItemIds;
  String equippedOutfitId;
  String equippedHairId;
  String equippedAccessoryId;
  List<String> unlockedDeskIds;
  String equippedDeskId;
  Map<String, DailyProgress> dailyHistory;
  List<RewardEvent> rewardEvents;

  String characterName;
  String characterGender;
  String baseHairId;
  String baseHairColor;
  String skinToneId;
  bool hasCompletedCharacterSetup;

  int bestStreakDays;
  List<GachaHistoryEntry> gachaHistory;
  List<String> claimedAchievementIds;
  List<int> disabledReminderHours;
  bool eyeRestReminderEnabled;
  bool hasSeenOnboarding;

  UserProfile({
    this.weightKg = HydrationConstants.defaultWeightKg,
    this.dailyGoalMl = HydrationConstants.defaultDailyGoalMl,
    this.wakeUpHour = ScheduleConstants.defaultWakeUpHour,
    this.sleepHour = ScheduleConstants.defaultSleepHour,
    this.streakDays = 0,
    this.checkInDays = HydrationConstants.initialCheckInDays,
    this.lastCheckInDate = '',
    this.gachaTickets = GachaConstants.initialTickets,
    this.intimacyPoints = 0,
    this.ssrPityCount = 0,
    this.lastUsedPresetMl = HydrationConstants.defaultPresetMl,
    List<String>? unlockedItemIds,
    this.equippedOutfitId = ProfileDefaults.defaultOutfitId,
    this.equippedHairId = ProfileDefaults.defaultHairId,
    this.equippedAccessoryId = '',
    List<String>? unlockedDeskIds,
    this.equippedDeskId = ProfileDefaults.defaultDeskId,
    Map<String, DailyProgress>? dailyHistory,
    List<RewardEvent>? rewardEvents,
    this.characterName = ProfileDefaults.defaultCharacterName,
    this.characterGender = 'female',
    this.baseHairId = ProfileDefaults.defaultFemaleBaseHairId,
    this.baseHairColor = ProfileDefaults.defaultHairColorId,
    this.skinToneId = ProfileDefaults.defaultSkinToneId,
    this.hasCompletedCharacterSetup = false,
    this.bestStreakDays = 0,
    List<GachaHistoryEntry>? gachaHistory,
    List<String>? claimedAchievementIds,
    List<int>? disabledReminderHours,
    this.eyeRestReminderEnabled = true,
    this.hasSeenOnboarding = false,
  })  : unlockedItemIds = unlockedItemIds ??
            [
              ProfileDefaults.defaultOutfitId,
              ProfileDefaults.defaultHairId,
            ],
        unlockedDeskIds = unlockedDeskIds ?? [ProfileDefaults.defaultDeskId],
        dailyHistory = dailyHistory ?? {},
        rewardEvents = rewardEvents ?? [],
        gachaHistory = gachaHistory ?? [],
        claimedAchievementIds = claimedAchievementIds ?? [],
        disabledReminderHours = disabledReminderHours ?? [];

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

    final bool isLegacyExistingUser =
        !map.containsKey('hasCompletedCharacterSetup') &&
            (map.containsKey('unlockedItemIds') ||
                map.containsKey('lastCheckInDate') ||
                map.containsKey('lastActiveDate') ||
                parsedHistory.isNotEmpty);

    final rawName = (map['characterName'] as String?)?.trim() ?? '';
    final safeName = rawName.isEmpty
        ? ProfileDefaults.defaultCharacterName
        : (rawName.length > HydrationConstants.maxCharacterNameLength
            ? rawName.substring(0, HydrationConstants.maxCharacterNameLength)
            : rawName);

    final genderStr =
        (map['characterGender'] as String?) == 'male' ? 'male' : 'female';
    final defaultHairForGender = genderStr == 'male'
        ? ProfileDefaults.defaultMaleBaseHairId
        : ProfileDefaults.defaultFemaleBaseHairId;

    return UserProfile(
      weightKg: (map['weightKg'] as num?)?.toDouble() ??
          HydrationConstants.defaultWeightKg,
      dailyGoalMl:
          (map['dailyGoalMl'] as int?) ?? HydrationConstants.defaultDailyGoalMl,
      wakeUpHour:
          (map['wakeUpHour'] as int?) ?? ScheduleConstants.defaultWakeUpHour,
      sleepHour:
          (map['sleepHour'] as int?) ?? ScheduleConstants.defaultSleepHour,
      streakDays: (map['streakDays'] as int?) ?? 0,
      checkInDays:
          (map['checkInDays'] as int?) ?? HydrationConstants.initialCheckInDays,
      lastCheckInDate: (map['lastCheckInDate'] as String?) ??
          (map['lastActiveDate'] as String?) ??
          '',
      gachaTickets:
          (map['gachaTickets'] as int?) ?? GachaConstants.initialTickets,
      intimacyPoints: (map['intimacyPoints'] as int?) ?? 0,
      ssrPityCount: (map['ssrPityCount'] as int?) ?? 0,
      lastUsedPresetMl: (map['lastUsedPresetMl'] as int?) ??
          HydrationConstants.defaultPresetMl,
      unlockedItemIds: map['unlockedItemIds'] != null
          ? List<String>.from(map['unlockedItemIds'] as List)
          : [
              ProfileDefaults.defaultOutfitId,
              ProfileDefaults.defaultHairId,
            ],
      equippedOutfitId: (map['equippedOutfitId'] as String?) ??
          ProfileDefaults.defaultOutfitId,
      equippedHairId:
          (map['equippedHairId'] as String?) ?? ProfileDefaults.defaultHairId,
      equippedAccessoryId: (map['equippedAccessoryId'] as String?) ?? '',
      unlockedDeskIds: map['unlockedDeskIds'] != null
          ? List<String>.from(map['unlockedDeskIds'] as List)
          : [ProfileDefaults.defaultDeskId],
      equippedDeskId:
          (map['equippedDeskId'] as String?) ?? ProfileDefaults.defaultDeskId,
      dailyHistory: parsedHistory,
      rewardEvents: parsedRewards,
      characterName: safeName,
      characterGender: genderStr,
      baseHairId: (map['baseHairId'] as String?) ?? defaultHairForGender,
      baseHairColor: (map['baseHairColor'] as String?) ??
          ProfileDefaults.defaultHairColorId,
      skinToneId:
          (map['skinToneId'] as String?) ?? ProfileDefaults.defaultSkinToneId,
      hasCompletedCharacterSetup:
          (map['hasCompletedCharacterSetup'] as bool?) ?? isLegacyExistingUser,
      bestStreakDays:
          (map['bestStreakDays'] as int?) ?? ((map['streakDays'] as int?) ?? 0),
      gachaHistory: parsedGachaHistory,
      claimedAchievementIds: map['claimedAchievementIds'] != null
          ? List<String>.from(map['claimedAchievementIds'] as List)
          : [],
      disabledReminderHours: map['disabledReminderHours'] != null
          ? List<int>.from(map['disabledReminderHours'] as List)
          : [],
      eyeRestReminderEnabled: (map['eyeRestReminderEnabled'] as bool?) ?? true,
      hasSeenOnboarding: (map['hasSeenOnboarding'] as bool?) ??
          ((map['hasCompletedCharacterSetup'] as bool?) ??
              isLegacyExistingUser),
    );
  }

  String toJson() => json.encode(toMap());

  factory UserProfile.fromJson(String source) =>
      UserProfile.fromMap(json.decode(source) as Map<String, dynamic>);
}
