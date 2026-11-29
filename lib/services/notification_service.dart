import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Service quản lý lập lịch thông báo nhắc uống nước theo từng mốc thời gian cụ thể (One-shot rolling window)
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  /// Tạo ID duy nhất theo Ngày + Giờ (MMddHH) để hủy 1 mốc hôm nay KHÔNG làm mất lịch ngày hôm sau
  static int buildSlotNotificationId(DateTime slotTime) {
    return slotTime.month * 10000 + slotTime.day * 100 + slotTime.hour;
  }

  /// Tính danh sách các mốc thông báo cụ thể trong N ngày tới (mỗi 2 giờ từ wakeUpHour đến sleepHour, bỏ qua giờ bị tắt)
  static List<DateTime> generateUpcomingSlots({
    required DateTime now,
    required int wakeUpHour,
    required int sleepHour,
    int daysAhead = 2,
    Set<int> disabledHours = const {},
  }) {
    final List<DateTime> slots = [];
    if (wakeUpHour >= sleepHour) return slots;

    for (int d = 0; d <= daysAhead; d++) {
      final baseDay = DateTime(now.year, now.month, now.day).add(Duration(days: d));
      for (int hour = wakeUpHour; hour <= sleepHour; hour += 2) {
        if (disabledHours.contains(hour)) continue;
        final slot = DateTime(baseDay.year, baseDay.month, baseDay.day, hour, 0);
        if (slot.isAfter(now)) {
          slots.add(slot);
        }
      }
    }
    return slots;
  }

  /// Xác định mốc thông báo kế tiếp cần hủy khi người dùng vừa uống nước:
  /// - Chỉ hủy mốc kế tiếp gần nhất của ngày hôm nay (hoặc trong vòng 2 giờ tới)
  /// - Không làm ảnh hưởng tới các ngày sau và không hủy nhầm thông báo sáng hôm sau khi uống nước khuya sau 22:00
  static DateTime? findNextSlotToCancelOnDrink({
    required DateTime now,
    required int wakeUpHour,
    required int sleepHour,
    Set<int> disabledHours = const {},
  }) {
    final slots = generateUpcomingSlots(
      now: now,
      wakeUpHour: wakeUpHour,
      sleepHour: sleepHour,
      daysAhead: 1,
      disabledHours: disabledHours,
    );
    for (final slot in slots) {
      final isSameDay = slot.year == now.year &&
          slot.month == now.month &&
          slot.day == now.day;
      final diffMinutes = slot.difference(now).inMinutes;
      // Hủy mốc kế tiếp trong cùng ngày làm việc (hoặc mốc sắp kêu trong vòng 120 phút tới)
      if (isSameDay || (diffMinutes > 0 && diffMinutes <= 120)) {
        return slot;
      }
    }
    return null;
  }

  /// Khởi tạo hệ thống thông báo và đồng bộ múi giờ thiết bị (mặc định Asia/Ho_Chi_Minh khi UTC+7)
  Future<void> init() async {
    if (_isInitialized) return;
    try {
      tz_data.initializeTimeZones();
      _configureLocalTimeZone();

      if (kIsWeb) {
        _isInitialized = true;
        return;
      }

      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _plugin.initialize(initSettings);

      // Xin quyền hiển thị thông báo trên Android 13+
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();

      _isInitialized = true;
    } catch (e) {
      debugPrint('Không thể khởi tạo NotificationService: $e');
    }
  }

  /// Đặt tz.local theo đúng múi giờ của thiết bị (ưu tiên Asia/Ho_Chi_Minh cho UTC+7)
  void _configureLocalTimeZone() {
    try {
      final offset = DateTime.now().timeZoneOffset;
      if (offset.inHours == 7 &&
          tz.timeZoneDatabase.locations.containsKey('Asia/Ho_Chi_Minh')) {
        tz.setLocalLocation(tz.getLocation('Asia/Ho_Chi_Minh'));
        return;
      }
      final nowUtcMs = DateTime.now().toUtc().millisecondsSinceEpoch;
      for (final loc in tz.timeZoneDatabase.locations.values) {
        if (loc.timeZone(nowUtcMs).offset == offset.inMilliseconds) {
          tz.setLocalLocation(loc);
          return;
        }
      }
    } catch (e) {
      debugPrint('Không thể cấu hình múi giờ thiết bị: $e');
    }
  }

  /// Lập lịch thông báo one-shot cho 3 ngày tới (tránh dùng lịch lặp chung ID gây mất lịch ngày sau khi cancel)
  Future<void> scheduleDailyReminders({
    required int wakeUpHour,
    required int sleepHour,
    DateTime? currentTime,
    Set<int> disabledHours = const {},
    bool includeEyeRestHint = true,
  }) async {
    if (!_isInitialized || kIsWeb) return;

    try {
      await _plugin.cancelAll();

      final now = currentTime ?? DateTime.now();
      final slots = generateUpcomingSlots(
        now: now,
        wakeUpHour: wakeUpHour,
        sleepHour: sleepHour,
        daysAhead: 2,
        disabledHours: disabledHours,
      );

      for (final slot in slots) {
        final notificationId = buildSlotNotificationId(slot);
        final hourStr = slot.hour.toString().padLeft(2, '0');
        final bodyText = includeEyeRestHint
            ? 'Đã đến khung giờ $hourStr:00! Hãy uống một ngụm nước và cho mắt nghỉ 20 giây nhé!'
            : 'Đã đến khung giờ $hourStr:00! Hãy uống một ngụm nước mát để giữ tỉnh táo nhé!';

        await _plugin.zonedSchedule(
          notificationId,
          'Mizubi • Chibi Văn Phòng nhắc nhở 💧',
          bodyText,
          tz.TZDateTime.from(slot, tz.local),
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'chibi_hydration_channel',
              'Nhắc uống nước định kỳ',
              channelDescription:
                  'Thông báo nhắc uống nước và nghỉ mắt theo khung giờ làm việc',
              importance: Importance.max,
              priority: Priority.high,
            ),
            iOS: DarwinNotificationDetails(),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
    } catch (e) {
      debugPrint('Lỗi khi lập lịch thông báo: $e');
    }
  }

  /// Hủy duy nhất mốc thông báo kế tiếp gần nhất trong ngày hôm nay khi người dùng vừa uống nước
  Future<int?> cancelNextUpcomingNotification({
    required int wakeUpHour,
    required int sleepHour,
    DateTime? currentTime,
    Set<int> disabledHours = const {},
  }) async {
    final now = currentTime ?? DateTime.now();
    final targetSlot = findNextSlotToCancelOnDrink(
      now: now,
      wakeUpHour: wakeUpHour,
      sleepHour: sleepHour,
      disabledHours: disabledHours,
    );
    if (targetSlot == null) return null;

    final nextNotificationId = buildSlotNotificationId(targetSlot);
    if (_isInitialized && !kIsWeb) {
      try {
        await _plugin.cancel(nextNotificationId);
        debugPrint(
          'Đã hủy thông báo một lần lúc ${targetSlot.hour}:00 ngày ${targetSlot.day}/${targetSlot.month} (ID: $nextNotificationId)',
        );
      } catch (e) {
        debugPrint('Lỗi khi hủy thông báo kế tiếp: $e');
      }
    }
    return nextNotificationId;
  }
}
