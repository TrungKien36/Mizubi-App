import 'dart:convert';
import 'package:flutter/material.dart';
import '../constants.dart';
import '../theme.dart';

enum DrinkType {
  water,
  greenTea,
  juice,
  milk,
  coffee,
  electrolyte,
}

extension DrinkTypeExt on DrinkType {
  String get id => name;

  String get label {
    switch (this) {
      case DrinkType.water:
        return 'Nước lọc';
      case DrinkType.greenTea:
        return 'Trà xanh';
      case DrinkType.juice:
        return 'Nước ép';
      case DrinkType.milk:
        return 'Sữa tươi';
      case DrinkType.coffee:
        return 'Cà phê sữa';
      case DrinkType.electrolyte:
        return 'Điện giải';
    }
  }

  double get hydrationFactor {
    switch (this) {
      case DrinkType.water:
        return HydrationConstants.factorWater;
      case DrinkType.greenTea:
        return HydrationConstants.factorGreenTea;
      case DrinkType.juice:
        return HydrationConstants.factorJuice;
      case DrinkType.milk:
        return HydrationConstants.factorMilk;
      case DrinkType.coffee:
        return HydrationConstants.factorCoffee;
      case DrinkType.electrolyte:
        return HydrationConstants.factorElectrolyte;
    }
  }

  IconData get icon {
    switch (this) {
      case DrinkType.water:
        return Icons.water_drop;
      case DrinkType.greenTea:
        return Icons.eco_outlined;
      case DrinkType.juice:
        return Icons.local_bar_outlined;
      case DrinkType.milk:
        return Icons.local_cafe_outlined;
      case DrinkType.coffee:
        return Icons.coffee_outlined;
      case DrinkType.electrolyte:
        return Icons.bolt_rounded;
    }
  }

  Color get color {
    switch (this) {
      case DrinkType.water:
        return AppColors.waterBlue;
      case DrinkType.greenTea:
        return AppColors.successSage;
      case DrinkType.juice:
        return AppColors.amberWarning;
      case DrinkType.milk:
        return AppColors.raritySR;
      case DrinkType.coffee:
        return AppColors.drinkCoffee;
      case DrinkType.electrolyte:
        return AppColors.tealProgress;
    }
  }

  static DrinkType fromId(String? id) {
    return DrinkType.values.firstWhere(
      (e) => e.name == id,
      orElse: () => DrinkType.water,
    );
  }
}

class WaterLog {
  final String id;
  final int amountMl;
  final DateTime timestamp;
  final String drinkTypeId;
  final int? rawVolumeMl;
  final String note;

  const WaterLog({
    required this.id,
    required this.amountMl,
    required this.timestamp,
    this.drinkTypeId = 'water',
    this.rawVolumeMl,
    this.note = '',
  });

  DrinkType get drinkType => DrinkTypeExt.fromId(drinkTypeId);

  WaterLog copyWith({
    String? id,
    int? amountMl,
    DateTime? timestamp,
    String? drinkTypeId,
    int? rawVolumeMl,
    String? note,
  }) {
    return WaterLog(
      id: id ?? this.id,
      amountMl: amountMl ?? this.amountMl,
      timestamp: timestamp ?? this.timestamp,
      drinkTypeId: drinkTypeId ?? this.drinkTypeId,
      rawVolumeMl: rawVolumeMl ?? this.rawVolumeMl,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amountMl': amountMl,
      'timestamp': timestamp.toIso8601String(),
      'drinkTypeId': drinkTypeId,
      if (rawVolumeMl != null) 'rawVolumeMl': rawVolumeMl,
      if (note.isNotEmpty) 'note': note,
    };
  }

  factory WaterLog.fromMap(Map<String, dynamic> map) {
    return WaterLog(
      id: map['id'] as String,
      amountMl: map['amountMl'] as int,
      timestamp: DateTime.parse(map['timestamp'] as String),
      drinkTypeId: (map['drinkTypeId'] as String?) ?? 'water',
      rawVolumeMl: map['rawVolumeMl'] as int?,
      note: (map['note'] as String?) ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory WaterLog.fromJson(String source) =>
      WaterLog.fromMap(json.decode(source) as Map<String, dynamic>);
}

class GachaHistoryEntry {
  final String itemId;
  final String rarityLabel;
  final bool isDuplicate;
  final int intimacyGained;
  final bool wasPity;
  final int batchSize;
  final DateTime timestamp;

  const GachaHistoryEntry({
    required this.itemId,
    required this.rarityLabel,
    required this.isDuplicate,
    required this.intimacyGained,
    required this.wasPity,
    required this.batchSize,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'itemId': itemId,
      'rarityLabel': rarityLabel,
      'isDuplicate': isDuplicate,
      'intimacyGained': intimacyGained,
      'wasPity': wasPity,
      'batchSize': batchSize,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory GachaHistoryEntry.fromMap(Map<String, dynamic> map) {
    return GachaHistoryEntry(
      itemId: (map['itemId'] as String?) ?? '',
      rarityLabel: (map['rarityLabel'] as String?) ?? 'R',
      isDuplicate: (map['isDuplicate'] as bool?) ?? false,
      intimacyGained: (map['intimacyGained'] as int?) ?? 0,
      wasPity: (map['wasPity'] as bool?) ?? false,
      batchSize: (map['batchSize'] as int?) ?? 1,
      timestamp: DateTime.tryParse((map['timestamp'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}

class DailyProgress {
  final String dateKey;
  final int goalMl;
  final int consumedMl;
  final int eyeRestCount;
  final bool checkedIn;

  const DailyProgress({
    required this.dateKey,
    required this.goalMl,
    this.consumedMl = 0,
    this.eyeRestCount = 0,
    this.checkedIn = true,
  });

  bool get isGoalReached => goalMl > 0 && consumedMl >= goalMl;

  DailyProgress copyWith({
    String? dateKey,
    int? goalMl,
    int? consumedMl,
    int? eyeRestCount,
    bool? checkedIn,
  }) {
    return DailyProgress(
      dateKey: dateKey ?? this.dateKey,
      goalMl: goalMl ?? this.goalMl,
      consumedMl: consumedMl ?? this.consumedMl,
      eyeRestCount: eyeRestCount ?? this.eyeRestCount,
      checkedIn: checkedIn ?? this.checkedIn,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'dateKey': dateKey,
      'goalMl': goalMl,
      'consumedMl': consumedMl,
      'eyeRestCount': eyeRestCount,
      'checkedIn': checkedIn,
    };
  }

  factory DailyProgress.fromMap(Map<String, dynamic> map) {
    return DailyProgress(
      dateKey: (map['dateKey'] as String?) ?? '',
      goalMl: (map['goalMl'] as int?) ?? HydrationConstants.defaultDailyGoalMl,
      consumedMl: (map['consumedMl'] as int?) ?? 0,
      eyeRestCount: (map['eyeRestCount'] as int?) ?? 0,
      checkedIn: (map['checkedIn'] as bool?) ?? true,
    );
  }
}

enum RewardSource {
  dailyGoal,
  streakBonus,
  eyeRest,
}

enum MissionState {
  notStarted,
  inProgress,
  claimed,
}

class RewardEvent {
  final String id;
  final String dateKey;
  final RewardSource source;
  final int tickets;
  final DateTime timestamp;
  final bool revoked;

  const RewardEvent({
    required this.id,
    required this.dateKey,
    required this.source,
    required this.tickets,
    required this.timestamp,
    this.revoked = false,
  });

  RewardEvent copyWith({
    bool? revoked,
    DateTime? timestamp,
  }) {
    return RewardEvent(
      id: id,
      dateKey: dateKey,
      source: source,
      tickets: tickets,
      timestamp: timestamp ?? this.timestamp,
      revoked: revoked ?? this.revoked,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'dateKey': dateKey,
      'source': source.name,
      'tickets': tickets,
      'timestamp': timestamp.toIso8601String(),
      'revoked': revoked,
    };
  }

  factory RewardEvent.fromMap(Map<String, dynamic> map) {
    final srcName = (map['source'] as String?) ?? 'dailyGoal';
    final source = RewardSource.values.firstWhere(
      (e) => e.name == srcName,
      orElse: () => RewardSource.dailyGoal,
    );
    return RewardEvent(
      id: (map['id'] as String?) ?? '',
      dateKey: (map['dateKey'] as String?) ?? '',
      source: source,
      tickets: (map['tickets'] as int?) ?? 1,
      timestamp: DateTime.tryParse((map['timestamp'] as String?) ?? '') ??
          DateTime.now(),
      revoked: (map['revoked'] as bool?) ?? false,
    );
  }
}
