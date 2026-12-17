import 'dart:math';
import 'package:flutter/material.dart';
import 'constants.dart';
import 'data/costume_data.dart';
import 'data/local_notifier.dart';
import 'data/local_storage.dart';
import 'data/profile_data.dart';
import 'data/water_data.dart';
import 'screens/character_setup_screen.dart';
import 'screens/gacha_screen.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/stats_screen.dart';
import 'screens/wardrobe_screen.dart';
import 'theme.dart';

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

enum StatsPeriod {
  week7,
  month30,
  quarter90,
}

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

enum HydrationAlertLevel { none, review, urgent }

enum HydrationStatus {
  dehydrated,
  focused,
  almostThere,
  goalReached,
  exceeded,
  urgentCheck,
}

enum ChibiExpression {
  dehydrated,
  focused,
  hydrated,
  worried,
  ssrSurprise,
  eyeRested,
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = LocalStorage();
  final notifier = LocalNotifier();
  await notifier.init();
  final profile = await storage.loadUserProfile();
  final logs = await storage.loadWaterLogs();

  runApp(
    MizubiApp(
      initialProfile: profile,
      initialWaterLogs: logs,
      storage: storage,
      notifier: notifier,
      showSplash: true,
    ),
  );
}

class MizubiApp extends StatefulWidget {
  final UserProfile? initialProfile;
  final List<WaterLog>? initialWaterLogs;
  final LocalStorage? storage;
  final LocalNotifier? notifier;
  final Random? random;
  final DateTime Function()? clock;
  final bool showSplash;
  final Widget? homeOverride;

  const MizubiApp({
    super.key,
    this.initialProfile,
    this.initialWaterLogs,
    this.storage,
    this.notifier,
    this.random,
    this.clock,
    this.showSplash = false,
    this.homeOverride,
  });

  static MizubiAppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_MizubiScope>();
    assert(scope != null, 'Không tìm thấy MizubiApp trong cây Widget.');
    return scope!.state;
  }

  static MizubiAppState read(BuildContext context) {
    final element =
        context.getElementForInheritedWidgetOfExactType<_MizubiScope>();
    final scope = element?.widget as _MizubiScope?;
    assert(scope != null, 'Không tìm thấy MizubiApp trong cây Widget.');
    return scope!.state;
  }

  @override
  State<MizubiApp> createState() => MizubiAppState();
}

class _MizubiScope extends InheritedWidget {
  final MizubiAppState state;
  final int version;

  const _MizubiScope({
    required this.state,
    required this.version,
    required super.child,
  });

  @override
  bool updateShouldNotify(covariant _MizubiScope oldWidget) =>
      oldWidget.version != version;
}

class MizubiAppState extends State<MizubiApp> {
  static const int maxEyeRestPerDay = HydrationConstants.maxEyeRestPerDay;
  static const int ssrPityLimit = GachaConstants.ssrPityLimit;
  static const int ticketIntimacyCost = GachaConstants.ticketIntimacyCost;

  static const List<StyleRankTier> styleRankTiers = [
    StyleRankTier(
      level: RankAndAchievementConstants.rankTier1Level,
      title: 'Tân Binh Công Sở',
      minScore: RankAndAchievementConstants.rankTier1Score,
    ),
    StyleRankTier(
      level: RankAndAchievementConstants.rankTier2Level,
      title: 'Chuyên Viên Gương Mẫu',
      minScore: RankAndAchievementConstants.rankTier2Score,
    ),
    StyleRankTier(
      level: RankAndAchievementConstants.rankTier3Level,
      title: 'Tech Lead Thanh Lịch',
      minScore: RankAndAchievementConstants.rankTier3Score,
    ),
    StyleRankTier(
      level: RankAndAchievementConstants.rankTier4Level,
      title: 'Chiến Thần Chủ Tịch',
      minScore: RankAndAchievementConstants.rankTier4Score,
    ),
    StyleRankTier(
      level: RankAndAchievementConstants.rankTier5Level,
      title: 'Huyền Thoại Mizubi SSR',
      minScore: RankAndAchievementConstants.rankTier5Score,
    ),
  ];

  late final LocalStorage _storage;
  late final LocalNotifier _notifier;
  late final Random _random;
  late final DateTime Function() _clock;

  late UserProfile _profile;
  late List<WaterLog> _waterLogs;
  late bool _splashActive;
  int _stateVersion = 0;

  int _reactionTick = 0;
  int _celebrationTick = 0;
  int _ssrSparkleTick = 0;
  ChibiExpression? _transientExpression;
  String _speechBubble =
      'Chào ngày mới! Uống một cốc nước trước khi bắt đầu công việc nhé!';

  @override
  void initState() {
    super.initState();
    _storage = widget.storage ?? LocalStorage();
    _notifier = widget.notifier ?? LocalNotifier();
    _random = widget.random ?? Random();
    _clock = widget.clock ?? DateTime.now;
    _profile = widget.initialProfile ?? UserProfile();
    _waterLogs = List<WaterLog>.from(widget.initialWaterLogs ?? const []);
    _splashActive = widget.showSplash;

    _syncDailyStateInMemory();
    _persistInitialSync();
  }

  Future<void> _persistInitialSync() async {
    await _storage.saveUserProfile(_profile);
    await _notifier.scheduleDailyReminders(
      wakeUpHour: _profile.wakeUpHour,
      sleepHour: _profile.sleepHour,
      currentTime: _clock(),
      disabledHours: _profile.disabledReminderHours.toSet(),
      includeEyeRestHint: _profile.eyeRestReminderEnabled,
    );
  }

  void _commitUiUpdate() {
    if (!mounted) return;
    setState(() {
      _stateVersion += 1;
    });
  }

  UserProfile get profile => _profile;
  List<WaterLog> get waterLogs => _waterLogs;
  String get speechBubble => _speechBubble;
  int get reactionTick => _reactionTick;
  int get celebrationTick => _celebrationTick;
  int get ssrSparkleTick => _ssrSparkleTick;

  String get characterDisplayName {
    final trimmed = _profile.characterName.trim();
    if (trimmed.isEmpty) return ProfileDefaults.defaultCharacterName;
    return trimmed.length > HydrationConstants.maxCharacterNameLength
        ? trimmed.substring(0, HydrationConstants.maxCharacterNameLength)
        : trimmed;
  }

  void _syncDailyStateInMemory() {
    final now = _clock();
    final todayStr = _formatDate(now);

    if (_profile.lastCheckInDate.isEmpty) {
      _profile.lastCheckInDate = todayStr;
      _profile.checkInDays = 1;
    } else if (_profile.lastCheckInDate != todayStr) {
      _profile.checkInDays += 1;
      _profile.lastCheckInDate = todayStr;
    }

    final existing = _profile.dailyHistory[todayStr];
    final todayConsumed = _calculateWaterForDate(now);
    _profile.dailyHistory[todayStr] = DailyProgress(
      dateKey: todayStr,
      goalMl: existing?.goalMl ?? _profile.dailyGoalMl,
      consumedMl: todayConsumed,
      eyeRestCount: existing?.eyeRestCount ?? 0,
      checkedIn: true,
    );

    _recalculateHydrationStreak();
  }

  Future<void> syncDailyState() async {
    _syncDailyStateInMemory();
    await _storage.saveUserProfile(_profile);
    _commitUiUpdate();
  }

  void _recalculateHydrationStreak() {
    final now = _clock();
    final todayDate = DateTime(now.year, now.month, now.day);
    final todayStr = _formatDate(todayDate);
    final todaySnap = _profile.dailyHistory[todayStr];

    int streak = 0;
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

  int get todayWaterMl => _calculateWaterForDate(_clock());
  int get todayGoalMl => todayProgress.goalMl;

  List<WaterLog> get todayLogs {
    final now = _clock();
    final list = _waterLogs
        .where(
          (log) =>
              log.timestamp.year == now.year &&
              log.timestamp.month == now.month &&
              log.timestamp.day == now.day,
        )
        .toList();
    list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return list;
  }

  double get waterProgress {
    final goal = todayGoalMl;
    if (goal <= 0) return 0.0;
    return (todayWaterMl / goal).clamp(0.0, 1.0);
  }

  int get waterPercentage {
    final goal = todayGoalMl;
    if (goal <= 0) return 0;
    return ((todayWaterMl / goal) * HydrationConstants.percentMultiplier)
        .round();
  }

  HydrationAlertLevel get hydrationAlertLevel =>
      hydrationAlertFor(todayWaterMl);

  HydrationAlertLevel hydrationAlertFor(int totalMl) {
    final goal = todayGoalMl;
    if (goal <= 0 ||
        totalMl <= goal * HydrationConstants.excessReviewMultiplier) {
      return HydrationAlertLevel.none;
    }
    if (totalMl >=
        max(
          goal * HydrationConstants.urgentExcessMultiplier,
          HydrationConstants.urgentAbsoluteMlThreshold,
        )) {
      return HydrationAlertLevel.urgent;
    }
    return HydrationAlertLevel.review;
  }

  HydrationStatus get hydrationStatus => hydrationStatusFor(todayWaterMl);

  HydrationStatus hydrationStatusFor(int totalMl) {
    final alert = hydrationAlertFor(totalMl);
    if (alert == HydrationAlertLevel.urgent) {
      return HydrationStatus.urgentCheck;
    }
    if (alert == HydrationAlertLevel.review) {
      return HydrationStatus.exceeded;
    }
    final goal =
        todayGoalMl <= 0 ? HydrationConstants.defaultDailyGoalMl : todayGoalMl;
    final ratio = totalMl / goal;
    if (ratio < HydrationConstants.dehydratedRatioThreshold) {
      return HydrationStatus.dehydrated;
    }
    if (ratio < HydrationConstants.focusedRatioThreshold) {
      return HydrationStatus.focused;
    }
    if (ratio < HydrationConstants.goalReachedRatioThreshold) {
      return HydrationStatus.almostThere;
    }
    return HydrationStatus.goalReached;
  }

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

  String get characterMood {
    switch (hydrationStatus) {
      case HydrationStatus.urgentCheck:
        return 'Cần kiểm tra';
      case HydrationStatus.exceeded:
        return 'Đã vượt mục tiêu';
      case HydrationStatus.dehydrated:
        return 'Mệt mỏi';
      case HydrationStatus.focused:
        return 'Bình thường';
      case HydrationStatus.almostThere:
        return 'Gần đạt mục tiêu';
      case HydrationStatus.goalReached:
        return 'Vui vẻ';
    }
  }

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

  int get totalStyleScore =>
      equippedOutfit.styleScore +
      equippedHair.styleScore +
      equippedAccessory.styleScore;

  String get styleRankTitle {
    final score = totalStyleScore;
    for (int i = styleRankTiers.length - 1; i >= 0; i--) {
      if (score >= styleRankTiers[i].minScore) {
        return styleRankTiers[i].title;
      }
    }
    return styleRankTiers.first.title;
  }

  StyleRankTier? get nextStyleRankTier {
    final score = totalStyleScore;
    for (final tier in styleRankTiers) {
      if (score < tier.minScore) return tier;
    }
    return null;
  }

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

  int get totalLifetimeEyeRests => _profile.dailyHistory.values
      .fold(0, (sum, day) => sum + day.eyeRestCount);

  int get ownedSsrCount => CostumeCatalog.allItems
      .where(
        (item) =>
            item.rarity == Rarity.ssr &&
            _profile.unlockedItemIds.contains(item.id),
      )
      .length;

  List<AchievementStatus> get achievements {
    final bestStreak = max(_profile.bestStreakDays, _profile.streakDays);
    final totalLiters =
        (totalLifetimeWaterMl / HydrationConstants.mlPerLiter).floor();
    final eyeSessions = totalLifetimeEyeRests;
    final ssrCount = ownedSsrCount;
    final unlockedTotal = _profile.unlockedItemIds.length;
    final catalogTotal = CostumeCatalog.allItems.length;

    return [
      AchievementStatus(
        id: 'ach_streak_7',
        title: 'Chuỗi ${RankAndAchievementConstants.streak7Target} ngày',
        subtitle:
            'Đạt 100% nước ${RankAndAchievementConstants.streak7Target} ngày liên tiếp',
        current: bestStreak,
        target: RankAndAchievementConstants.streak7Target,
        rewardTickets: RankAndAchievementConstants.streak7Reward,
        isClaimed: _profile.claimedAchievementIds.contains('ach_streak_7'),
        icon: Icons.local_fire_department_rounded,
        color: AppColors.brickRed,
      ),
      AchievementStatus(
        id: 'ach_eye_15',
        title: 'Mắt sáng khỏe',
        subtitle:
            'Hoàn thành ${RankAndAchievementConstants.eyeRest15Target} phiên nghỉ mắt 20-20-20',
        current: eyeSessions,
        target: RankAndAchievementConstants.eyeRest15Target,
        rewardTickets: RankAndAchievementConstants.eyeRest15Reward,
        isClaimed: _profile.claimedAchievementIds.contains('ach_eye_15'),
        icon: Icons.visibility_rounded,
        color: AppColors.tealProgress,
      ),
      AchievementStatus(
        id: 'ach_first_ssr',
        title: 'Thợ săn SSR',
        subtitle:
            'Sở hữu ít nhất ${RankAndAchievementConstants.firstSsrTarget} ngoại trang SSR',
        current: ssrCount,
        target: RankAndAchievementConstants.firstSsrTarget,
        rewardTickets: RankAndAchievementConstants.firstSsrReward,
        isClaimed: _profile.claimedAchievementIds.contains('ach_first_ssr'),
        icon: Icons.auto_awesome,
        color: AppColors.amberGold,
      ),
      AchievementStatus(
        id: 'ach_water_50l',
        title: 'Chuyên gia nước',
        subtitle:
            'Tích lũy tổng ${RankAndAchievementConstants.water50LTarget} Lít nước',
        current: totalLiters,
        target: RankAndAchievementConstants.water50LTarget,
        rewardTickets: RankAndAchievementConstants.water50LReward,
        isClaimed: _profile.claimedAchievementIds.contains('ach_water_50l'),
        icon: Icons.water_drop_rounded,
        color: AppColors.waterBlue,
      ),
      AchievementStatus(
        id: 'ach_streak_30',
        title: 'Bền bỉ ${RankAndAchievementConstants.streak30Target} ngày',
        subtitle:
            'Duy trì chuỗi đạt chuẩn ${RankAndAchievementConstants.streak30Target} ngày',
        current: bestStreak,
        target: RankAndAchievementConstants.streak30Target,
        rewardTickets: RankAndAchievementConstants.streak30Reward,
        isClaimed: _profile.claimedAchievementIds.contains('ach_streak_30'),
        icon: Icons.emoji_events_rounded,
        color: AppColors.raritySR,
      ),
      AchievementStatus(
        id: 'ach_wardrobe_all',
        title: 'Tủ đồ 100%',
        subtitle: 'Sưu tầm đủ $catalogTotal/$catalogTotal ngoại trang',
        current: unlockedTotal,
        target: catalogTotal,
        rewardTickets: RankAndAchievementConstants.wardrobeAllReward,
        isClaimed: _profile.claimedAchievementIds.contains('ach_wardrobe_all'),
        icon: Icons.checkroom_rounded,
        color: AppColors.successSage,
      ),
    ];
  }

  int get unclaimedAchievementCount =>
      achievements.where((a) => a.canClaim).length;

  int get todayEyeRestCount => todayProgress.eyeRestCount;

  MissionState get dailyGoalMissionState {
    if (todayProgress.isGoalReached) return MissionState.claimed;
    if (todayWaterMl > 0) return MissionState.inProgress;
    return MissionState.notStarted;
  }

  MissionState get streakMissionState {
    if (todayProgress.isGoalReached &&
        _profile.streakDays >= HydrationConstants.streakBonusMinDays) {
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

  bool get canUndoToday => todayLogs.isNotEmpty;

  Future<void> saveCharacterSetup({
    required String name,
    required CharacterGender gender,
    required String baseHairId,
    required String baseHairColor,
    required String skinToneId,
  }) async {
    final cleanedName = name.trim().isEmpty
        ? ProfileDefaults.defaultCharacterName
        : (name.trim().length > HydrationConstants.maxCharacterNameLength
            ? name
                .trim()
                .substring(0, HydrationConstants.maxCharacterNameLength)
            : name.trim());

    _profile.characterName = cleanedName;
    _profile.characterGender = gender.id;
    _profile.baseHairId = baseHairId;
    _profile.baseHairColor = baseHairColor;
    _profile.skinToneId = skinToneId;
    _profile.hasCompletedCharacterSetup = true;
    _profile.hasSeenOnboarding = true;

    if (!_profile.unlockedItemIds.contains(ProfileDefaults.defaultOutfitId)) {
      _profile.unlockedItemIds.add(ProfileDefaults.defaultOutfitId);
    }
    if (!_profile.unlockedItemIds.contains(ProfileDefaults.defaultHairId)) {
      _profile.unlockedItemIds.add(ProfileDefaults.defaultHairId);
    }
    if (_profile.equippedOutfitId.isEmpty) {
      _profile.equippedOutfitId = ProfileDefaults.defaultOutfitId;
    }
    if (_profile.equippedHairId.isEmpty) {
      _profile.equippedHairId = ProfileDefaults.defaultHairId;
    }

    _speechBubble =
        'Chào mừng $cleanedName bắt đầu ngày làm việc! $cleanedName nhớ uống nước đều đặn nhé!';
    _reactionTick += 1;

    await _storage.saveUserProfile(_profile);
    _commitUiUpdate();
  }

  Future<void> markOnboardingSeen() async {
    if (_profile.hasSeenOnboarding) return;
    _profile.hasSeenOnboarding = true;
    await _storage.saveUserProfile(_profile);
    _commitUiUpdate();
  }

  Future<int> claimAchievementReward(String achievementId) async {
    final target = achievements.where((a) => a.id == achievementId).firstOrNull;
    if (target == null || !target.canClaim) return 0;

    _profile.claimedAchievementIds.add(target.id);
    _profile.gachaTickets += target.rewardTickets;
    _celebrationTick += 1;
    _reactionTick += 1;
    _speechBubble =
        'Chúc mừng $characterDisplayName nhận thành tựu "${target.title}" (+${target.rewardTickets} Vé Gacha)!';

    await _storage.saveUserProfile(_profile);
    _commitUiUpdate();
    return target.rewardTickets;
  }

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
        totalStyleScore >=
            RankAndAchievementConstants.speechHighlightMinStyleScore) {
      lines.add(
        'Bộ trang bị [$styleRankTitle] ($totalStyleScoređ) rất hợp với $name!',
      );
    }

    _speechBubble = lines[_random.nextInt(lines.length)];
    _reactionTick += 1;
    _commitUiUpdate();
  }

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
      id: '${now.microsecondsSinceEpoch}_${_random.nextInt(HydrationConstants.maxRandomLogSuffix)}',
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
    await _storage.saveWaterLogs(_waterLogs);
    await _storage.saveUserProfile(_profile);
    await _notifier.cancelNextUpcomingNotification(
      wakeUpHour: _profile.wakeUpHour,
      sleepHour: _profile.sleepHour,
      currentTime: now,
      disabledHours: _profile.disabledReminderHours.toSet(),
    );

    _commitUiUpdate();
    return grantedTickets;
  }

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

    await _storage.saveWaterLogs(_waterLogs);
    await _storage.saveUserProfile(_profile);
    _commitUiUpdate();
  }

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

    await _storage.saveWaterLogs(_waterLogs);
    await _storage.saveUserProfile(_profile);
    _commitUiUpdate();
  }

  Future<void> undoLastWater() async {
    final logs = todayLogs;
    if (logs.isEmpty) return;
    await deleteWaterLog(logs.first.id);
  }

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
    _recalculateHydrationStreak();

    int ticketDelta = 0;
    final goalEventId = 'goal_$todayStr';
    final streakEventId = 'streak_$todayStr';

    if (updatedSnap.isGoalReached) {
      ticketDelta += _grantOrRestoreReward(
        id: goalEventId,
        dateKey: todayStr,
        source: RewardSource.dailyGoal,
        tickets: HydrationConstants.dailyGoalRewardTickets,
        now: now,
      );
      if (_profile.streakDays >= HydrationConstants.streakBonusMinDays) {
        ticketDelta += _grantOrRestoreReward(
          id: streakEventId,
          dateKey: todayStr,
          source: RewardSource.streakBonus,
          tickets: HydrationConstants.streakBonusRewardTickets,
          now: now,
        );
      }
    } else {
      ticketDelta += _revokeRewardIfActive(goalEventId, now);
      ticketDelta += _revokeRewardIfActive(streakEventId, now);
    }

    return ticketDelta;
  }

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

    return 0;
  }

  int _revokeRewardIfActive(String id, DateTime now) {
    final idx = _profile.rewardEvents.indexWhere((e) => e.id == id);
    if (idx == -1) return 0;

    final existing = _profile.rewardEvents[idx];
    if (existing.revoked) return 0;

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
        tickets: HydrationConstants.eyeRestRewardTickets,
        now: now,
      );
      earnedTicket = added > 0;
      _speechBubble =
          'Đôi mắt đã thư giãn! Hoàn thành $newCount/$maxEyeRestPerDay phiên hôm nay (+1 Vé Gacha)!';
    } else {
      _speechBubble =
          'Mắt đã được nghỉ ngơi sảng khoái! (Đã nhận đủ $maxEyeRestPerDay/$maxEyeRestPerDay Vé nghỉ mắt hôm nay).';
    }

    _transientExpression = ChibiExpression.eyeRested;
    _reactionTick += 1;
    await _storage.saveUserProfile(_profile);
    _commitUiUpdate();
    return earnedTicket;
  }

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
        selectedRarity = Rarity.ssr;
        pityTriggered = true;
      } else {
        final int roll = _random.nextInt(GachaConstants.rollRangeMax);
        if (roll < GachaConstants.ssrDropPercent) {
          selectedRarity = Rarity.ssr;
        } else if (roll < GachaConstants.srCumulativeDropThreshold) {
          selectedRarity = Rarity.sr;
        } else {
          selectedRarity = Rarity.r;
        }

        if (count >= GachaConstants.multiRollCount &&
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
    if (_profile.gachaHistory.length > GachaConstants.maxHistoryEntries) {
      _profile.gachaHistory =
          _profile.gachaHistory.sublist(0, GachaConstants.maxHistoryEntries);
    }

    if (results.any((r) => r.item.rarity == Rarity.ssr)) {
      _transientExpression = ChibiExpression.ssrSurprise;
      _ssrSparkleTick += 1;
      _reactionTick += 1;
      _speechBubble = 'Chúc mừng! Bạn nhận được vật phẩm SSR quý hiếm!';
    }

    await _storage.saveUserProfile(_profile);
    _commitUiUpdate();
    return results;
  }

  Future<bool> exchangeIntimacyForTicket() async {
    if (_profile.intimacyPoints < ticketIntimacyCost) return false;
    _profile.intimacyPoints -= ticketIntimacyCost;
    _profile.gachaTickets += 1;
    _speechBubble = 'Đã đổi $ticketIntimacyCost Điểm thân mật lấy +1 Vé Gacha!';
    await _storage.saveUserProfile(_profile);
    _commitUiUpdate();
    return true;
  }

  Future<bool> redeemCostumeWithIntimacy(CostumeItem item) async {
    if (!item.isRedeemableWithIntimacy) return false;
    if (isUnlocked(item.id)) return false;
    if (_profile.intimacyPoints < item.shopIntimacyCost) return false;

    _profile.intimacyPoints -= item.shopIntimacyCost;
    _profile.unlockedItemIds.add(item.id);
    await equipItem(item);
    return true;
  }

  Future<bool> unlockOrEquipDesk(DeskBackgroundItem desk) async {
    final isOwned = _profile.unlockedDeskIds.contains(desk.id);
    if (!isOwned) {
      if (_profile.intimacyPoints < desk.intimacyCost) return false;
      _profile.intimacyPoints -= desk.intimacyCost;
      _profile.unlockedDeskIds.add(desk.id);
    }
    _profile.equippedDeskId = desk.id;
    _speechBubble = 'Đã chuyển góc làm việc sang "${desk.name}"!';
    await _storage.saveUserProfile(_profile);
    _commitUiUpdate();
    return true;
  }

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
          _speechBubble =
              '$characterDisplayName đã tháo phụ kiện "${item.name}".';
          _reactionTick += 1;
          await _storage.saveUserProfile(_profile);
          _commitUiUpdate();
          return;
        }
        _profile.equippedAccessoryId = item.id;
        break;
    }

    _speechBubble =
        'Bộ "${item.name}" giúp $characterDisplayName đạt danh hiệu [$styleRankTitle]!';
    _reactionTick += 1;
    await _storage.saveUserProfile(_profile);
    _commitUiUpdate();
  }

  List<DailyWaterStat> getRecentDaysStats(int days) {
    final safeDays = days.clamp(1, StatsConstants.maxStatsDaysClamp);
    final now = _clock();
    final today = DateTime(now.year, now.month, now.day);
    final List<DailyWaterStat> stats = [];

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

  List<DailyWaterStat> getLast7DaysStats() =>
      getRecentDaysStats(StatsConstants.daysInWeek);
  List<DailyWaterStat> getLast30DaysStats() =>
      getRecentDaysStats(StatsConstants.daysInMonthWindow);
  List<DailyWaterStat> getLast90DaysStats() =>
      getRecentDaysStats(StatsConstants.daysInQuarterWindow);

  List<PeriodWaterBucket> getWeeklyBucketsForDays(int days) {
    final daily = getRecentDaysStats(days);
    final List<PeriodWaterBucket> buckets = [];
    for (int start = 0;
        start < daily.length;
        start += StatsConstants.daysInWeek) {
      final end = (start + StatsConstants.daysInWeek < daily.length)
          ? start + StatsConstants.daysInWeek
          : daily.length;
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

  DailyProgress? getDailyProgressByKey(String dateKey) =>
      _profile.dailyHistory[dateKey];

  Future<void> updateSmartSettings({
    required double weightKg,
    required int wakeUpHour,
    required int sleepHour,
  }) async {
    final newGoalMl = (weightKg * HydrationConstants.mlPerKg).round();
    _profile.weightKg = weightKg;
    _profile.dailyGoalMl = newGoalMl;
    _profile.wakeUpHour = wakeUpHour;
    _profile.sleepHour = sleepHour;

    final todayStr = _formatDate(_clock());
    _profile.dailyHistory[todayStr] = todayProgress.copyWith(goalMl: newGoalMl);
    _syncTodayWaterAndRewards();

    await _storage.saveUserProfile(_profile);
    await _notifier.requestPermissions();
    await _notifier.scheduleDailyReminders(
      wakeUpHour: wakeUpHour,
      sleepHour: sleepHour,
      currentTime: _clock(),
      disabledHours: _profile.disabledReminderHours.toSet(),
      includeEyeRestHint: _profile.eyeRestReminderEnabled,
    );
    _commitUiUpdate();
  }

  Future<NotificationPermissionStatus> getNotificationStatus() =>
      _notifier.getPermissionStatus();

  Future<bool> requestNotificationPermissions({
    bool requestExactAlarm = false,
  }) async {
    final granted = await _notifier.requestPermissions(
      requestExactAlarm: requestExactAlarm,
    );
    if (granted) {
      await _notifier.scheduleDailyReminders(
        wakeUpHour: _profile.wakeUpHour,
        sleepHour: _profile.sleepHour,
        currentTime: _clock(),
        disabledHours: _profile.disabledReminderHours.toSet(),
        includeEyeRestHint: _profile.eyeRestReminderEnabled,
      );
    }
    return granted;
  }

  Future<bool> sendTestNotification({bool delayed = false}) =>
      _notifier.sendTestNotification(delayed: delayed);

  Future<void> updateNotificationSchedule({
    required List<int> disabledHours,
    required bool eyeRestReminderEnabled,
  }) async {
    _profile.disabledReminderHours = List<int>.from(disabledHours)..sort();
    _profile.eyeRestReminderEnabled = eyeRestReminderEnabled;

    await _storage.saveUserProfile(_profile);
    await _notifier.requestPermissions();
    await _notifier.scheduleDailyReminders(
      wakeUpHour: _profile.wakeUpHour,
      sleepHour: _profile.sleepHour,
      currentTime: _clock(),
      disabledHours: _profile.disabledReminderHours.toSet(),
      includeEyeRestHint: _profile.eyeRestReminderEnabled,
    );
    _commitUiUpdate();
  }

  int _calculateWaterForDate(DateTime date) {
    return _waterLogs
        .where(
          (log) =>
              log.timestamp.year == date.year &&
              log.timestamp.month == date.month &&
              log.timestamp.day == date.day,
        )
        .fold(0, (sum, log) => sum + log.amountMl);
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(ProfileDefaults.datePadWidth, '0')}-${date.day.toString().padLeft(ProfileDefaults.datePadWidth, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    Widget activeHome;
    if (widget.homeOverride != null) {
      activeHome = widget.homeOverride!;
    } else if (_splashActive) {
      activeHome = MizubiSplashScreen(
        onFinished: () {
          if (mounted) {
            setState(() => _splashActive = false);
          }
        },
      );
    } else if (widget.showSplash &&
        !_profile.hasSeenOnboarding &&
        !_profile.hasCompletedCharacterSetup) {
      activeHome = const OnboardingScreen();
    } else if (!_profile.hasCompletedCharacterSetup) {
      activeHome = const CharacterSetupScreen();
    } else {
      activeHome = const MainNavigationScreen();
    }

    return _MizubiScope(
      state: this,
      version: _stateVersion,
      child: MaterialApp(
        title: 'Mizubi - Uống Nước & Chibi',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.buildLightTheme(),
        home: activeHome,
      ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _screens = [
    HomeScreen(),
    GachaScreen(),
    WardrobeScreen(),
    StatsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final gachaTickets = MizubiApp.of(context).profile.gachaTickets;

    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: AppColors.kraftBrown.withAlpha(150),
              width: 1,
            ),
          ),
        ),
        child: NavigationBar(
          backgroundColor: AppColors.paperCard,
          indicatorColor: AppColors.amberGold.withAlpha(55),
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.water_drop_outlined),
              selectedIcon: Icon(
                Icons.water_drop,
                color: AppColors.inkBlue,
              ),
              label: 'Trang chủ',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: gachaTickets > 0,
                backgroundColor: AppColors.amberGold,
                textColor: AppColors.charcoal,
                label: Text('$gachaTickets'),
                child: const Icon(Icons.auto_awesome_outlined),
              ),
              selectedIcon: Badge(
                isLabelVisible: gachaTickets > 0,
                backgroundColor: AppColors.amberGold,
                textColor: AppColors.charcoal,
                label: Text('$gachaTickets'),
                child: const Icon(
                  Icons.auto_awesome,
                  color: AppColors.inkBlue,
                ),
              ),
              label: 'Gacha',
            ),
            const NavigationDestination(
              icon: Icon(Icons.checkroom_outlined),
              selectedIcon: Icon(
                Icons.checkroom,
                color: AppColors.inkBlue,
              ),
              label: 'Phòng đồ',
            ),
            const NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(
                Icons.bar_chart,
                color: AppColors.inkBlue,
              ),
              label: 'Thống kê',
            ),
            const NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(
                Icons.settings,
                color: AppColors.inkBlue,
              ),
              label: 'Cài đặt',
            ),
          ],
        ),
      ),
    );
  }
}
