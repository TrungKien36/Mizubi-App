import 'dart:math';
import 'package:flutter/material.dart';
import '../models/costume_item.dart';
import '../models/user_profile.dart';
import '../models/water_log.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';

/// Kết quả của một lượt quay Gacha
class GachaRollResult {
  final CostumeItem item;
  final bool isDuplicate;
  final int intimacyGained;
  final bool wasPityTriggered;

  const GachaRollResult({
    required this.item,
    required this.isDuplicate,
    required this.intimacyGained,
    this.wasPityTriggered = false,
  });
}

/// Dữ liệu thống kê lượng nước uống trong 1 ngày (kèm snapshot mục tiêu của chính ngày đó)
class DailyWaterStat {
  final String dateKey;
  final String dateLabel;
  final DateTime date;
  final int totalMl;
  final int goalMl;

  const DailyWaterStat({
    required this.dateKey,
    required this.dateLabel,
    required this.date,
    required this.totalMl,
    required this.goalMl,
  });

  bool get isGoalReached => goalMl > 0 && totalMl >= goalMl;
}

/// Khung thời gian quan sát trong màn Thống kê (7 ngày / 1 tháng / 3 tháng)
enum StatsPeriod {
  week7,
  month30,
  quarter90,
}

/// Nhóm thống kê gộp (theo tuần hoặc theo tháng) phục vụ quan sát 1 tháng & 3 tháng
class PeriodWaterBucket {
  final String label;
  final String rangeLabel;
  final int avgMl;
  final int avgGoalMl;
  final int totalMl;
  final int achievedDays;
  final int totalDays;

  const PeriodWaterBucket({
    required this.label,
    required this.rangeLabel,
    required this.avgMl,
    required this.avgGoalMl,
    required this.totalMl,
    required this.achievedDays,
    required this.totalDays,
  });

  bool get isGoalReached => avgGoalMl > 0 && avgMl >= avgGoalMl;
}

/// Cấp bậc danh hiệu văn phòng theo tổng điểm phong cách
class StyleRankTier {
  final int level;
  final String title;
  final int minScore;

  const StyleRankTier({
    required this.level,
    required this.title,
    required this.minScore,
  });
}

/// Trạng thái một huy hiệu thành tựu thực tế của người dùng
class AchievementStatus {
  final String id;
  final String title;
  final String subtitle;
  final int current;
  final int target;
  final int rewardTickets;
  final bool isClaimed;
  final IconData icon;
  final Color color;

  const AchievementStatus({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.current,
    required this.target,
    required this.rewardTickets,
    required this.isClaimed,
    required this.icon,
    required this.color,
  });

  bool get isCompleted => current >= target;
  bool get canClaim => isCompleted && !isClaimed;
  double get progress => target <= 0 ? 0.0 : (current / target).clamp(0.0, 1.0);
}

/// Mức cảnh báo chỉ để phát hiện dữ liệu nhập bất thường; không phải chẩn đoán y khoa.
enum HydrationAlertLevel { none, review, urgent }

/// 6 ngưỡng trạng thái lượng nước trong ngày (nhất quán giữa nhãn, màu vòng tiến độ, chip & thoại).
enum HydrationStatus {
  dehydrated, // < 40%: Thiếu nước
  focused, // 40% - <80%: Đang tập trung
  almostThere, // 80% - <100%: Gần đạt mục tiêu
  goalReached, // 100% - 150%: Đã đạt mục tiêu
  exceeded, // >150% đến trước ngưỡng khẩn: Đã vượt mục tiêu
  urgentCheck, // Mức khẩn: Cần kiểm tra
}

/// 6 trạng thái biểu cảm trực quan của nhân vật Chibi theo ngữ cảnh ứng dụng.
enum ChibiExpression {
  dehydrated, // Thiếu nước (< 40%): mắt nặng, vai hơi rũ
  focused, // Đang tiến độ (40% - 80%): tập trung, bình thường
  hydrated, // Đạt mục tiêu (> 80%): mắt sáng, nụ cười rõ, ánh sáng dịu
  worried, // Uống quá nhiều (> 150%): lo lắng nhẹ, nhắc kiểm tra
  ssrSurprise, // Vừa quay trúng SSR: bất ngờ, hiệu ứng hổ phách & hạt sáng
  eyeRested, // Vừa nghỉ mắt 20s xong: bình tĩnh, mắt thư giãn
}

/// Controller quản lý trạng thái và nghiệp vụ ứng dụng (hỗ trợ DI Clock, Random, Storage để unit test)
class AppController extends ChangeNotifier {
  static const int maxEyeRestPerDay = 3;
  static const int ssrPityLimit = 20;
  static const int ticketIntimacyCost = 50;

  final StorageService _storageService;
  final NotificationService _notificationService;
  final Random _random;
  final DateTime Function() _clock;

  UserProfile _profile = UserProfile();
  List<WaterLog> _waterLogs = [];
  bool _isLoading = true;
  int _reactionTick =
      0; // Tăng mỗi khi uống nước để kích hoạt hiệu ứng Chibi nhún nhảy
  int _celebrationTick = 0; // Kích hoạt hiệu ứng sáng dịu khi đạt mục tiêu ngày
  int _ssrSparkleTick = 0; // Kích hoạt hiệu ứng lấp lánh hổ phách khi quay SSR
  ChibiExpression? _transientExpression;
  String _speechBubble =
      'Chào ngày mới! Uống một cốc nước trước khi bắt đầu công việc nhé!';

  AppController({
    StorageService? storageService,
    NotificationService? notificationService,
    Random? random,
    DateTime Function()? clock,
  })  : _storageService = storageService ?? StorageService(),
        _notificationService = notificationService ?? NotificationService(),
        _random = random ?? Random(),
        _clock = clock ?? DateTime.now;

  UserProfile get profile => _profile;
  List<WaterLog> get waterLogs => _waterLogs;
  bool get isLoading => _isLoading;
  String get speechBubble => _speechBubble;
  int get reactionTick => _reactionTick;
  int get celebrationTick => _celebrationTick;
  int get ssrSparkleTick => _ssrSparkleTick;

  /// Tên hiển thị của nhân vật (mặc định "Đồng nghiệp mới", tối đa 16 ký tự)
  String get characterDisplayName {
    final trimmed = _profile.characterName.trim();
    if (trimmed.isEmpty) return 'Đồng nghiệp mới';
    return trimmed.length > 16 ? trimmed.substring(0, 16) : trimmed;
  }

  /// Lưu lựa chọn tạo nhân vật lần đầu hoặc khi chỉnh sửa trong Cài đặt
  Future<void> saveCharacterSetup({
    required String name,
    required CharacterGender gender,
    required String baseHairId,
    required String baseHairColor,
    required String skinToneId,
  }) async {
    final cleanedName = name.trim().isEmpty
        ? 'Đồng nghiệp mới'
        : (name.trim().length > 16
            ? name.trim().substring(0, 16)
            : name.trim());

    _profile.characterName = cleanedName;
    _profile.characterGender = gender.id;
    _profile.baseHairId = baseHairId;
    _profile.baseHairColor = baseHairColor;
    _profile.skinToneId = skinToneId;
    _profile.hasCompletedCharacterSetup = true;
    _profile.hasSeenOnboarding = true;

    // Trang phục khởi đầu và tóc cơ bản luôn miễn phí & mở khóa sẵn
    if (!_profile.unlockedItemIds.contains('outfit_intern_shirt')) {
      _profile.unlockedItemIds.add('outfit_intern_shirt');
    }
    if (!_profile.unlockedItemIds.contains('hair_neat_black')) {
      _profile.unlockedItemIds.add('hair_neat_black');
    }
    // Giữ nguyên trang phục, tóc và phụ kiện Gacha đang mặc (chỉ gán mặc định nếu chưa có)
    if (_profile.equippedOutfitId.isEmpty) {
      _profile.equippedOutfitId = 'outfit_intern_shirt';
    }
    if (_profile.equippedHairId.isEmpty) {
      _profile.equippedHairId = 'hair_neat_black';
    }

    _speechBubble =
        'Chào mừng $cleanedName bắt đầu ngày làm việc! $cleanedName nhớ uống nước đều đặn nhé!';
    _reactionTick += 1;

    await _storageService.saveUserProfile(_profile);
    notifyListeners();
  }

  /// Khởi tạo dữ liệu khi mở ứng dụng
  Future<void> initApp() async {
    _isLoading = true;
    notifyListeners();

    await _notificationService.init();
    _profile = await _storageService.loadUserProfile();
    _waterLogs = await _storageService.loadWaterLogs();

    await syncDailyState();
    await _notificationService.scheduleDailyReminders(
      wakeUpHour: _profile.wakeUpHour,
      sleepHour: _profile.sleepHour,
      currentTime: _clock(),
      disabledHours: _profile.disabledReminderHours.toSet(),
      includeEyeRestHint: _profile.eyeRestReminderEnabled,
    );

    _isLoading = false;
    notifyListeners();
  }

  /// Đồng bộ trạng thái ngày hiện tại:
  /// - Tách riêng Check-in đăng nhập với Streak đạt mục tiêu nước
  /// - Khởi tạo snapshot DailyProgress cho ngày hôm nay
  Future<void> syncDailyState() async {
    final now = _clock();
    final todayStr = _formatDate(now);

    // 1. Ghi nhận ngày đăng nhập (Check-in) riêng biệt, KHÔNG tự tăng Streak nước
    if (_profile.lastCheckInDate.isEmpty) {
      _profile.lastCheckInDate = todayStr;
      _profile.checkInDays = 1;
    } else if (_profile.lastCheckInDate != todayStr) {
      _profile.checkInDays += 1;
      _profile.lastCheckInDate = todayStr;
    }

    // 2. Đảm bảo có snapshot DailyProgress cho hôm nay
    final existing = _profile.dailyHistory[todayStr];
    final todayConsumed = _calculateWaterForDate(now);
    _profile.dailyHistory[todayStr] = DailyProgress(
      dateKey: todayStr,
      goalMl: existing?.goalMl ?? _profile.dailyGoalMl,
      consumedMl: todayConsumed,
      eyeRestCount: existing?.eyeRestCount ?? 0,
      checkedIn: true,
    );

    // 3. Tính lại chuỗi ngày đạt mục tiêu nước thực tế
    _recalculateHydrationStreak();

    await _storageService.saveUserProfile(_profile);
  }

  /// Tính chuỗi ngày liên tiếp ĐẠT MỤC TIÊU NƯỚC dựa trên snapshot lịch sử
  void _recalculateHydrationStreak() {
    final now = _clock();
    final todayDate = DateTime(now.year, now.month, now.day);
    final todayStr = _formatDate(todayDate);
    final todaySnap = _profile.dailyHistory[todayStr];

    int streak = 0;
    // Nếu hôm nay đã đạt mục tiêu thì tính bắt đầu từ hôm nay, ngược lại kiểm tra từ hôm qua trở về trước
    DateTime cursor = (todaySnap != null && todaySnap.isGoalReached)
        ? todayDate
        : todayDate.subtract(const Duration(days: 1));

    while (true) {
      final key = _formatDate(cursor);
      final snap = _profile.dailyHistory[key];
      if (snap != null && snap.isGoalReached) {
        streak += 1;
        cursor = cursor.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }

    _profile.streakDays = streak;
    if (streak > _profile.bestStreakDays) {
      _profile.bestStreakDays = streak;
    }
  }

  /// Snapshot tiến độ của ngày hôm nay
  DailyProgress get todayProgress {
    final now = _clock();
    final todayStr = _formatDate(now);
    return _profile.dailyHistory[todayStr] ??
        DailyProgress(
          dateKey: todayStr,
          goalMl: _profile.dailyGoalMl,
          consumedMl: todayWaterMl,
        );
  }

  /// Tổng lượng nước đã uống trong ngày hôm nay (ml)
  int get todayWaterMl => _calculateWaterForDate(_clock());

  /// Mục tiêu nước của ngày hôm nay
  int get todayGoalMl => todayProgress.goalMl;

  /// Danh sách các lần uống nước trong ngày hôm nay (mới nhất lên đầu)
  List<WaterLog> get todayLogs {
    final now = _clock();
    final list = _waterLogs
        .where((log) =>
            log.timestamp.year == now.year &&
            log.timestamp.month == now.month &&
            log.timestamp.day == now.day)
        .toList();
    list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return list;
  }

  /// Tỷ lệ hoàn thành mục tiêu nước trong ngày (0.0 -> 1.0)
  double get waterProgress {
    final goal = todayGoalMl;
    if (goal <= 0) return 0.0;
    return (todayWaterMl / goal).clamp(0.0, 1.0);
  }

  /// Phần trăm hoàn thành mục tiêu (0 -> 100+)
  int get waterPercentage {
    final goal = todayGoalMl;
    if (goal <= 0) return 0;
    return ((todayWaterMl / goal) * 100).round();
  }

  /// Phát hiện lượng đã nhập cao bất thường so với mục tiêu cá nhân trong ngày.
  /// Ngưỡng này giúp người dùng bắt lỗi nhập lặp, không thay thế tư vấn y tế.
  HydrationAlertLevel get hydrationAlertLevel =>
      hydrationAlertFor(todayWaterMl);

  HydrationAlertLevel hydrationAlertFor(int totalMl) {
    final goal = todayGoalMl;
    if (goal <= 0 || totalMl <= goal * 1.5) {
      return HydrationAlertLevel.none;
    }

    // Chỉ đưa ra cảnh báo khẩn ở mức rất bất thường: ít nhất gấp đôi mục tiêu
    // và từ 5 lít trở lên. Điều này tránh gắn nhãn sai cho một ngày vận động nhiều.
    if (totalMl >= max(goal * 2, 5000)) {
      return HydrationAlertLevel.urgent;
    }
    return HydrationAlertLevel.review;
  }

  /// Xác định ngưỡng trạng thái lượng nước theo 6 mức chuẩn hóa
  HydrationStatus get hydrationStatus => hydrationStatusFor(todayWaterMl);

  HydrationStatus hydrationStatusFor(int totalMl) {
    final alert = hydrationAlertFor(totalMl);
    if (alert == HydrationAlertLevel.urgent) {
      return HydrationStatus.urgentCheck;
    }
    if (alert == HydrationAlertLevel.review) {
      return HydrationStatus.exceeded;
    }
    final goal = todayGoalMl <= 0 ? 1800 : todayGoalMl;
    final ratio = totalMl / goal;
    if (ratio < 0.4) return HydrationStatus.dehydrated;
    if (ratio < 0.8) return HydrationStatus.focused;
    if (ratio < 1.0) return HydrationStatus.almostThere;
    return HydrationStatus.goalReached;
  }

  /// Nhãn tiếng Việt thống nhất cho 6 ngưỡng lượng nước
  String get hydrationStatusLabel {
    switch (hydrationStatus) {
      case HydrationStatus.dehydrated:
        return 'Thiếu nước';
      case HydrationStatus.focused:
        return 'Đang tập trung';
      case HydrationStatus.almostThere:
        return 'Gần đạt mục tiêu';
      case HydrationStatus.goalReached:
        return 'Đã đạt mục tiêu';
      case HydrationStatus.exceeded:
        return 'Đã vượt mục tiêu';
      case HydrationStatus.urgentCheck:
        return 'Cần kiểm tra';
    }
  }

  /// Trạng thái biểu cảm khuôn mặt Chibi dựa trên % lượng nước uống
  String get characterMood {
    switch (hydrationStatus) {
      case HydrationStatus.urgentCheck:
        return 'Cần kiểm tra';
      case HydrationStatus.exceeded:
        return 'Đã vượt mục tiêu';
      case HydrationStatus.dehydrated:
        return 'Mệt mỏi'; // < 40%
      case HydrationStatus.focused:
        return 'Bình thường'; // 40% - <80%
      case HydrationStatus.almostThere:
        return 'Gần đạt mục tiêu'; // 80% - <100%
      case HydrationStatus.goalReached:
        return 'Vui vẻ'; // 100% - 150%
    }
  }

  /// Biểu cảm trực quan hiện tại của Chibi (kết hợp trạng thái nước + sự kiện nghỉ mắt / SSR)
  ChibiExpression get activeExpression {
    if (hydrationAlertLevel != HydrationAlertLevel.none) {
      return ChibiExpression.worried;
    }
    if (_transientExpression != null) {
      return _transientExpression!;
    }
    switch (hydrationStatus) {
      case HydrationStatus.dehydrated:
        return ChibiExpression.dehydrated;
      case HydrationStatus.focused:
      case HydrationStatus.almostThere:
        return ChibiExpression.focused;
      case HydrationStatus.goalReached:
        return ChibiExpression.hydrated;
      case HydrationStatus.exceeded:
      case HydrationStatus.urgentCheck:
        return ChibiExpression.worried;
    }
  }

  /// Nhãn ngắn gọn cho trạng thái hiện tại (ưu tiên nhãn 6 ngưỡng lượng nước nhất quán)
  String get activeExpressionLabel {
    if (hydrationAlertLevel != HydrationAlertLevel.none) {
      return hydrationStatusLabel;
    }
    if (_transientExpression == ChibiExpression.ssrSurprise) {
      return 'Bất ngờ SSR';
    }
    if (_transientExpression == ChibiExpression.eyeRested) {
      return 'Mắt thư giãn';
    }
    return hydrationStatusLabel;
  }

  /// Tổng điểm phong cách của 3 món đồ đang mặc
  int get totalStyleScore =>
      equippedOutfit.styleScore +
      equippedHair.styleScore +
      equippedAccessory.styleScore;

  /// Danh sách 5 cấp bậc danh hiệu văn phòng theo điểm phong cách
  static const List<StyleRankTier> styleRankTiers = [
    StyleRankTier(level: 1, title: 'Tân Binh Công Sở', minScore: 0),
    StyleRankTier(level: 2, title: 'Chuyên Viên Gương Mẫu', minScore: 45),
    StyleRankTier(level: 3, title: 'Tech Lead Thanh Lịch', minScore: 65),
    StyleRankTier(level: 4, title: 'Chiến Thần Chủ Tịch', minScore: 85),
    StyleRankTier(level: 5, title: 'Huyền Thoại Mizubi SSR', minScore: 104),
  ];

  /// Danh hiệu văn phòng mở khóa theo tổng điểm phong cách
  String get styleRankTitle {
    final score = totalStyleScore;
    if (score >= 104) return 'Huyền Thoại Mizubi SSR';
    if (score >= 85) return 'Chiến Thần Chủ Tịch';
    if (score >= 65) return 'Tech Lead Thanh Lịch';
    if (score >= 45) return 'Chuyên Viên Gương Mẫu';
    return 'Tân Binh Công Sở';
  }

  /// Cấp bậc kế tiếp (null nếu đã đạt tối đa)
  StyleRankTier? get nextStyleRankTier {
    final score = totalStyleScore;
    for (final tier in styleRankTiers) {
      if (score < tier.minScore) return tier;
    }
    return null;
  }

  /// Tổng lượng nước tích lũy toàn lịch sử (ml)
  int get totalLifetimeWaterMl {
    final byDate = <String, int>{};
    for (final entry in _profile.dailyHistory.entries) {
      byDate[entry.key] = entry.value.consumedMl;
    }
    final logTotals = <String, int>{};
    for (final log in _waterLogs) {
      final key = _formatDate(log.timestamp);
      logTotals[key] = (logTotals[key] ?? 0) + log.amountMl;
    }
    for (final entry in logTotals.entries) {
      if (entry.value > (byDate[entry.key] ?? 0)) {
        byDate[entry.key] = entry.value;
      }
    }
    return byDate.values.fold(0, (sum, v) => sum + v);
  }

  /// Tổng số phiên nghỉ mắt 20-20-20 toàn lịch sử
  int get totalLifetimeEyeRests => _profile.dailyHistory.values
      .fold(0, (sum, day) => sum + day.eyeRestCount);

  /// Số lượng vật phẩm SSR đang sở hữu
  int get ownedSsrCount => CostumeCatalog.allItems
      .where(
        (item) =>
            item.rarity == Rarity.ssr &&
            _profile.unlockedItemIds.contains(item.id),
      )
      .length;

  /// Danh sách 6 huy hiệu thành tựu thực tế (có thể bấm nhận thưởng Vé Gacha)
  List<AchievementStatus> get achievements {
    final bestStreak = max(_profile.bestStreakDays, _profile.streakDays);
    final totalLiters = (totalLifetimeWaterMl / 1000).floor();
    final eyeSessions = totalLifetimeEyeRests;
    final ssrCount = ownedSsrCount;
    final unlockedTotal = _profile.unlockedItemIds.length;
    final catalogTotal = CostumeCatalog.allItems.length;

    return [
      AchievementStatus(
        id: 'ach_streak_7',
        title: 'Chuỗi 7 ngày',
        subtitle: 'Đạt 100% nước 7 ngày liên tiếp',
        current: bestStreak,
        target: 7,
        rewardTickets: 2,
        isClaimed: _profile.claimedAchievementIds.contains('ach_streak_7'),
        icon: Icons.local_fire_department_rounded,
        color: const Color(0xFFB44A3C),
      ),
      AchievementStatus(
        id: 'ach_eye_15',
        title: 'Mắt sáng khỏe',
        subtitle: 'Hoàn thành 15 phiên nghỉ mắt 20-20-20',
        current: eyeSessions,
        target: 15,
        rewardTickets: 2,
        isClaimed: _profile.claimedAchievementIds.contains('ach_eye_15'),
        icon: Icons.visibility_rounded,
        color: const Color(0xFF2A9D8F),
      ),
      AchievementStatus(
        id: 'ach_first_ssr',
        title: 'Thợ săn SSR',
        subtitle: 'Sở hữu ít nhất 1 ngoại trang SSR',
        current: ssrCount,
        target: 1,
        rewardTickets: 2,
        isClaimed: _profile.claimedAchievementIds.contains('ach_first_ssr'),
        icon: Icons.auto_awesome,
        color: const Color(0xFFC98B3C),
      ),
      AchievementStatus(
        id: 'ach_water_50l',
        title: 'Chuyên gia nước',
        subtitle: 'Tích lũy tổng 50 Lít nước',
        current: totalLiters,
        target: 50,
        rewardTickets: 2,
        isClaimed: _profile.claimedAchievementIds.contains('ach_water_50l'),
        icon: Icons.water_drop_rounded,
        color: const Color(0xFF2E6F95),
      ),
      AchievementStatus(
        id: 'ach_streak_30',
        title: 'Bền bỉ 30 ngày',
        subtitle: 'Duy trì chuỗi đạt chuẩn 30 ngày',
        current: bestStreak,
        target: 30,
        rewardTickets: 5,
        isClaimed: _profile.claimedAchievementIds.contains('ach_streak_30'),
        icon: Icons.emoji_events_rounded,
        color: const Color(0xFF8C68BD),
      ),
      AchievementStatus(
        id: 'ach_wardrobe_all',
        title: 'Tủ đồ 100%',
        subtitle: 'Sưu tầm đủ $catalogTotal/$catalogTotal ngoại trang',
        current: unlockedTotal,
        target: catalogTotal,
        rewardTickets: 5,
        isClaimed: _profile.claimedAchievementIds.contains('ach_wardrobe_all'),
        icon: Icons.checkroom_rounded,
        color: const Color(0xFF3F7D63),
      ),
    ];
  }

  /// Số lượng thành tựu đã hoàn thành nhưng chưa nhận thưởng Vé
  int get unclaimedAchievementCount =>
      achievements.where((a) => a.canClaim).length;

  /// Nhận thưởng Vé Gacha từ một huy hiệu thành tựu đã đạt
  Future<int> claimAchievementReward(String achievementId) async {
    final target = achievements.where((a) => a.id == achievementId).firstOrNull;
    if (target == null || !target.canClaim) return 0;

    _profile.claimedAchievementIds.add(target.id);
    _profile.gachaTickets += target.rewardTickets;
    _celebrationTick += 1;
    _reactionTick += 1;
    _speechBubble =
        'Chúc mừng $characterDisplayName nhận thành tựu "${target.title}" (+${target.rewardTickets} Vé Gacha)!';

    await _storageService.saveUserProfile(_profile);
    notifyListeners();
    return target.rewardTickets;
  }

  /// Đánh dấu người dùng đã xem giới thiệu Onboarding
  Future<void> markOnboardingSeen() async {
    if (_profile.hasSeenOnboarding) return;
    _profile.hasSeenOnboarding = true;
    await _storageService.saveUserProfile(_profile);
    notifyListeners();
  }

  /// Trả về dữ liệu nước từng ngày của một tháng cụ thể (1..daysInMonth) cho Lịch Chuỗi Ngày
  List<DailyWaterStat> getMonthDailyStats(int year, int month) {
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final Map<String, int> totalsByDate = {};
    for (final log in _waterLogs) {
      if (log.timestamp.year == year && log.timestamp.month == month) {
        final key = _formatDate(log.timestamp);
        totalsByDate[key] = (totalsByDate[key] ?? 0) + log.amountMl;
      }
    }

    final List<DailyWaterStat> result = [];
    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(year, month, day);
      final key = _formatDate(date);
      final snap = _profile.dailyHistory[key];
      final logTotal = totalsByDate[key] ?? 0;
      final total = logTotal > 0 ? logTotal : (snap?.consumedMl ?? 0);
      final goal = snap?.goalMl ?? _profile.dailyGoalMl;
      result.add(
        DailyWaterStat(
          dateKey: key,
          dateLabel:
              '${day.toString().padLeft(2, '0')}/${month.toString().padLeft(2, '0')}',
          date: date,
          totalMl: total,
          goalMl: goal,
        ),
      );
    }
    return result;
  }

  /// Lấy snapshot DailyProgress theo ngày bất kỳ (phục vụ xem chi tiết ngày trên Lịch Chuỗi Ngày)
  DailyProgress? getDailyProgressByKey(String dateKey) =>
      _profile.dailyHistory[dateKey];

  /// Cập nhật danh sách khung giờ bị tắt & tùy chọn nhắc nghỉ mắt trong Lịch Thông Báo
  Future<void> updateNotificationSchedule({
    required List<int> disabledHours,
    required bool eyeRestReminderEnabled,
  }) async {
    _profile.disabledReminderHours = List<int>.from(disabledHours)..sort();
    _profile.eyeRestReminderEnabled = eyeRestReminderEnabled;

    await _storageService.saveUserProfile(_profile);
    await _notificationService.scheduleDailyReminders(
      wakeUpHour: _profile.wakeUpHour,
      sleepHour: _profile.sleepHour,
      currentTime: _clock(),
      disabledHours: _profile.disabledReminderHours.toSet(),
      includeEyeRestHint: _profile.eyeRestReminderEnabled,
    );
    notifyListeners();
  }

  /// Số phiên nghỉ mắt đã hoàn thành hôm nay (0..3+)
  int get todayEyeRestCount => todayProgress.eyeRestCount;

  /// Trạng thái 3 nhiệm vụ hàng ngày trên màn hình Gacha / Trang chủ
  MissionState get dailyGoalMissionState {
    if (todayProgress.isGoalReached) return MissionState.claimed;
    if (todayWaterMl > 0) return MissionState.inProgress;
    return MissionState.notStarted;
  }

  MissionState get streakMissionState {
    if (todayProgress.isGoalReached && _profile.streakDays >= 2) {
      return MissionState.claimed;
    }
    if (_profile.streakDays >= 1) return MissionState.inProgress;
    return MissionState.notStarted;
  }

  MissionState get eyeRestMissionState {
    if (todayEyeRestCount >= maxEyeRestPerDay) return MissionState.claimed;
    if (todayEyeRestCount > 0) return MissionState.inProgress;
    return MissionState.notStarted;
  }

  /// Kiểm tra xem hôm nay có lịch sử uống nước để Hoàn tác (Undo) hay không
  bool get canUndoToday => todayLogs.isNotEmpty;

  /// Đổi câu thoại ngẫu nhiên có tên nhân vật khi người dùng bấm vào Chibi
  void randomizeSpeechBubble() {
    _transientExpression = null;
    final status = hydrationStatus;
    final name = characterDisplayName;
    final remainingMl = max(0, todayGoalMl - todayWaterMl);
    List<String> lines;
    switch (status) {
      case HydrationStatus.urgentCheck:
        lines = [
          '$name ơi, tổng nước hôm nay rất cao — hãy kiểm tra lại lịch sử để tránh nhập nhầm nhé.',
          'Số lượng nước ghi nhận đang vượt ngưỡng an toàn, $name soát lại nhật ký bên dưới nha.',
        ];
        break;
      case HydrationStatus.exceeded:
        lines = [
          '$name đã vượt mục tiêu hôm nay rồi, không cần uống cố thêm để tăng tiến độ nhé.',
          'Uống vừa đủ là tốt nhất — $name thử xem lại lịch sử bên dưới nếu thấy số chưa khớp nha.',
        ];
        break;
      case HydrationStatus.dehydrated:
        lines = [
          '$name nhớ uống nước nhé! Nạp một ngụm nước mát để tỉnh táo hơn nào.',
          'Chạy deadline dễ quên uống nước lắm, $name nạp 250ml để đỡ nặng mắt nhé!',
          'Tiến độ đang dưới 40% rồi, $name dừng 5 giây uống một cốc nước nhỏ nhé.',
        ];
        break;
      case HydrationStatus.focused:
        lines = [
          '$name giữ nhịp làm việc ổn định đấy! Tiếp tục uống nước đều đặn nhé.',
          '$name tập trung tốt lắm, nhớ nghỉ mắt 20 giây cho đỡ mỏi nha.',
          'Còn ${remainingMl}ml nữa là $name hoàn thành 100% mục tiêu hôm nay!',
        ];
        break;
      case HydrationStatus.almostThere:
        lines = [
          'Gần đạt mục tiêu rồi! $name chỉ còn ${remainingMl}ml nữa là nhận +1 Vé Gacha!',
          'Sắp chạm mốc 100% rồi $name ơi, thêm một ngụm nhỏ nữa là hoàn thành!',
        ];
        break;
      case HydrationStatus.goalReached:
        lines = [
          'Tuyệt vời! $name đã đạt 100% mục tiêu nước hôm nay!',
          'Hôm nay $name giữ nhịp rất tốt. Ghé mục Gacha thử vận may nhận ngoại trang mới nhé!',
          'Phong thái $styleRankTitle của $name hôm nay thật sự nổi bật!',
        ];
        break;
    }

    if (hydrationAlertLevel == HydrationAlertLevel.none &&
        totalStyleScore >= 65) {
      lines.add(
        'Bộ trang bị [$styleRankTitle] ($totalStyleScoređ) rất hợp với $name!',
      );
    }

    _speechBubble = lines[_random.nextInt(lines.length)];
    _reactionTick += 1;
    notifyListeners();
  }

  /// Ghi nhận một lần uống nước mới (hỗ trợ chọn loại đồ uống & ghi chú). Trả về số Vé Gacha thưởng thêm.
  Future<int> addWater(
    int amountMl, {
    DrinkType drinkType = DrinkType.water,
    int? rawVolumeMl,
    String note = '',
  }) async {
    final now = _clock();
    _transientExpression = null;
    if (drinkType == DrinkType.water && rawVolumeMl == null) {
      _profile.lastUsedPresetMl = amountMl;
    }

    final wasGoalReached = todayProgress.isGoalReached;
    final newLog = WaterLog(
      id: '${now.microsecondsSinceEpoch}_${_random.nextInt(9999)}',
      amountMl: amountMl,
      timestamp: now,
      drinkTypeId: drinkType.id,
      rawVolumeMl: rawVolumeMl,
      note: note.trim(),
    );
    _waterLogs.add(newLog);

    final grantedTickets = _syncTodayWaterAndRewards();

    if (hydrationStatus == HydrationStatus.urgentCheck) {
      _speechBubble =
          'Tổng hôm nay là ${todayWaterMl}ml — cần kiểm tra lại lịch sử để tránh nhập lặp nhé.';
    } else if (hydrationStatus == HydrationStatus.exceeded) {
      _speechBubble =
          'Bạn đã vượt mục tiêu (${todayWaterMl}ml). Hãy kiểm tra lại lịch sử nhé.';
    } else if (grantedTickets > 0 ||
        (!wasGoalReached && todayProgress.isGoalReached)) {
      _celebrationTick += 1;
      _speechBubble = grantedTickets > 0
          ? 'Đã đạt mục tiêu 100%! Chuỗi ${_profile.streakDays} ngày • Nhận +$grantedTickets Vé Gacha!'
          : 'Đã đạt mục tiêu nước hôm nay! Tinh thần tỉnh táo hơn hẳn rồi!';
    } else if (hydrationStatus == HydrationStatus.almostThere) {
      final remainingMl = max(0, todayGoalMl - todayWaterMl);
      _speechBubble =
          'Gần đạt mục tiêu rồi! Chỉ còn ${remainingMl}ml nữa là nhận +1 Vé Gacha.';
    } else {
      _speechBubble = drinkType == DrinkType.water
          ? 'Đã ghi nhận +${amountMl}ml nước mát lành. Tiếp tục giữ nhịp nhé!'
          : 'Đã ghi nhận ${drinkType.label} (+${amountMl}ml quy đổi nước). Giữ nhịp tốt nhé!';
    }

    _reactionTick += 1;
    await _storageService.saveWaterLogs(_waterLogs);
    await _storageService.saveUserProfile(_profile);

    // Chỉ hủy duy nhất mốc thông báo một lần kế tiếp trong ngày hôm nay
    await _notificationService.cancelNextUpcomingNotification(
      wakeUpHour: _profile.wakeUpHour,
      sleepHour: _profile.sleepHour,
      currentTime: now,
      disabledHours: _profile.disabledReminderHours.toSet(),
    );

    notifyListeners();
    return grantedTickets;
  }

  /// Chỉnh sửa lượng nước của một bản ghi trong ngày
  Future<void> updateWaterLog(String logId, int newAmountMl) async {
    if (newAmountMl <= 0) {
      await deleteWaterLog(logId);
      return;
    }
    final index = _waterLogs.indexWhere((e) => e.id == logId);
    if (index == -1) return;

    _waterLogs[index] = _waterLogs[index].copyWith(amountMl: newAmountMl);
    _syncTodayWaterAndRewards();
    _speechBubble = 'Đã cập nhật bản ghi thành ${newAmountMl}ml.';

    await _storageService.saveWaterLogs(_waterLogs);
    await _storageService.saveUserProfile(_profile);
    notifyListeners();
  }

  /// Xóa một bản ghi uống nước cụ thể (tự động thu hồi vé thưởng nếu tụt dưới mục tiêu ngày)
  Future<void> deleteWaterLog(String logId) async {
    final index = _waterLogs.indexWhere((e) => e.id == logId);
    if (index == -1) return;

    final removedAmount = _waterLogs[index].amountMl;
    _waterLogs.removeAt(index);

    final deltaTickets = _syncTodayWaterAndRewards();
    if (deltaTickets < 0) {
      _speechBubble =
          'Đã xóa ${removedAmount}ml. Tiến độ dưới 100% nên đã thu hồi ${-deltaTickets} Vé thưởng mục tiêu.';
    } else {
      _speechBubble = 'Đã hoàn tác lần uống ${removedAmount}ml.';
    }

    await _storageService.saveWaterLogs(_waterLogs);
    await _storageService.saveUserProfile(_profile);
    notifyListeners();
  }

  /// Hoàn tác (Undo) lần uống nước gần nhất trong ngày hôm nay
  Future<void> undoLastWater() async {
    final logs = todayLogs;
    if (logs.isEmpty) return;
    await deleteWaterLog(logs.first.id);
  }

  /// Đồng bộ lượng nước hôm nay vào DailyProgress, cập nhật Streak và cấp/thu hồi RewardEvent minh bạch
  int _syncTodayWaterAndRewards() {
    final now = _clock();
    final todayStr = _formatDate(now);
    final consumed = _calculateWaterForDate(now);
    final currentSnap = todayProgress;

    final updatedSnap = currentSnap.copyWith(
      consumedMl: consumed,
      checkedIn: true,
    );
    _profile.dailyHistory[todayStr] = updatedSnap;

    // Tính lại chuỗi ngày đạt mục tiêu
    _recalculateHydrationStreak();

    int ticketDelta = 0;
    final goalEventId = 'goal_$todayStr';
    final streakEventId = 'streak_$todayStr';

    if (updatedSnap.isGoalReached) {
      // Cấp hoặc khôi phục phần thưởng đạt 100% mục tiêu ngày (+1 Vé)
      ticketDelta += _grantOrRestoreReward(
        id: goalEventId,
        dateKey: todayStr,
        source: RewardSource.dailyGoal,
        tickets: 1,
        now: now,
      );

      // Nếu chuỗi đạt mục tiêu từ ngày thứ 2 trở đi -> thưởng thêm +1 Vé Streak
      if (_profile.streakDays >= 2) {
        ticketDelta += _grantOrRestoreReward(
          id: streakEventId,
          dateKey: todayStr,
          source: RewardSource.streakBonus,
          tickets: 1,
          now: now,
        );
      }
    } else {
      // Nếu Undo/Xóa làm lượng nước tụt dưới mục tiêu -> thu hồi phần thưởng ngày hôm nay (nếu đã cấp)
      ticketDelta += _revokeRewardIfActive(goalEventId, now);
      ticketDelta += _revokeRewardIfActive(streakEventId, now);
    }

    return ticketDelta;
  }

  /// Cấp mới hoặc khôi phục một RewardEvent đã bị thu hồi trước đó trong cùng ngày (chống farm vé bằng Undo)
  int _grantOrRestoreReward({
    required String id,
    required String dateKey,
    required RewardSource source,
    required int tickets,
    required DateTime now,
  }) {
    final idx = _profile.rewardEvents.indexWhere((e) => e.id == id);
    if (idx == -1) {
      _profile.rewardEvents.add(
        RewardEvent(
          id: id,
          dateKey: dateKey,
          source: source,
          tickets: tickets,
          timestamp: now,
        ),
      );
      _profile.gachaTickets += tickets;
      return tickets;
    }

    final existing = _profile.rewardEvents[idx];
    if (existing.revoked) {
      _profile.rewardEvents[idx] = existing.copyWith(
        revoked: false,
        timestamp: now,
      );
      _profile.gachaTickets += existing.tickets;
      return existing.tickets;
    }

    return 0; // Đã nhận và đang hiệu lực -> không cấp trùng
  }

  /// Thu hồi một RewardEvent khi người dùng Undo xuống dưới mức hoàn thành
  int _revokeRewardIfActive(String id, DateTime now) {
    final idx = _profile.rewardEvents.indexWhere((e) => e.id == id);
    if (idx == -1) return 0;

    final existing = _profile.rewardEvents[idx];
    if (existing.revoked) return 0;

    // Chỉ thu hồi số vé thực tế còn lại để tránh âm vé; khi uống bù lại chỉ hoàn đúng số vé đã thu hồi
    final deduct = min(_profile.gachaTickets, existing.tickets);
    _profile.gachaTickets -= deduct;
    _profile.rewardEvents[idx] = RewardEvent(
      id: existing.id,
      dateKey: existing.dateKey,
      source: existing.source,
      tickets: deduct,
      timestamp: now,
      revoked: true,
    );
    return -deduct;
  }

  /// Hoàn thành bài tập nghỉ mắt 20 giây (Giới hạn thưởng vé tối đa 3 phiên/ngày)
  Future<bool> completeEyeRest() async {
    final now = _clock();
    final todayStr = _formatDate(now);
    final currentSnap = todayProgress;
    final newCount = currentSnap.eyeRestCount + 1;

    _profile.dailyHistory[todayStr] = currentSnap.copyWith(
      eyeRestCount: newCount,
    );

    bool earnedTicket = false;
    if (newCount <= maxEyeRestPerDay) {
      final eventId = 'eye_${todayStr}_$newCount';
      final added = _grantOrRestoreReward(
        id: eventId,
        dateKey: todayStr,
        source: RewardSource.eyeRest,
        tickets: 1,
        now: now,
      );
      earnedTicket = added > 0;
      _speechBubble =
          'Đôi mắt đã thư giãn! Hoàn thành $newCount/$maxEyeRestPerDay phiên hôm nay (+1 Vé Gacha)! 👀✨';
    } else {
      _speechBubble =
          'Mắt đã được nghỉ ngơi sảng khoái! (Đã nhận đủ $maxEyeRestPerDay/$maxEyeRestPerDay Vé nghỉ mắt hôm nay).';
    }

    _transientExpression = ChibiExpression.eyeRested;
    _reactionTick += 1;
    await _storageService.saveUserProfile(_profile);
    notifyListeners();
    return earnedTicket;
  }

  /// Quay Gacha có Bảo hiểm Pity SSR (20 roll) và Bảo đảm Roll x5 chắc chắn có ít nhất 1 món SR/SSR
  Future<List<GachaRollResult>> rollGacha(int count) async {
    if (_profile.gachaTickets < count) return [];

    _profile.gachaTickets -= count;
    final List<GachaRollResult> results = [];
    bool hasSrOrAboveInBatch = false;

    for (int i = 0; i < count; i++) {
      _profile.ssrPityCount += 1;
      bool pityTriggered = false;
      late Rarity selectedRarity;

      if (_profile.ssrPityCount >= ssrPityLimit) {
        // Chạm mốc bảo hiểm 20 lượt -> Chắc chắn ra SSR
        selectedRarity = Rarity.ssr;
        pityTriggered = true;
      } else {
        final int roll = _random.nextInt(100);
        if (roll < 7) {
          selectedRarity = Rarity.ssr; // 7%
        } else if (roll < 35) {
          selectedRarity = Rarity.sr; // 28%
        } else {
          selectedRarity = Rarity.r; // 65%
        }

        // Bảo đảm Roll x5: Nếu 4 lượt đầu toàn R thì lượt thứ 5 chắc chắn nâng lên tối thiểu SR
        if (count >= 5 &&
            i == count - 1 &&
            !hasSrOrAboveInBatch &&
            selectedRarity == Rarity.r) {
          selectedRarity = Rarity.sr;
        }
      }

      if (selectedRarity == Rarity.sr || selectedRarity == Rarity.ssr) {
        hasSrOrAboveInBatch = true;
      }
      if (selectedRarity == Rarity.ssr) {
        _profile.ssrPityCount = 0;
      }

      final pool = CostumeCatalog.allItems
          .where((item) => item.rarity == selectedRarity)
          .toList();
      final pickedItem = pool[_random.nextInt(pool.length)];

      final bool isDuplicate = _profile.unlockedItemIds.contains(pickedItem.id);
      int gainedIntimacy = 0;

      if (isDuplicate) {
        gainedIntimacy = pickedItem.duplicateIntimacyPoints;
        _profile.intimacyPoints += gainedIntimacy;
      } else {
        _profile.unlockedItemIds.add(pickedItem.id);
      }

      results.add(
        GachaRollResult(
          item: pickedItem,
          isDuplicate: isDuplicate,
          intimacyGained: gainedIntimacy,
          wasPityTriggered: pityTriggered,
        ),
      );
    }

    // Lưu lịch sử quay Gacha mới nhất lên đầu (giữ tối đa 60 lượt gần nhất)
    final rollTime = _clock();
    for (final res in results) {
      _profile.gachaHistory.insert(
        0,
        GachaHistoryEntry(
          itemId: res.item.id,
          rarityLabel: res.item.rarityLabel,
          isDuplicate: res.isDuplicate,
          intimacyGained: res.intimacyGained,
          wasPity: res.wasPityTriggered,
          batchSize: count,
          timestamp: rollTime,
        ),
      );
    }
    if (_profile.gachaHistory.length > 60) {
      _profile.gachaHistory = _profile.gachaHistory.sublist(0, 60);
    }

    if (results.any((r) => r.item.rarity == Rarity.ssr)) {
      _transientExpression = ChibiExpression.ssrSurprise;
      _ssrSparkleTick += 1;
      _reactionTick += 1;
      _speechBubble = 'Chúc mừng! Bạn nhận được vật phẩm SSR quý hiếm!';
    }

    await _storageService.saveUserProfile(_profile);
    notifyListeners();
    return results;
  }

  /// Cửa hàng Thân mật: Đổi 50 Điểm thân mật lấy +1 Vé Gacha
  Future<bool> exchangeIntimacyForTicket() async {
    if (_profile.intimacyPoints < ticketIntimacyCost) return false;
    _profile.intimacyPoints -= ticketIntimacyCost;
    _profile.gachaTickets += 1;
    _speechBubble =
        'Đã đổi $ticketIntimacyCost Điểm thân mật lấy +1 Vé Gacha! 🎟️';
    await _storageService.saveUserProfile(_profile);
    notifyListeners();
    return true;
  }

  /// Cửa hàng Thân mật: Đổi Điểm thân mật lấy trực tiếp Ngoại trang chưa sở hữu
  Future<bool> redeemCostumeWithIntimacy(CostumeItem item) async {
    if (isUnlocked(item.id)) return false;
    if (_profile.intimacyPoints < item.shopIntimacyCost) return false;

    _profile.intimacyPoints -= item.shopIntimacyCost;
    _profile.unlockedItemIds.add(item.id);
    await equipItem(item);
    return true;
  }

  /// Cửa hàng Thân mật: Mở khóa hoặc trang bị Bối cảnh Bàn làm việc
  Future<bool> unlockOrEquipDesk(DeskBackgroundItem desk) async {
    final isOwned = _profile.unlockedDeskIds.contains(desk.id);
    if (!isOwned) {
      if (_profile.intimacyPoints < desk.intimacyCost) return false;
      _profile.intimacyPoints -= desk.intimacyCost;
      _profile.unlockedDeskIds.add(desk.id);
    }
    _profile.equippedDeskId = desk.id;
    _speechBubble = 'Đã chuyển góc làm việc sang "${desk.name}"! ✨';
    await _storageService.saveUserProfile(_profile);
    notifyListeners();
    return true;
  }

  /// Lấy thông tin vật phẩm & bàn làm việc đang trang bị
  CostumeItem get equippedOutfit =>
      CostumeCatalog.getById(_profile.equippedOutfitId);
  CostumeItem get equippedHair =>
      CostumeCatalog.getById(_profile.equippedHairId);
  CostumeItem get equippedAccessory =>
      CostumeCatalog.getById(_profile.equippedAccessoryId);
  DeskBackgroundItem get equippedDesk =>
      DeskCatalog.getById(_profile.equippedDeskId);

  bool isUnlocked(String itemId) => _profile.unlockedItemIds.contains(itemId);
  bool isDeskUnlocked(String deskId) =>
      _profile.unlockedDeskIds.contains(deskId);

  bool isEquipped(CostumeItem item) {
    switch (item.category) {
      case CostumeCategory.outfit:
        return _profile.equippedOutfitId == item.id;
      case CostumeCategory.hair:
        return _profile.equippedHairId == item.id;
      case CostumeCategory.accessory:
        return _profile.equippedAccessoryId == item.id;
    }
  }

  /// Thay trang phục/kiểu tóc/phụ kiện đã mở khóa và lưu lại (phụ kiện bấm lại lần nữa sẽ tháo ra)
  Future<void> equipItem(CostumeItem item) async {
    if (item.id.isNotEmpty && !isUnlocked(item.id)) return;

    switch (item.category) {
      case CostumeCategory.outfit:
        _profile.equippedOutfitId = item.id;
        break;
      case CostumeCategory.hair:
        _profile.equippedHairId = item.id;
        break;
      case CostumeCategory.accessory:
        if (_profile.equippedAccessoryId == item.id) {
          _profile.equippedAccessoryId = '';
          _speechBubble = '$characterDisplayName đã tháo phụ kiện "${item.name}".';
          _reactionTick += 1;
          await _storageService.saveUserProfile(_profile);
          notifyListeners();
          return;
        }
        _profile.equippedAccessoryId = item.id;
        break;
    }

    _speechBubble =
        'Bộ "${item.name}" giúp $characterDisplayName đạt danh hiệu [$styleRankTitle]!';
    _reactionTick += 1;
    await _storageService.saveUserProfile(_profile);
    notifyListeners();
  }

  /// Tính dữ liệu thống kê N ngày gần nhất (giữ nguyên snapshot mục tiêu riêng của từng ngày quá khứ)
  List<DailyWaterStat> getRecentDaysStats(int days) {
    final safeDays = days.clamp(1, 365);
    final now = _clock();
    final today = DateTime(now.year, now.month, now.day);
    final List<DailyWaterStat> stats = [];

    // Gom tổng nước theo ngày trong một lượt duyệt O(M) để 30/90 ngày luôn nhanh mượt
    final Map<String, int> totalsByDate = {};
    for (final log in _waterLogs) {
      final key = _formatDate(log.timestamp);
      totalsByDate[key] = (totalsByDate[key] ?? 0) + log.amountMl;
    }

    for (int i = safeDays - 1; i >= 0; i--) {
      final targetDate = today.subtract(Duration(days: i));
      final dateKey = _formatDate(targetDate);

      final historicalSnap = _profile.dailyHistory[dateKey];
      final logTotal = totalsByDate[dateKey] ?? 0;
      final totalForDay =
          logTotal > 0 ? logTotal : (historicalSnap?.consumedMl ?? 0);
      final dayGoal = historicalSnap?.goalMl ?? _profile.dailyGoalMl;

      final label =
          '${targetDate.day.toString().padLeft(2, '0')}/${targetDate.month.toString().padLeft(2, '0')}';

      stats.add(
        DailyWaterStat(
          dateKey: dateKey,
          dateLabel: label,
          date: targetDate,
          totalMl: totalForDay,
          goalMl: dayGoal,
        ),
      );
    }

    return stats;
  }

  /// Thống kê 7 ngày gần nhất
  List<DailyWaterStat> getLast7DaysStats() => getRecentDaysStats(7);

  /// Thống kê 1 tháng (30 ngày gần nhất)
  List<DailyWaterStat> getLast30DaysStats() => getRecentDaysStats(30);

  /// Thống kê 3 tháng (90 ngày gần nhất)
  List<DailyWaterStat> getLast90DaysStats() => getRecentDaysStats(90);

  /// Gộp dữ liệu N ngày thành từng tuần (mỗi nhóm 7 ngày, mới nhất ở cuối) cho biểu đồ dài hạn
  List<PeriodWaterBucket> getWeeklyBucketsForDays(int days) {
    final daily = getRecentDaysStats(days);
    final List<PeriodWaterBucket> buckets = [];
    for (int start = 0; start < daily.length; start += 7) {
      final end = (start + 7 < daily.length) ? start + 7 : daily.length;
      final chunk = daily.sublist(start, end);
      final totalMl = chunk.fold<int>(0, (sum, d) => sum + d.totalMl);
      final totalGoal = chunk.fold<int>(0, (sum, d) => sum + d.goalMl);
      final achieved = chunk.where((d) => d.isGoalReached).length;
      final first = chunk.first;
      final last = chunk.last;
      buckets.add(
        PeriodWaterBucket(
          label: first.dateLabel,
          rangeLabel: '${first.dateLabel} – ${last.dateLabel}',
          avgMl: (totalMl / chunk.length).round(),
          avgGoalMl: (totalGoal / chunk.length).round(),
          totalMl: totalMl,
          achievedDays: achieved,
          totalDays: chunk.length,
        ),
      );
    }
    return buckets;
  }

  /// Tổng hợp theo tháng lịch từ 90 ngày gần nhất (mới nhất đứng trước)
  List<PeriodWaterBucket> getMonthlySummaryForLast90Days() {
    final daily = getLast90DaysStats();
    final Map<String, List<DailyWaterStat>> byMonth = {};
    for (final stat in daily) {
      final monthKey =
          '${stat.date.year}-${stat.date.month.toString().padLeft(2, '0')}';
      byMonth.putIfAbsent(monthKey, () => []).add(stat);
    }

    final keys = byMonth.keys.toList()..sort((a, b) => b.compareTo(a));
    return keys.map((key) {
      final list = byMonth[key]!;
      final totalMl = list.fold<int>(0, (sum, d) => sum + d.totalMl);
      final totalGoal = list.fold<int>(0, (sum, d) => sum + d.goalMl);
      final achieved = list.where((d) => d.isGoalReached).length;
      final sample = list.first.date;
      final monthStr =
          'Tháng ${sample.month.toString().padLeft(2, '0')}/${sample.year}';
      return PeriodWaterBucket(
        label: 'T${sample.month}',
        rangeLabel: monthStr,
        avgMl: (totalMl / list.length).round(),
        avgGoalMl: (totalGoal / list.length).round(),
        totalMl: totalMl,
        achievedDays: achieved,
        totalDays: list.length,
      );
    }).toList();
  }

  /// Cập nhật cài đặt: Tự tính mục tiêu nước (cân nặng * 30ml) cho hôm nay mà KHÔNG làm sai lệch mục tiêu các ngày quá khứ
  Future<void> updateSmartSettings({
    required double weightKg,
    required int wakeUpHour,
    required int sleepHour,
  }) async {
    final newGoalMl = (weightKg * 30).round();
    _profile.weightKg = weightKg;
    _profile.dailyGoalMl = newGoalMl;
    _profile.wakeUpHour = wakeUpHour;
    _profile.sleepHour = sleepHour;

    // Chỉ cập nhật goalMl cho ngày hôm nay, giữ nguyên snapshot của những ngày trước
    final todayStr = _formatDate(_clock());
    _profile.dailyHistory[todayStr] = todayProgress.copyWith(goalMl: newGoalMl);
    _syncTodayWaterAndRewards();

    await _storageService.saveUserProfile(_profile);
    await _notificationService.scheduleDailyReminders(
      wakeUpHour: wakeUpHour,
      sleepHour: sleepHour,
      currentTime: _clock(),
      disabledHours: _profile.disabledReminderHours.toSet(),
      includeEyeRestHint: _profile.eyeRestReminderEnabled,
    );

    notifyListeners();
  }

  /// Chức năng Demo ẩn phục vụ thuyết trình đồ án
  Future<void> triggerDemoFastForward() async {
    _profile.gachaTickets += 10;
    _profile.intimacyPoints += 120;

    final now = _clock();
    final today = DateTime(now.year, now.month, now.day);
    // Tạo dữ liệu mẫu 89 ngày quá khứ (chỉ bổ sung ngày chưa có dữ liệu) để kiểm thử 7 ngày / 1 tháng / 3 tháng
    for (int i = 1; i <= 89; i++) {
      final pastDay = today.subtract(Duration(days: i));
      final pastKey = _formatDate(pastDay);
      final hasData = _calculateWaterForDate(pastDay) > 0 ||
          (_profile.dailyHistory[pastKey]?.consumedMl ?? 0) > 0;

      if (!hasData) {
        final sampleAmount = 1450 + (_random.nextInt(6) * 150);
        if (i <= 30) {
          _waterLogs.add(
            WaterLog(
              id: 'demo_${pastDay.millisecondsSinceEpoch}',
              amountMl: sampleAmount,
              timestamp:
                  DateTime(pastDay.year, pastDay.month, pastDay.day, 14, 0),
            ),
          );
        }
        _profile.dailyHistory[pastKey] = DailyProgress(
          dateKey: pastKey,
          goalMl: _profile.dailyGoalMl,
          consumedMl: sampleAmount,
          eyeRestCount: 2,
          checkedIn: true,
        );
      }
    }

    _recalculateHydrationStreak();
    await _storageService.saveUserProfile(_profile);
    await _storageService.saveWaterLogs(_waterLogs);
    notifyListeners();
  }

  int _calculateWaterForDate(DateTime date) {
    return _waterLogs
        .where((log) =>
            log.timestamp.year == date.year &&
            log.timestamp.month == date.month &&
            log.timestamp.day == date.day)
        .fold(0, (sum, log) => sum + log.amountMl);
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
