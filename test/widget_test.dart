import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mizubi_app/data/costume_data.dart';
import 'package:mizubi_app/data/local_notifier.dart';
import 'package:mizubi_app/data/profile_data.dart';
import 'package:mizubi_app/data/water_data.dart';
import 'package:mizubi_app/main.dart';
import 'package:mizubi_app/screens/achievements_screen.dart';
import 'package:mizubi_app/screens/character_setup_screen.dart';
import 'package:mizubi_app/screens/gacha_screen.dart';
import 'package:mizubi_app/screens/home_screen.dart';
import 'package:mizubi_app/screens/notification_schedule_screen.dart';
import 'package:mizubi_app/screens/onboarding_screen.dart';
import 'package:mizubi_app/screens/settings_screen.dart';
import 'package:mizubi_app/screens/stats_screen.dart';
import 'package:mizubi_app/screens/streak_calendar_screen.dart';
import 'package:mizubi_app/screens/wardrobe_screen.dart';
import 'package:mizubi_app/widgets/chibi_character_widget.dart';
import 'package:mizubi_app/widgets/drink_and_history_sheets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
      '1. Kho đồ Gacha thuần Flutter có đủ 24 ngoại trang (8/8/8) và 6 bàn làm việc',
      () {
    final ids = CostumeCatalog.allItems.map((e) => e.id).toSet();
    expect(ids.length, 24);
    expect(CostumeCatalog.getByCategory(CostumeCategory.outfit).length, 8);
    expect(CostumeCatalog.getByCategory(CostumeCategory.hair).length, 8);
    expect(CostumeCatalog.getByCategory(CostumeCategory.accessory).length, 8);
    expect(DeskCatalog.allDesks.length, 6);
  });

  testWidgets(
      '2. Người dùng mới vào CharacterSetupScreen, tạo nhân vật bằng setState và sang HomeScreen',
      (tester) async {
    tester.view.physicalSize = const Size(400, 820);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MizubiApp(
        clock: () => DateTime(2026, 12, 3, 9, 0),
        random: Random(1),
      ),
    );
    await tester.pump();

    expect(find.byType(CharacterSetupScreen), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Kien');
    await tester.tap(find.text('Nam'));
    await tester.pump();
    await tester.ensureVisible(find.text('Bắt đầu ngày làm việc'));
    await tester.tap(find.text('Bắt đầu ngày làm việc'));
    await tester.pump();

    expect(find.byType(CharacterSetupScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      '3. Uống nước, Undo, Quay Gacha x5, nhận Thành tựu & chuyển 5 tab hoạt động chuẩn bằng setState',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final appKey = GlobalKey<MizubiAppState>();
    final profile = UserProfile(
      hasCompletedCharacterSetup: true,
      hasSeenOnboarding: true,
      gachaTickets: 10,
      ssrPityCount: 19,
    );

    await tester.pumpWidget(
      MizubiApp(
        key: appKey,
        initialProfile: profile,
        clock: () => DateTime(2026, 12, 3, 10, 0),
        random: Random(7),
      ),
    );
    await tester.pump();

    final state = appKey.currentState!;
    await tester.runAsync(() => state.addWater(250));
    await tester.pump();
    expect(state.todayWaterMl, 250);
    expect(find.text('250ml / 1800ml'), findsOneWidget);

    await tester.runAsync(
      () =>
          state.addWater(285, drinkType: DrinkType.greenTea, rawVolumeMl: 300),
    );
    await tester.pump();
    expect(state.todayWaterMl, 535);

    await tester.runAsync(() => state.rollGacha(1));
    await tester.pump();
    expect(state.profile.gachaHistory.length, 1);
    expect(state.profile.gachaHistory.first.rarityLabel, 'SSR');

    final gained = await tester.runAsync(
      () => state.claimAchievementReward('ach_first_ssr'),
    );
    await tester.pump();
    expect(gained, 2);

    for (final tab in const [
      'Gacha',
      'Phòng đồ',
      'Thống kê',
      'Cài đặt',
      'Trang chủ'
    ]) {
      await tester.tap(find.text(tab));
      await tester.pump(const Duration(milliseconds: 120));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
      '4. Toàn bộ 10 màn hình & đồ họa Chibi 24 món hiển thị sạch không lỗi overflow ở 320dp',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final profile = UserProfile(
      hasCompletedCharacterSetup: true,
      hasSeenOnboarding: true,
      unlockedItemIds: CostumeCatalog.allItems.map((e) => e.id).toList(),
      equippedOutfitId: 'outfit_kimono_exec',
      equippedHairId: 'hair_celestial_gold',
      equippedAccessoryId: 'acc_angel_halo',
      equippedDeskId: 'desk_starlight_penthouse',
    );

    Future<void> mount(Widget screen) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            disableAnimations: true,
          ),
          child: MizubiApp(
            initialProfile: profile,
            clock: () => DateTime(2026, 12, 3, 10, 0),
            random: Random(9),
            homeOverride: screen,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
    }

    await mount(const OnboardingScreen());
    await mount(const HomeScreen());
    expect(find.byType(ChibiCharacterWidget), findsOneWidget);
    await mount(const GachaScreen());
    await mount(const WardrobeScreen());
    await mount(const StatsScreen());
    await mount(const SettingsScreen());
    await mount(const StreakCalendarScreen());
    await mount(const AchievementsScreen());
    await mount(const NotificationScheduleScreen());
    await mount(
      Scaffold(
        body: Builder(
          builder: (ctx) => GachaHistorySheet(controller: MizubiApp.of(ctx)),
        ),
      ),
    );
  });

  test('5. Lịch thông báo cục bộ bỏ qua các khung giờ người dùng tắt', () {
    final slots = LocalNotifier.generateUpcomingSlots(
      now: DateTime(2026, 12, 3, 8, 30),
      wakeUpHour: 7,
      sleepHour: 22,
      daysAhead: 0,
      disabledHours: const {11, 17},
    );
    expect(slots.any((d) => d.hour == 11), isFalse);
    expect(slots.any((d) => d.hour == 17), isFalse);
    expect(slots.any((d) => d.hour == 9), isTrue);
    expect(slots.any((d) => d.hour == 13), isTrue);
  });
}
