class HydrationConstants {
  static const int mlPerKg = 30;
  static const double defaultWeightKg = 60.0;
  static const double minWeightKg = 30.0;
  static const double maxWeightKg = 200.0;
  static const int defaultDailyGoalMl = 1800;
  static const int defaultPresetMl = 250;
  static const List<int> quickDrinkPresetsMl = [100, 250, 350, 500];

  static const double customDrinkDefaultMl = 300.0;
  static const double customDrinkMinMl = 50.0;
  static const double customDrinkMaxMl = 750.0;
  static const int customDrinkDivisions = 70;
  static const List<int> customDrinkPresetsMl = [150, 250, 350, 500, 700];

  static const int mlPerLiter = 1000;
  static const int percentMultiplier = 100;

  static const double dehydratedRatioThreshold = 0.4;
  static const double focusedRatioThreshold = 0.8;
  static const double goalReachedRatioThreshold = 1.0;

  static const double excessReviewMultiplier = 1.5;
  static const int urgentExcessMultiplier = 2;
  static const int urgentAbsoluteMlThreshold = 5000;

  static const double factorWater = 1.0;
  static const double factorGreenTea = 0.95;
  static const double factorJuice = 0.90;
  static const double factorMilk = 0.88;
  static const double factorCoffee = 0.80;
  static const double factorElectrolyte = 1.0;

  static const int maxNoteLength = 32;
  static const int maxCharacterNameLength = 16;

  static const int eyeRestDurationSeconds = 20;
  static const int eyeRestIntervalMinutes = 20;
  static const int eyeRestDistanceMeters = 6;
  static const int maxEyeRestPerDay = 3;
  static const int eyeRestRewardTickets = 1;

  static const int dailyGoalRewardTickets = 1;
  static const int streakBonusMinDays = 2;
  static const int streakBonusRewardTickets = 1;
  static const int initialCheckInDays = 1;
  static const int maxRandomLogSuffix = 9999;
}

class GachaConstants {
  static const int initialTickets = 3;
  static const int singleRollCount = 1;
  static const int multiRollCount = 5;
  static const int ssrPityLimit = 20;
  static const int ticketIntimacyCost = 50;

  static const int rollRangeMax = 100;
  static const int ssrDropPercent = 7;
  static const int srDropPercent = 28;
  static const int rDropPercent = 65;
  static const int srCumulativeDropThreshold = ssrDropPercent + srDropPercent;

  static const int maxHistoryEntries = 60;
  static const int styleScoreStatMultiplier = 2;
  static const int maxStatBars = 5;

  static const int duplicatePointsR = 10;
  static const int duplicatePointsSR = 30;
  static const int duplicatePointsSSR = 100;

  static const int shopCostR = 60;
  static const int shopCostSR = 150;
  static const int notRedeemableCost = 0;

  static const int maxMissingPointsClamp = 9999;
  static const int raritySortRankSsr = 0;
  static const int raritySortRankSr = 1;
  static const int raritySortRankR = 2;
  static const int wardrobeCategoryTabCount = 3;
}

class ScheduleConstants {
  static const int defaultWakeUpHour = 7;
  static const int defaultSleepHour = 22;
  static const int reminderIntervalHours = 2;
  static const int defaultScheduleDaysAhead = 2;
  static const int cancelLookaheadDays = 1;
  static const int cancelWindowMinutes = 120;
  static const int hoursPerDay = 24;

  static const int notificationIdMonthFactor = 10000;
  static const int notificationIdDayFactor = 100;
  static const int vietnamUtcOffsetHours = 7;

  static const int morningStartEndHour = 9;
  static const int midMorningEndHour = 11;
  static const int lunchEndHour = 13;
  static const int earlyAfternoonEndHour = 15;
  static const int lateAfternoonEndHour = 17;
  static const int eveningEndHour = 19;
}

class StatsConstants {
  static const int daysInWeek = 7;
  static const int daysInMonthWindow = 30;
  static const int daysInQuarterWindow = 90;
  static const int maxStatsDaysClamp = 365;

  static const int highVolumeThresholdMl = 3500;
  static const double highVolumeYInterval = 1000.0;
  static const double normalYInterval = 500.0;
  static const double minChartMaxY = 2500.0;
  static const double chartTopPaddingFactor = 1.18;
  static const int monthLabelStep = 6;
  static const int quarterLabelStep = 3;
  static const int chartDashLength = 6;
  static const int chartDashGap = 4;
  static const double chartBarWidthWeek = 20.0;
  static const double chartBarWidthMonth = 5.5;
  static const double chartBarWidthQuarter = 12.0;
  static const double chartBarRadiusWeek = 6.0;
  static const double chartBarRadiusMonth = 3.0;
  static const double chartBarRadiusQuarter = 5.0;
}

class RankAndAchievementConstants {
  static const int rankTier1Level = 1;
  static const int rankTier2Level = 2;
  static const int rankTier3Level = 3;
  static const int rankTier4Level = 4;
  static const int rankTier5Level = 5;

  static const int rankTier1Score = 0;
  static const int rankTier2Score = 45;
  static const int rankTier3Score = 65;
  static const int rankTier4Score = 85;
  static const int rankTier5Score = 104;

  static const int speechHighlightMinStyleScore = rankTier3Score;

  static const int streak7Target = 7;
  static const int streak7Reward = 2;
  static const int eyeRest15Target = 15;
  static const int eyeRest15Reward = 2;
  static const int firstSsrTarget = 1;
  static const int firstSsrReward = 2;
  static const int water50LTarget = 50;
  static const int water50LReward = 2;
  static const int streak30Target = 30;
  static const int streak30Reward = 5;
  static const int wardrobeAllReward = 5;
}

class AppDurations {
  static const Duration splashScreen = Duration(milliseconds: 1400);
  static const Duration onboardingDot = Duration(milliseconds: 200);
  static const Duration onboardingPageTransition = Duration(milliseconds: 260);
  static const Duration periodSelectorSwitch = Duration(milliseconds: 160);
  static const Duration hydrationRingAnimation = Duration(milliseconds: 500);
  static const Duration snackBarShort = Duration(seconds: 2);
  static const Duration eyeRestTick = Duration(seconds: 1);

  static const Duration gachaRevealStep = Duration(milliseconds: 260);
  static const Duration gachaRevealOpacity = Duration(milliseconds: 220);
  static const Duration gachaRevealScale = Duration(milliseconds: 240);

  static const Duration chibiAmbientCycle = Duration(milliseconds: 4400);
  static const Duration chibiPulse = Duration(milliseconds: 210);
  static const Duration chibiBurst = Duration(milliseconds: 700);
  static const Duration chibiWaterFill = Duration(milliseconds: 420);
}

class AppLayout {
  static const double compactHomeWidth = 340.0;
  static const double compactSettingsWidth = 310.0;
  static const double compactGachaButtonsWidth = 290.0;
  static const double compactWardrobeWidth = 380.0;

  static const double largeTextScaleThreshold = 1.25;
  static const double extraLargeTextScaleThreshold = 1.3;

  static const int wardrobeGridColumnsCompact = 2;
  static const int wardrobeGridColumnsWide = 3;
  static const double wardrobeCardAspectCompact = 0.86;
  static const double wardrobeCardAspectWide = 0.72;

  static const double historySheetInitialSize = 0.78;
  static const double historySheetMinSize = 0.45;
  static const double historySheetMaxSize = 0.92;

  static const double minTouchTarget = 48.0;
  static const double navigationBarHeight = 68.0;
  static const double homeAppBarHeight = 64.0;
  static const double wardrobeAppBarHeight = 74.0;
  static const double primaryButtonHeight = 52.0;

  static const double cardRadius = 14.0;
  static const double controlRadius = 12.0;
  static const double dialogRadius = 16.0;
  static const double sheetTopRadius = 20.0;
  static const double pillRadius = 10.0;

  static const double chibiDefaultHeight = 250.0;
  static const double chibiWaterFillMaxRatio = 0.20;
  static const double chibiBlinkStart = 0.935;
  static const double chibiBlinkMid = 0.96;
  static const double chibiBlinkEnd = 0.985;
  static const double chibiBangSwayAmplitude = 1.1;
  static const double chibiPulseScaleBoost = 0.036;

  static const double gachaHiddenOpacity = 0.15;
  static const double gachaHiddenScale = 0.94;
  static const double hydrationRingStrokeWidth = 7.0;
  static const double hydrationRingPadding = 10.0;
}

class ProfileDefaults {
  static const String defaultCharacterName = 'Đồng nghiệp mới';
  static const String defaultOutfitId = 'outfit_intern_shirt';
  static const String defaultHairId = 'hair_neat_black';
  static const String defaultDeskId = 'desk_cozy_wood';
  static const String defaultFemaleBaseHairId = 'hair_f_long';
  static const String defaultMaleBaseHairId = 'hair_m_parted';
  static const String defaultHairColorId = 'navy';
  static const String defaultSkinToneId = 'fair';
  static const int datePadWidth = 2;
}

class AppInfo {
  static const String versionLabel = 'v1.1.0';
}
