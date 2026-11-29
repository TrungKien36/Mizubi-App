import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:chibi_office_hydration/controllers/app_controller.dart';
import 'package:chibi_office_hydration/main.dart';
import 'package:chibi_office_hydration/models/costume_item.dart';
import 'package:chibi_office_hydration/models/user_profile.dart';
import 'package:chibi_office_hydration/models/water_log.dart';
import 'package:chibi_office_hydration/services/notification_service.dart';
import 'package:chibi_office_hydration/views/achievements_view.dart';
import 'package:chibi_office_hydration/views/app_theme.dart';
import 'package:chibi_office_hydration/views/character_setup_view.dart';
import 'package:chibi_office_hydration/views/chibi_character_widget.dart';
import 'package:chibi_office_hydration/views/custom_drink_sheet.dart';
import 'package:chibi_office_hydration/views/gacha_view.dart';
import 'package:chibi_office_hydration/views/home_view.dart';
import 'package:chibi_office_hydration/views/notification_schedule_view.dart';
import 'package:chibi_office_hydration/views/onboarding_view.dart';
import 'package:chibi_office_hydration/views/settings_view.dart';
import 'package:chibi_office_hydration/views/stats_view.dart';
import 'package:chibi_office_hydration/views/streak_calendar_view.dart';
import 'package:chibi_office_hydration/views/wardrobe_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('1. Danh mục vật phẩm có ID duy nhất, đủ 4 chỉ số và mô tả nhất quán',
      () {
    final ids = CostumeCatalog.allItems.map((e) => e.id).toSet();
    expect(ids.length, CostumeCatalog.allItems.length);
    for (final item in CostumeCatalog.allItems) {
      expect(item.stats.length, ItemStat.values.length);
    }
    final crown = CostumeCatalog.getById('acc_royal_crown');
    expect(crown.description.contains('30 ngày'), isFalse);
  });

  test(
      '2. Streak chỉ tăng khi đạt mục tiêu nước, tách biệt với Check-in mở app',
      () async {
    DateTime fakeNow = DateTime(2026, 11, 10, 9, 0);
    final controller = AppController(
      clock: () => fakeNow,
      random: Random(42),
    );
    await controller.initApp();

    // Ngày 1 chỉ mở app, chưa uống đủ nước -> checkInDays = 1, streakDays = 0
    expect(controller.profile.checkInDays, 1);
    expect(controller.profile.streakDays, 0);
    final initialTickets = controller.profile.gachaTickets;

    // Sang Ngày 2 chỉ mở app -> checkInDays tăng lên 2, nhưng streakDays vẫn = 0 và không được thưởng vé
    fakeNow = DateTime(2026, 11, 11, 9, 0);
    await controller.syncDailyState();
    expect(controller.profile.checkInDays, 2);
    expect(controller.profile.streakDays, 0);
    expect(controller.profile.gachaTickets, initialTickets);

    // Ngày 2 uống đủ 1800ml -> đạt mục tiêu ngày đầu tiên -> streakDays = 1, +1 vé mục tiêu
    final grantedDay2 = await controller.addWater(1800);
    expect(grantedDay2, 1);
    expect(controller.profile.streakDays, 1);
    expect(controller.profile.gachaTickets, initialTickets + 1);

    // Sang Ngày 3 mở app buổi sáng -> streakDays vẫn giữ 1 từ hôm qua, chưa tăng lên 2
    fakeNow = DateTime(2026, 11, 12, 8, 30);
    await controller.syncDailyState();
    expect(controller.profile.checkInDays, 3);
    expect(controller.profile.streakDays, 1);

    // Ngày 3 uống đủ 1800ml -> streakDays tăng lên 2, nhận +2 vé (1 vé mục tiêu + 1 vé giữ chuỗi)
    final grantedDay3 = await controller.addWater(1800);
    expect(grantedDay3, 2);
    expect(controller.profile.streakDays, 2);
    expect(controller.profile.gachaTickets, initialTickets + 3);
  });

  test(
      '3. Undo dưới mức mục tiêu thu hồi vé thưởng và chống farm vé khi uống lại',
      () async {
    final fakeNow = DateTime(2026, 11, 15, 10, 0);
    final controller = AppController(
      clock: () => fakeNow,
      random: Random(7),
    );
    await controller.initApp();
    final startTickets = controller.profile.gachaTickets;

    // Uống đạt 100% mục tiêu (1800ml) -> nhận +1 vé
    await controller.addWater(1800);
    expect(controller.profile.gachaTickets, startTickets + 1);
    expect(controller.dailyGoalMissionState, MissionState.claimed);
    expect(controller.profile.streakDays, 1);

    // Bấm Undo -> nước về 0ml, vé mục tiêu bị thu hồi, streak về 0
    await controller.undoLastWater();
    expect(controller.todayWaterMl, 0);
    expect(controller.profile.gachaTickets, startTickets);
    expect(controller.dailyGoalMissionState, MissionState.notStarted);
    expect(controller.profile.streakDays, 0);

    // Uống lại 1800ml -> khôi phục đúng +1 vé, lặp lại Undo & uống không bao giờ vượt quá +1 vé
    await controller.addWater(1800);
    expect(controller.profile.gachaTickets, startTickets + 1);
    await controller.undoLastWater();
    await controller.addWater(1800);
    expect(controller.profile.gachaTickets, startTickets + 1);
  });

  test(
      '4. Đổi cân nặng/mục tiêu nước không làm thay đổi đánh giá các ngày quá khứ',
      () async {
    DateTime fakeNow = DateTime(2026, 11, 18, 14, 0);
    final controller = AppController(
      clock: () => fakeNow,
      random: Random(1),
    );
    await controller.initApp();

    // Ngày 18/11: mục tiêu 1800ml, uống 1800ml -> đạt chuẩn
    await controller.addWater(1800);
    expect(controller.todayProgress.isGoalReached, isTrue);

    // Sang ngày 19/11: đổi cân nặng lên 90kg -> mục tiêu mới 2700ml
    fakeNow = DateTime(2026, 11, 19, 9, 0);
    await controller.syncDailyState();
    await controller.updateSmartSettings(
      weightKg: 90,
      wakeUpHour: 7,
      sleepHour: 22,
    );
    expect(controller.todayGoalMl, 2700);

    // Kiểm tra thống kê 7 ngày: ngày 18/11 vẫn giữ goalMl = 1800 và isGoalReached = true
    final stats = controller.getLast7DaysStats();
    final day18 = stats.firstWhere((s) => s.dateKey == '2026-11-18');
    final day19 = stats.firstWhere((s) => s.dateKey == '2026-11-19');
    expect(day18.goalMl, 1800);
    expect(day18.isGoalReached, isTrue);
    expect(day19.goalMl, 2700);
  });

  test(
      '5. Nghỉ mắt 20 giây giới hạn tối đa 3 vé/ngày và cập nhật trạng thái nhiệm vụ',
      () async {
    final fakeNow = DateTime(2026, 11, 20, 15, 0);
    final controller = AppController(
      clock: () => fakeNow,
      random: Random(3),
    );
    await controller.initApp();
    final startTickets = controller.profile.gachaTickets;

    expect(controller.eyeRestMissionState, MissionState.notStarted);

    // Phiên 1 & 2 -> inProgress, mỗi phiên +1 vé
    expect(await controller.completeEyeRest(), isTrue);
    expect(controller.eyeRestMissionState, MissionState.inProgress);
    expect(await controller.completeEyeRest(), isTrue);

    // Phiên 3 -> claimed (3/3), +1 vé
    expect(await controller.completeEyeRest(), isTrue);
    expect(controller.eyeRestMissionState, MissionState.claimed);
    expect(controller.profile.gachaTickets, startTickets + 3);

    // Phiên 4 trong cùng ngày -> không cộng thêm vé
    expect(await controller.completeEyeRest(), isFalse);
    expect(controller.profile.gachaTickets, startTickets + 3);
  });

  test(
      '6. Gacha bảo đảm Roll x5 có SR+, bảo hiểm Pity 20 lượt ra SSR và tiêu Điểm thân mật',
      () async {
    final fakeNow = DateTime(2026, 11, 20, 16, 0);
    final controller = AppController(
      clock: () => fakeNow,
      random: Random(99),
    );
    await controller.initApp();

    // Cấp vé để test Roll x5 và Pity 20 lượt
    controller.profile.gachaTickets = 25;

    final batch5 = await controller.rollGacha(5);
    expect(batch5.length, 5);
    expect(
      batch5.any(
          (r) => r.item.rarity == Rarity.sr || r.item.rarity == Rarity.ssr),
      isTrue,
    );

    // Đặt pity = 19 rồi roll 1 lượt -> chắc chắn nổ bảo hiểm SSR
    controller.profile.ssrPityCount = 19;
    final pityRoll = await controller.rollGacha(1);
    expect(pityRoll.single.item.rarity, Rarity.ssr);
    expect(pityRoll.single.wasPityTriggered, isTrue);
    expect(controller.profile.ssrPityCount, 0);

    // Test Cửa hàng Thân mật: đổi điểm lấy vé và mở khóa bàn làm việc
    controller.profile.intimacyPoints = 200;
    final ticketsBefore = controller.profile.gachaTickets;
    expect(await controller.exchangeIntimacyForTicket(), isTrue);
    expect(controller.profile.gachaTickets, ticketsBefore + 1);
    expect(controller.profile.intimacyPoints, 150);

    final sunsetDesk = DeskCatalog.getById('desk_sunset_window');
    expect(await controller.unlockOrEquipDesk(sunsetDesk), isTrue);
    expect(controller.equippedDesk.id, 'desk_sunset_window');
    expect(controller.profile.intimacyPoints, 90);
  });

  test(
      '7. Thông báo one-shot tách ID theo ngày và không hủy nhầm lịch sáng hôm sau khi uống sau 22:00',
      () {
    // Lúc 13:30 ngày 20/11 -> hủy mốc 14:00 ngày 20/11 (ID 112014), khác với 14:00 ngày 21/11 (ID 112114)
    final afternoon = DateTime(2026, 11, 20, 13, 30);
    final slotToCancel = NotificationService.findNextSlotToCancelOnDrink(
      now: afternoon,
      wakeUpHour: 7,
      sleepHour: 22,
    );
    expect(slotToCancel, DateTime(2026, 11, 20, 15, 0));
    final todayId = NotificationService.buildSlotNotificationId(slotToCancel!);
    final tomorrowId = NotificationService.buildSlotNotificationId(
      DateTime(2026, 11, 21, 15, 0),
    );
    expect(todayId == tomorrowId, isFalse);

    // Lúc 22:30 tối (sau giờ ngủ 22:00) -> không hủy mốc 07:00 sáng hôm sau
    final lateNight = DateTime(2026, 11, 20, 22, 30);
    final lateCancel = NotificationService.findNextSlotToCancelOnDrink(
      now: lateNight,
      wakeUpHour: 7,
      sleepHour: 22,
    );
    expect(lateCancel, isNull);
  });

  test(
      '8. Cảnh báo lượng nước bất thường ưu tiên kiểm tra dữ liệu thay vì trạng thái vui vẻ',
      () async {
    final fakeNow = DateTime(2026, 11, 20, 16, 0);
    final controller = AppController(
      clock: () => fakeNow,
      random: Random(11),
    );
    await controller.initApp();

    expect(controller.hydrationAlertLevel, HydrationAlertLevel.none);
    expect(controller.hydrationAlertFor(3000), HydrationAlertLevel.review);

    await controller.addWater(6000);
    expect(controller.hydrationAlertLevel, HydrationAlertLevel.urgent);
    expect(controller.characterMood, 'Cần kiểm tra');
  });

  test(
      '9. 6 trạng thái biểu cảm Chibi chuyển đổi chính xác theo nước, nghỉ mắt và SSR',
      () async {
    final fakeNow = DateTime(2026, 11, 25, 10, 0);
    final controller = AppController(
      clock: () => fakeNow,
      random: Random(5),
    );
    await controller.initApp();

    // Thiếu nước (< 40%)
    expect(controller.activeExpression, ChibiExpression.dehydrated);

    // Nghỉ mắt xong -> biểu cảm thư giãn
    await controller.completeEyeRest();
    expect(controller.activeExpression, ChibiExpression.eyeRested);

    // Uống nước vào vùng 40%-80% -> tập trung (focused)
    await controller.addWater(900);
    expect(controller.activeExpression, ChibiExpression.focused);

    // Đạt mục tiêu (> 80%) -> vui vẻ (hydrated)
    await controller.addWater(900);
    expect(controller.activeExpression, ChibiExpression.hydrated);

    // Quay trúng SSR -> bất ngờ SSR
    controller.profile.gachaTickets = 2;
    controller.profile.ssrPityCount = 19;
    await controller.rollGacha(1);
    expect(controller.activeExpression, ChibiExpression.ssrSurprise);

    // Uống quá nhiều -> ưu tiên biểu cảm lo lắng nhẹ (worried)
    await controller.addWater(2000);
    expect(controller.activeExpression, ChibiExpression.worried);
  });

  testWidgets(
      '10. 5 màn hình hiển thị gọn gàng không lỗi overflow ở màn hình nhỏ 320dp & chữ lớn',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final controller = AppController(
      clock: () => DateTime(2026, 11, 25, 11, 0),
      random: Random(10),
    );
    await tester.runAsync(() => controller.initApp());

    Future<void> mountScreen(Widget screen) async {
      await tester.pumpWidget(
        ChangeNotifierProvider<AppController>.value(
          value: controller,
          child: MaterialApp(
            theme: AppTheme.buildLightTheme(useGoogleFonts: false),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                disableAnimations: true,
                textScaler: const TextScaler.linear(1.25),
              ),
              child: child!,
            ),
            home: screen,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
    }

    await mountScreen(const HomeView());
    expect(find.text('Uống nước (+250ml)'), findsOneWidget);

    await mountScreen(const GachaView());
    expect(find.textContaining('Bảo hiểm SSR'), findsOneWidget);

    await mountScreen(const WardrobeView());
    expect(find.text('Phòng Trang Bị'), findsOneWidget);

    await mountScreen(const StatsView());
    expect(find.text('Thống Kê 7 Ngày'), findsOneWidget);

    await mountScreen(const SettingsView());
    expect(find.text('Cài Đặt Thông Minh'), findsOneWidget);
  });

  testWidgets(
      '11. Người dùng mới thấy CharacterSetupView, lưu lựa chọn thành công và mở lại app vào thẳng Trang chủ',
      (tester) async {
    tester.view.physicalSize = const Size(400, 820);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final controller1 = AppController(
      clock: () => DateTime(2026, 11, 25, 9, 0),
      random: Random(12),
    );
    await tester.runAsync(() => controller1.initApp());

    // Người dùng mới chưa hoàn tất setup
    expect(controller1.profile.hasCompletedCharacterSetup, isFalse);

    await tester.pumpWidget(
      ChangeNotifierProvider<AppController>.value(
        value: controller1,
        child: const ChibiHydrationApp(useGoogleFonts: false),
      ),
    );
    await tester.pump();

    // Hiển thị màn hình tạo nhân vật trước Trang chủ
    expect(find.byType(CharacterSetupView), findsOneWidget);
    expect(find.text('Bắt đầu ngày làm việc'), findsOneWidget);

    // Nhập tên "Minh", chọn giới tính "Nam", kiểu tóc "Tóc rẽ ngôi"
    await tester.enterText(find.byType(TextField), 'Minh');
    await tester.tap(find.text('Nam'));
    await tester.pump();
    await tester.tap(find.text('Tóc rẽ ngôi'));
    await tester.pump();

    // Bấm xác nhận "Bắt đầu ngày làm việc"
    await tester.ensureVisible(find.text('Bắt đầu ngày làm việc'));
    await tester.tap(find.text('Bắt đầu ngày làm việc'));
    await tester.pump();

    expect(controller1.profile.hasCompletedCharacterSetup, isTrue);
    expect(controller1.profile.characterName, 'Minh');
    expect(controller1.profile.characterGender, 'male');
    expect(controller1.profile.baseHairId, 'hair_m_parted');
    expect(controller1.speechBubble.contains('Minh'), isTrue);

    // Đã chuyển sang Trang chủ
    expect(find.byType(CharacterSetupView), findsNothing);
    expect(find.byType(HomeView), findsOneWidget);

    // Mở lại app (controller mới đọc dữ liệu đã lưu) -> không hiện onboarding nữa
    final controller2 = AppController(
      clock: () => DateTime(2026, 11, 25, 10, 0),
      random: Random(12),
    );
    await tester.runAsync(() => controller2.initApp());
    expect(controller2.profile.hasCompletedCharacterSetup, isTrue);
    expect(controller2.profile.characterName, 'Minh');

    await tester.pumpWidget(
      ChangeNotifierProvider<AppController>.value(
        value: controller2,
        child: const ChibiHydrationApp(useGoogleFonts: false),
      ),
    );
    await tester.pump();
    expect(find.byType(CharacterSetupView), findsNothing);
    expect(find.byType(HomeView), findsOneWidget);
  });

  test('12. Dữ liệu người dùng cũ (migration) mở app bình thường không bị chặn bởi onboarding', () {
    // Bản ghi JSON kiểu cũ chưa có các trường characterName / hasCompletedCharacterSetup
    final legacyMap = <String, dynamic>{
      'weightKg': 65.0,
      'dailyGoalMl': 1950,
      'lastActiveDate': '2026-11-24',
      'unlockedItemIds': ['outfit_intern_shirt', 'hair_neat_black'],
    };

    final migrated = UserProfile.fromMap(legacyMap);
    expect(migrated.hasCompletedCharacterSetup, isTrue);
    expect(migrated.characterName, 'Đồng nghiệp mới');
    expect(migrated.equippedAccessoryId, isEmpty); // Kính không còn là mặc định
  });

  testWidgets(
      '13. Dáng nhân vật mới đứng yên hoàn toàn, không dùng animation toàn thân trôi lên xuống',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: ChibiCharacterWidget(
              outfit: CostumeCatalog.getById('outfit_intern_shirt'),
              hair: CostumeCatalog.getById('hair_neat_black'),
              accessory: CostumeCatalog.noneAccessory,
              mood: 'Bình thường',
              enableIdleAnimation: true,
              height: 250,
            ),
          ),
        ),
      ),
    );

    final characterBoxFinder = find.descendant(
      of: find.byType(ChibiCharacterWidget),
      matching: find.byType(FittedBox),
    );
    final initialRect = tester.getRect(characterBoxFinder);

    // Kiểm tra qua nhiều thời điểm trong chu kỳ idle: vị trí đáy bàn chân hoàn toàn cố định
    for (final ms in [500, 1100, 1700, 2500]) {
      await tester.pump(Duration(milliseconds: ms));
      final currentRect = tester.getRect(characterBoxFinder);
      expect(currentRect.bottom, equals(initialRect.bottom));
      expect(currentRect.top, equals(initialRect.top));
    }
  });

  testWidgets(
      '14. Ngưỡng trạng thái lượng nước & màu vòng tiến độ đồng bộ (86%, >150%, mức khẩn)',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final controller = AppController(
      clock: () => DateTime(2026, 11, 25, 11, 0),
      random: Random(14),
    );
    await tester.runAsync(() => controller.initApp());

    // Dưới 40% -> Thiếu nước, vòng xanh lam
    expect(controller.hydrationStatus, HydrationStatus.dehydrated);
    expect(controller.hydrationStatusLabel, 'Thiếu nước');
    expect(HomeView.ringColorFor(controller.hydrationStatus),
        AppColors.waterBlue);

    // 40% đến dưới 80% -> Đang tập trung, vòng xanh lam
    await tester.runAsync(() => controller.addWater(900)); // 50%
    expect(controller.hydrationStatus, HydrationStatus.focused);
    expect(controller.hydrationStatusLabel, 'Đang tập trung');
    expect(HomeView.ringColorFor(controller.hydrationStatus),
        AppColors.waterBlue);

    // 86% (1550/1800ml) -> Gần đạt mục tiêu (KHÔNG hiển thị Đủ nước), vòng xanh ngọc
    await tester.runAsync(() => controller.addWater(650)); // 1550ml (~86.1%)
    expect(controller.hydrationStatus, HydrationStatus.almostThere);
    expect(controller.hydrationStatusLabel, 'Gần đạt mục tiêu');
    expect(controller.activeExpression, ChibiExpression.focused);
    expect(HomeView.ringColorFor(controller.hydrationStatus),
        AppColors.tealProgress);

    await tester.pumpWidget(
      ChangeNotifierProvider<AppController>.value(
        value: controller,
        child: MaterialApp(
          theme: AppTheme.buildLightTheme(useGoogleFonts: false),
          home: const HomeView(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Gần đạt mục tiêu'), findsOneWidget);
    expect(find.text('Đủ nước'), findsNothing);
    var ringPaint = tester.widget<CustomPaint>(
      find.byKey(const Key('hydration_progress_ring')),
    );
    expect(
      (ringPaint.painter! as HydrationRingPainter).ringColor,
      AppColors.tealProgress,
    );

    // 100% (1800ml) -> Đã đạt mục tiêu, vòng xanh lá
    await tester.runAsync(() => controller.addWater(250)); // 1800ml
    await tester.pump();
    expect(controller.hydrationStatus, HydrationStatus.goalReached);
    expect(controller.hydrationStatusLabel, 'Đã đạt mục tiêu');
    expect(controller.activeExpression, ChibiExpression.hydrated);
    ringPaint = tester.widget<CustomPaint>(
      find.byKey(const Key('hydration_progress_ring')),
    );
    expect(
      (ringPaint.painter! as HydrationRingPainter).ringColor,
      AppColors.successSage,
    );

    // >150% nhưng dưới ngưỡng khẩn (3000ml / 1800ml = 167%) -> Đã vượt mục tiêu, vòng cam/hổ phách
    await tester.runAsync(() => controller.addWater(1200)); // 3000ml
    await tester.pump();
    expect(controller.hydrationStatus, HydrationStatus.exceeded);
    expect(controller.hydrationStatusLabel, 'Đã vượt mục tiêu');
    expect(find.text('Đã vượt mục tiêu'), findsOneWidget);
    ringPaint = tester.widget<CustomPaint>(
      find.byKey(const Key('hydration_progress_ring')),
    );
    expect(
      (ringPaint.painter! as HydrationRingPainter).ringColor,
      AppColors.amberWarning,
    );

    // Mức khẩn (6000ml) -> Cần kiểm tra, vòng đỏ gạch
    await tester.runAsync(() => controller.addWater(3000)); // 6000ml
    await tester.pump();
    expect(controller.hydrationStatus, HydrationStatus.urgentCheck);
    expect(controller.hydrationStatusLabel, 'Cần kiểm tra');
    expect(find.text('Cần kiểm tra'), findsOneWidget);
    ringPaint = tester.widget<CustomPaint>(
      find.byKey(const Key('hydration_progress_ring')),
    );
    expect(
      (ringPaint.painter! as HydrationRingPainter).ringColor,
      AppColors.brickRed,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      '15. Tủ đồ hiển thị trọn vẹn item cuối không bị bottom navigation che ở 320dp, 360dp và 390dp',
      (tester) async {
    final lastOutfit =
        CostumeCatalog.getByCategory(CostumeCategory.outfit).last;

    for (final screenSize in const [
      Size(320, 640),
      Size(360, 720),
      Size(390, 844),
    ]) {
      tester.view.physicalSize = screenSize;
      tester.view.devicePixelRatio = 1.0;

      final controller = AppController(
        clock: () => DateTime(2026, 11, 25, 11, 0),
        random: Random(15),
      );
      await tester.runAsync(() => controller.initApp());

      await tester.pumpWidget(
        ChangeNotifierProvider<AppController>.value(
          value: controller,
          child: MaterialApp(
            theme: AppTheme.buildLightTheme(useGoogleFonts: false),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
            home: const MainNavigationScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Chuyển sang tab Phòng đồ
      await tester.tap(find.text('Phòng đồ'));
      await tester.pumpAndSettle();

      // Cuộn hết header và cuộn sâu đến tận đáy danh sách trang phục
      final nestedFinder = find.byType(NestedScrollView);
      final gridFinder = find.byKey(const ValueKey('wardrobe_grid_outfit'));
      for (int i = 0; i < 4; i++) {
        await tester.drag(nestedFinder, const Offset(0, -320));
        await tester.pumpAndSettle();
      }
      for (int i = 0; i < 4; i++) {
        await tester.drag(gridFinder, const Offset(0, -320));
        await tester.pumpAndSettle();
      }

      final lastItemFinder =
          find.byKey(ValueKey('wardrobe_item_${lastOutfit.id}'));
      expect(
        lastItemFinder,
        findsOneWidget,
        reason: 'Item cuối phải xuất hiện ở kích thước $screenSize',
      );

      final itemRect = tester.getRect(lastItemFinder);
      final navBarRect = tester.getRect(find.byType(NavigationBar));
      final tabBarRect = tester.getRect(find.byType(TabBar));

      // Không bị thanh điều hướng dưới che khuất và không bị TabBar đè ở trên
      expect(
        itemRect.bottom,
        lessThanOrEqualTo(navBarRect.top),
        reason:
            'Item cuối bị bottom navigation che ở $screenSize: bottom=${itemRect.bottom}, navTop=${navBarRect.top}',
      );
      expect(
        itemRect.top,
        greaterThanOrEqualTo(tabBarRect.bottom - 1),
        reason: 'Item cuối bị TabBar đè ở $screenSize',
      );
      expect(
        find.descendant(
          of: lastItemFinder,
          matching: find.text(lastOutfit.name),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: lastItemFinder,
          matching: find.text(lastOutfit.rarityLabel),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    }

    addTearDown(tester.view.reset);
  });

  testWidgets(
      '16. Gacha thống nhất thuật ngữ tiếng Việt; popup x5 đưa SSR lên đầu và hiện đầy đủ tên',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final controller = AppController(
      clock: () => DateTime(2026, 11, 25, 11, 0),
      random: Random(16),
    );
    await tester.runAsync(() => controller.initApp());

    // 1. Kiểm tra màn hình Gacha dùng thuật ngữ thống nhất
    await tester.pumpWidget(
      ChangeNotifierProvider<AppController>.value(
        value: controller,
        child: MaterialApp(
          theme: AppTheme.buildLightTheme(useGoogleFonts: false),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: const GachaView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Gacha'), findsOneWidget);
    expect(find.text('Quay x1'), findsOneWidget);
    expect(find.text('Quay x5'), findsOneWidget);
    expect(find.textContaining('Bảo hiểm SSR'), findsOneWidget);
    expect(find.textContaining('Roll'), findsNothing);
    expect(find.textContaining('Tiếp tế'), findsNothing);
    expect(find.textContaining('Tiếp Tế'), findsNothing);
    expect(tester.takeException(), isNull);

    // 2. Popup x5 có SSR (đặt SSR ở vị trí thứ 4 trong input -> phải hiển thị ở vị trí đầu tiên)
    final ssrItem = CostumeCatalog.getById('acc_royal_crown');
    final srItem = CostumeCatalog.getById('outfit_senior_vest');
    final rItem = CostumeCatalog.getById('outfit_casual_hoodie');
    final ssrBatch = [
      GachaRollResult(item: rItem, isDuplicate: false, intimacyGained: 0),
      GachaRollResult(item: rItem, isDuplicate: true, intimacyGained: 15),
      GachaRollResult(item: srItem, isDuplicate: false, intimacyGained: 0),
      GachaRollResult(item: ssrItem, isDuplicate: false, intimacyGained: 0),
      GachaRollResult(item: rItem, isDuplicate: true, intimacyGained: 15),
    ];

    await tester.pumpWidget(
      ChangeNotifierProvider<AppController>.value(
        value: controller,
        child: MaterialApp(
          theme: AppTheme.buildLightTheme(useGoogleFonts: false),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: Scaffold(
            body: GachaRevealDialog(
              key: const ValueKey('gacha_ssr_dialog'),
              results: ssrBatch,
              controller: controller,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Chúc mừng! Bạn nhận được SSR'), findsOneWidget);
    final firstCard = find.byKey(const ValueKey('gacha_result_card_0'));
    final secondCard = find.byKey(const ValueKey('gacha_result_card_1'));
    expect(
      find.descendant(of: firstCard, matching: find.text(ssrItem.name)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: firstCard, matching: find.text('★ SSR')),
      findsOneWidget,
    );
    // Đảm bảo tên SSR không bị cắt dấu ba chấm
    final ssrNameWidget = tester.widget<Text>(
      find.descendant(of: firstCard, matching: find.text(ssrItem.name)),
    );
    expect(ssrNameWidget.maxLines, isNull);
    expect(ssrNameWidget.overflow, TextOverflow.visible);
    // Thẻ thứ 2 phải là SR (thứ tự SSR -> SR -> R)
    expect(
      find.descendant(of: secondCard, matching: find.text(srItem.name)),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    // 3. Popup x5 thường (không có SSR) -> tiêu đề "Kết quả quay x5"
    final normalBatch = [
      GachaRollResult(item: rItem, isDuplicate: false, intimacyGained: 0),
      GachaRollResult(item: srItem, isDuplicate: false, intimacyGained: 0),
      GachaRollResult(item: rItem, isDuplicate: true, intimacyGained: 15),
      GachaRollResult(item: rItem, isDuplicate: true, intimacyGained: 15),
      GachaRollResult(item: rItem, isDuplicate: true, intimacyGained: 15),
    ];

    await tester.pumpWidget(
      ChangeNotifierProvider<AppController>.value(
        value: controller,
        child: MaterialApp(
          theme: AppTheme.buildLightTheme(useGoogleFonts: false),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: Scaffold(
            body: GachaRevealDialog(
              key: const ValueKey('gacha_normal_dialog'),
              results: normalBatch,
              controller: controller,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kết quả quay x5'), findsOneWidget);
    expect(find.text('Chúc mừng! Bạn nhận được SSR'), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('gacha_result_card_0')),
        matching: find.text(srItem.name),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      '17. Chỉnh sửa nhân vật hiển thị Trang phục đang mặc, giữ nguyên ngoại trang Gacha & giữ quy tắc 20-20-20',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final controller = AppController(
      clock: () => DateTime(2026, 11, 25, 11, 0),
      random: Random(17),
    );
    await tester.runAsync(() => controller.initApp());

    // Mở khóa và trang bị ngoại trang Gacha
    controller.profile.unlockedItemIds.addAll([
      'outfit_casual_hoodie',
      'hair_galaxy_aura',
      'acc_cat_headphone',
    ]);
    await tester.runAsync(() async {
      await controller.equipItem(CostumeCatalog.getById('outfit_casual_hoodie'));
      await controller.equipItem(CostumeCatalog.getById('hair_galaxy_aura'));
      await controller.equipItem(CostumeCatalog.getById('acc_cat_headphone'));
    });

    // 1. Màn chỉnh sửa từ Cài đặt phải hiện nhãn "Trang phục đang mặc" và preview đúng hoodie đang mặc
    await tester.pumpWidget(
      ChangeNotifierProvider<AppController>.value(
        value: controller,
        child: MaterialApp(
          theme: AppTheme.buildLightTheme(useGoogleFonts: false),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: const CharacterSetupView(
            key: ValueKey('setup_edit'),
            isEditing: true,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.textContaining('Trang phục đang mặc'), findsOneWidget);
    final editChibi =
        tester.widget<ChibiCharacterWidget>(find.byType(ChibiCharacterWidget));
    expect(editChibi.outfit.id, 'outfit_casual_hoodie');

    // Chỉnh tên, giới tính, kiểu tóc cơ bản rồi lưu -> KHÔNG làm mất ngoại trang Gacha đang mặc
    await tester.enterText(find.byType(TextField), 'Lan');
    await tester.tap(find.text('Nữ'));
    await tester.pump();
    await tester.ensureVisible(find.text('Lưu thay đổi'));
    await tester.tap(find.text('Lưu thay đổi'));
    await tester.pump(const Duration(milliseconds: 200));

    expect(controller.profile.characterName, 'Lan');
    expect(controller.profile.characterGender, 'female');
    expect(controller.equippedOutfit.id, 'outfit_casual_hoodie');
    expect(controller.equippedHair.id, 'hair_galaxy_aura');
    expect(controller.equippedAccessory.id, 'acc_cat_headphone');

    // 2. Onboarding cho người dùng mới phải luôn dùng đúng trang phục khởi đầu
    await tester.pumpWidget(
      ChangeNotifierProvider<AppController>.value(
        value: controller,
        child: MaterialApp(
          key: const ValueKey('setup_new_app'),
          theme: AppTheme.buildLightTheme(useGoogleFonts: false),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: const CharacterSetupView(
            key: ValueKey('setup_new'),
            isEditing: false,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.textContaining('Trang phục khởi đầu'), findsOneWidget);
    final onboardingChibi =
        tester.widget<ChibiCharacterWidget>(find.byType(ChibiCharacterWidget));
    expect(onboardingChibi.outfit.id, 'outfit_intern_shirt');

    // 3. Hộp thoại nghỉ mắt 20-20-20 giữ đúng câu hướng dẫn
    await tester.pumpWidget(
      ChangeNotifierProvider<AppController>.value(
        value: controller,
        child: MaterialApp(
          key: const ValueKey('home_eye_rest_app'),
          theme: AppTheme.buildLightTheme(useGoogleFonts: false),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: const HomeView(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    final eyeRestBtn = find.textContaining('Nghỉ mắt 20s');
    await tester.ensureVisible(eyeRestBtn);
    await tester.pump();
    await tester.tap(eyeRestBtn);
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      find.textContaining('mỗi 20 phút, nhìn xa khoảng 6 mét trong 20 giây'),
      findsOneWidget,
    );
    await tester.tap(find.text('Hủy'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      '18. Thống kê chuyển mượt giữa 7 ngày, 1 tháng (30 ngày) và 3 tháng (90 ngày) không lỗi overflow',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final controller = AppController(
      clock: () => DateTime(2026, 11, 25, 11, 0),
      random: Random(18),
    );
    await tester.runAsync(() => controller.initApp());
    await tester.runAsync(() => controller.triggerDemoFastForward());

    expect(controller.getLast7DaysStats().length, 7);
    expect(controller.getLast30DaysStats().length, 30);
    expect(controller.getLast90DaysStats().length, 90);
    expect(controller.getWeeklyBucketsForDays(90).length, 13);
    expect(controller.getMonthlySummaryForLast90Days().length,
        greaterThanOrEqualTo(3));

    await tester.pumpWidget(
      ChangeNotifierProvider<AppController>.value(
        value: controller,
        child: MaterialApp(
          theme: AppTheme.buildLightTheme(useGoogleFonts: false),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: const StatsView(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    // Mặc định 7 ngày
    expect(find.text('Thống Kê 7 Ngày'), findsOneWidget);
    expect(find.text('TB 7 ngày'), findsOneWidget);

    // Chuyển sang 1 tháng (30 ngày)
    await tester.tap(find.byKey(const Key('stats_period_month30')));
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('Thống Kê 1 Tháng'), findsOneWidget);
    expect(find.text('TB 30 ngày'), findsOneWidget);
    expect(find.text('Lượng nước 30 ngày gần nhất (ml)'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Chuyển sang 3 tháng (90 ngày)
    await tester.tap(find.byKey(const Key('stats_period_quarter90')));
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('Thống Kê 3 Tháng'), findsOneWidget);
    expect(find.text('TB 3 tháng'), findsOneWidget);
    expect(find.text('Tổng hợp theo tháng (3 tháng gần nhất)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      '19. Phòng đồ đồng nhất giao diện giấy ấm với thanh điều hướng & áo SSR Hoàng bào CEO hiển thị không lỗi',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final controller = AppController(
      clock: () => DateTime(2026, 11, 25, 11, 0),
      random: Random(19),
    );
    await tester.runAsync(() => controller.initApp());

    controller.profile.unlockedItemIds.addAll([
      'outfit_ceo_gold',
      'acc_cat_headphone',
    ]);
    await tester.runAsync(() async {
      await controller.equipItem(CostumeCatalog.getById('outfit_ceo_gold'));
      await controller.equipItem(CostumeCatalog.getById('acc_cat_headphone'));
    });

    await tester.pumpWidget(
      ChangeNotifierProvider<AppController>.value(
        value: controller,
        child: MaterialApp(
          theme: AppTheme.buildLightTheme(useGoogleFonts: false),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: const MainNavigationScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    // Chuyển sang tab Phòng đồ
    await tester.tap(find.text('Phòng đồ'));
    await tester.pump(const Duration(milliseconds: 150));

    // Đồng nhất nền giấy ấm và thanh NavigationBar nền sáng (không chuyển sang nền đen)
    final wardrobeScaffold = tester.widget<Scaffold>(
      find.descendant(
        of: find.byType(WardrobeView),
        matching: find.byType(Scaffold),
      ),
    );
    expect(wardrobeScaffold.backgroundColor, AppColors.warmPaper);

    final navBar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(navBar.backgroundColor, AppColors.paperCard);

    // Áo SSR Hoàng bào CEO render sạch không có lỗi
    expect(find.text('Hoàng bào CEO Tập đoàn'), findsAtLeastNWidgets(1));
    expect(find.byType(ChibiCharacterWidget), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      '20. Kho đồ mở rộng 24 ngoại trang (8/8/8) & 6 bàn làm việc vẽ Chibi sạch không lỗi',
      (tester) async {
    expect(CostumeCatalog.allItems.length, 24);
    expect(CostumeCatalog.getByCategory(CostumeCategory.outfit).length, 8);
    expect(CostumeCatalog.getByCategory(CostumeCategory.hair).length, 8);
    expect(CostumeCatalog.getByCategory(CostumeCategory.accessory).length, 8);
    expect(DeskCatalog.allDesks.length, 6);

    final combos = [
      (
        'outfit_cardigan_latte',
        'hair_honey_waves',
        'acc_water_bottle',
        'desk_zen_garden'
      ),
      (
        'outfit_cyber_jacket',
        'hair_emerald_twin',
        'acc_cool_shades',
        'desk_starlight_penthouse'
      ),
      (
        'outfit_kimono_exec',
        'hair_celestial_gold',
        'acc_angel_halo',
        'desk_starlight_penthouse'
      ),
    ];

    for (final combo in combos) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ChibiCharacterWidget(
                outfit: CostumeCatalog.getById(combo.$1),
                hair: CostumeCatalog.getById(combo.$2),
                accessory: CostumeCatalog.getById(combo.$3),
                desk: DeskCatalog.getById(combo.$4),
                mood: 'Vui vẻ',
                enableIdleAnimation: false,
                height: 220,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    }
  });

  test(
      '21. Đồ uống quy đổi, lịch sử Gacha, nhận thưởng Thành tựu & bật/tắt mốc thông báo hoạt động chính xác',
      () async {
    final fakeNow = DateTime(2026, 11, 29, 9, 30);
    final controller = AppController(
      clock: () => fakeNow,
      random: Random(21),
    );
    await controller.initApp();

    // 1. Uống Cà phê sữa 250ml -> quy đổi 200ml (80%)
    await controller.addWater(
      200,
      drinkType: DrinkType.coffee,
      rawVolumeMl: 250,
      note: 'Họp sáng',
    );
    expect(controller.todayWaterMl, 200);
    expect(controller.todayLogs.first.drinkType, DrinkType.coffee);
    expect(controller.todayLogs.first.note, 'Họp sáng');

    // 2. Quay Gacha x1 với pity = 19 -> lưu lịch sử Gacha & mở khóa thành tựu Thợ săn SSR
    controller.profile.gachaTickets = 2;
    controller.profile.ssrPityCount = 19;
    await controller.rollGacha(1);
    expect(controller.profile.gachaHistory.length, 1);
    expect(controller.profile.gachaHistory.first.rarityLabel, 'SSR');
    expect(controller.ownedSsrCount, greaterThanOrEqualTo(1));

    // Nhận thưởng thành tựu Thợ săn SSR (+2 Vé) và không nhận trùng
    final ticketsBefore = controller.profile.gachaTickets;
    final gained = await controller.claimAchievementReward('ach_first_ssr');
    expect(gained, 2);
    expect(controller.profile.gachaTickets, ticketsBefore + 2);
    expect(await controller.claimAchievementReward('ach_first_ssr'), 0);

    // 3. Tắt mốc giờ 11:00 -> generateUpcomingSlots bỏ qua đúng mốc 11:00
    await controller.updateNotificationSchedule(
      disabledHours: [11, 19],
      eyeRestReminderEnabled: false,
    );
    final slots = NotificationService.generateUpcomingSlots(
      now: fakeNow,
      wakeUpHour: 7,
      sleepHour: 22,
      daysAhead: 0,
      disabledHours: controller.profile.disabledReminderHours.toSet(),
    );
    expect(slots.any((d) => d.hour == 11), isFalse);
    expect(slots.any((d) => d.hour == 19), isFalse);
    expect(slots.any((d) => d.hour == 13), isTrue);
  });

  testWidgets(
      '22. Các màn hình mới theo thiết kế Figma hiển thị mượt không lỗi overflow ở màn nhỏ 320dp',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final controller = AppController(
      clock: () => DateTime(2026, 11, 29, 10, 0),
      random: Random(22),
    );
    await tester.runAsync(() => controller.initApp());
    await tester.runAsync(() => controller.triggerDemoFastForward());

    Future<void> mountScreen(Widget screen) async {
      await tester.pumpWidget(
        ChangeNotifierProvider<AppController>.value(
          value: controller,
          child: MaterialApp(
            theme: AppTheme.buildLightTheme(useGoogleFonts: false),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
            home: screen,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
    }

    await mountScreen(const OnboardingView());
    expect(find.text('Uống đủ nước theo cân nặng'), findsOneWidget);

    await mountScreen(const StreakCalendarView());
    expect(find.text('Lịch Chuỗi Ngày'), findsOneWidget);

    await mountScreen(const AchievementsView());
    expect(find.text('Thành Tựu & Danh Hiệu'), findsOneWidget);

    await mountScreen(const NotificationScheduleView());
    expect(find.text('Lịch Nhắc Thông Báo'), findsOneWidget);

    await mountScreen(
      Scaffold(
        body: GachaHistorySheet(controller: controller),
      ),
    );
    expect(find.text('Lịch Sử Gacha & Bộ Sưu Tập'), findsOneWidget);
  });
}
