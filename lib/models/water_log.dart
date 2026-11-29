import 'dart:convert';
import 'package:flutter/material.dart';

/// Các loại đồ uống văn phòng phổ biến kèm hệ số quy đổi lượng nước cấp cho cơ thể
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

  /// Tỷ lệ cấp nước thực tế (VD: cà phê sữa ~80%, nước lọc 100%)
  double get hydrationFactor {
    switch (this) {
      case DrinkType.water:
        return 1.0;
      case DrinkType.greenTea:
        return 0.95;
      case DrinkType.juice:
        return 0.90;
      case DrinkType.milk:
        return 0.88;
      case DrinkType.coffee:
        return 0.80;
      case DrinkType.electrolyte:
        return 1.0;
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
        return const Color(0xFF2E6F95);
      case DrinkType.greenTea:
        return const Color(0xFF3F7D63);
      case DrinkType.juice:
        return const Color(0xFFD9822B);
      case DrinkType.milk:
        return const Color(0xFF8C68BD);
      case DrinkType.coffee:
        return const Color(0xFF795548);
      case DrinkType.electrolyte:
        return const Color(0xFF2A9D8F);
    }
  }

  static DrinkType fromId(String? id) {
    return DrinkType.values.firstWhere(
      (e) => e.name == id,
      orElse: () => DrinkType.water,
    );
  }
}

/// Model lưu trữ một lần uống nước của người dùng (hỗ trợ loại đồ uống & ghi chú)
class WaterLog {
  final String id;
  final int amountMl; // Lượng nước quy đổi tính vào tiến độ
  final DateTime timestamp;
  final String drinkTypeId;
  final int? rawVolumeMl; // Dung tích gốc trước khi quy đổi (nếu khác amountMl)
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

  /// Chuyển đổi sang Map để lưu trữ JSON trong SharedPreferences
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

  /// Khôi phục đối tượng từ Map JSON (tương thích ngược dữ liệu cũ)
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

/// Bản ghi lịch sử mỗi lượt quay Gacha (lưu offline để tra cứu)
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

/// Snapshot tiến độ của từng ngày (giữ nguyên mục tiêu lịch sử khi người dùng đổi cân nặng sau này)
class DailyProgress {
  final String dateKey; // yyyy-MM-dd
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

  /// Ngày này có hoàn thành mục tiêu nước hay không (dựa trên snapshot goalMl của chính ngày đó)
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
      goalMl: (map['goalMl'] as int?) ?? 1800,
      consumedMl: (map['consumedMl'] as int?) ?? 0,
      eyeRestCount: (map['eyeRestCount'] as int?) ?? 0,
      checkedIn: (map['checkedIn'] as bool?) ?? true,
    );
  }
}

/// Nguồn phát sinh phần thưởng Vé Gacha
enum RewardSource {
  dailyGoal, // Đạt 100% mục tiêu nước ngày
  streakBonus, // Chuỗi đạt mục tiêu nước từ ngày thứ 2 trở đi
  eyeRest, // Hoàn thành phiên nghỉ mắt 20 giây (tối đa 3 phiên/ngày)
}

/// Trạng thái nhiệm vụ trong ngày để hiển thị rõ trên UI
enum MissionState {
  notStarted, // Chưa làm
  inProgress, // Đang làm
  claimed, // Đã nhận thưởng
}

/// Sự kiện nhận thưởng có ID, ngày, nguồn và trạng thái thu hồi (khi Undo dưới mức mục tiêu)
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
