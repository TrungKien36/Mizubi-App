import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../constants.dart';

class NotificationPermissionStatus {
  final bool notificationsEnabled;
  final bool exactAlarmsEnabled;
  final int pendingCount;
  final String? lastError;

  const NotificationPermissionStatus({
    required this.notificationsEnabled,
    required this.exactAlarmsEnabled,
    required this.pendingCount,
    this.lastError,
  });
}

class LocalNotifier {
  static final LocalNotifier _instance = LocalNotifier._internal();
  factory LocalNotifier() => _instance;
  LocalNotifier._internal();

  static const String _channelId = 'chibi_hydration_channel';
  static const String _channelName = 'Nhắc uống nước định kỳ';
  static const String _channelDescription =
      'Thông báo nhắc uống nước và nghỉ mắt theo khung giờ làm việc';
  static const String _smallIconName = 'ic_stat_mizubi';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;
  String? _lastError;

  String _formatError(Object error) {
    if (error is PlatformException) {
      final msg = error.message;
      if (msg != null && msg.isNotEmpty) {
        return '${error.code}: $msg';
      }
      return error.code;
    }
    return error.toString();
  }

  static int buildSlotNotificationId(DateTime slotTime) {
    return slotTime.month * ScheduleConstants.notificationIdMonthFactor +
        slotTime.day * ScheduleConstants.notificationIdDayFactor +
        slotTime.hour;
  }

  static List<DateTime> generateUpcomingSlots({
    required DateTime now,
    required int wakeUpHour,
    required int sleepHour,
    int daysAhead = ScheduleConstants.defaultScheduleDaysAhead,
    Set<int> disabledHours = const {},
  }) {
    final List<DateTime> slots = [];
    if (wakeUpHour >= sleepHour) return slots;

    for (int d = 0; d <= daysAhead; d++) {
      final baseDay =
          DateTime(now.year, now.month, now.day).add(Duration(days: d));
      for (int hour = wakeUpHour;
          hour <= sleepHour;
          hour += ScheduleConstants.reminderIntervalHours) {
        if (disabledHours.contains(hour)) continue;
        final slot =
            DateTime(baseDay.year, baseDay.month, baseDay.day, hour, 0);
        if (slot.isAfter(now)) {
          slots.add(slot);
        }
      }
    }
    return slots;
  }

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
      daysAhead: ScheduleConstants.cancelLookaheadDays,
      disabledHours: disabledHours,
    );
    for (final slot in slots) {
      final isSameDay = slot.year == now.year &&
          slot.month == now.month &&
          slot.day == now.day;
      final diffMinutes = slot.difference(now).inMinutes;
      if (isSameDay ||
          (diffMinutes > 0 &&
              diffMinutes <= ScheduleConstants.cancelWindowMinutes)) {
        return slot;
      }
    }
    return null;
  }

  NotificationDetails get _defaultDetails => const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          icon: _smallIconName,
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          visibility: NotificationVisibility.public,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      );

  Future<void> init() async {
    if (_isInitialized) return;
    try {
      tz_data.initializeTimeZones();
      _configureLocalTimeZone();

      if (kIsWeb) {
        _isInitialized = true;
        return;
      }

      const androidSettings = AndroidInitializationSettings(_smallIconName);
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

      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: _channelDescription,
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
        ),
      );
      final alreadyEnabled =
          await androidPlugin?.areNotificationsEnabled() ?? false;
      if (!alreadyEnabled) {
        await androidPlugin?.requestNotificationsPermission();
      }

      _lastError = null;
      _isInitialized = true;
    } catch (e) {
      _lastError = 'Khởi tạo thông báo lỗi (${_formatError(e)})';
      debugPrint('Không thể khởi tạo LocalNotifier: $e');
    }
  }

  Future<bool> requestPermissions({bool requestExactAlarm = false}) async {
    if (kIsWeb) return false;
    await init();
    try {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      bool granted = await androidPlugin?.areNotificationsEnabled() ?? true;
      if (!granted) {
        granted =
            await androidPlugin?.requestNotificationsPermission() ?? false;
      }
      if (requestExactAlarm) {
        final canExact =
            await androidPlugin?.canScheduleExactNotifications() ?? false;
        if (!canExact) {
          await androidPlugin?.requestExactAlarmsPermission();
        }
      }
      return granted;
    } catch (e) {
      _lastError = 'Lỗi xin quyền thông báo (${_formatError(e)})';
      debugPrint('Lỗi khi xin quyền thông báo: $e');
      return false;
    }
  }

  Future<NotificationPermissionStatus> getPermissionStatus() async {
    if (kIsWeb) {
      return const NotificationPermissionStatus(
        notificationsEnabled: false,
        exactAlarmsEnabled: false,
        pendingCount: 0,
      );
    }
    await init();
    try {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final enabled = await androidPlugin?.areNotificationsEnabled() ?? true;
      final exact =
          await androidPlugin?.canScheduleExactNotifications() ?? true;
      final pending = await _plugin.pendingNotificationRequests();
      return NotificationPermissionStatus(
        notificationsEnabled: enabled,
        exactAlarmsEnabled: exact,
        pendingCount: pending.length,
        lastError: _lastError,
      );
    } catch (e) {
      final msg = 'Lỗi kiểm tra trạng thái (${_formatError(e)})';
      _lastError = msg;
      debugPrint('Lỗi khi kiểm tra trạng thái thông báo: $e');
      return NotificationPermissionStatus(
        notificationsEnabled: false,
        exactAlarmsEnabled: false,
        pendingCount: 0,
        lastError: msg,
      );
    }
  }

  void _configureLocalTimeZone() {
    try {
      final offset = DateTime.now().timeZoneOffset;
      if (offset.inHours == ScheduleConstants.vietnamUtcOffsetHours &&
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

  Future<void> scheduleDailyReminders({
    required int wakeUpHour,
    required int sleepHour,
    DateTime? currentTime,
    Set<int> disabledHours = const {},
    bool includeEyeRestHint = true,
  }) async {
    if (kIsWeb) return;
    await init();
    if (!_isInitialized) return;

    try {
      await _plugin.cancelAll();

      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final canExact =
          await androidPlugin?.canScheduleExactNotifications() ?? false;
      final scheduleMode = canExact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle;

      final now = currentTime ?? DateTime.now();
      final slots = generateUpcomingSlots(
        now: now,
        wakeUpHour: wakeUpHour,
        sleepHour: sleepHour,
        daysAhead: ScheduleConstants.defaultScheduleDaysAhead,
        disabledHours: disabledHours,
      );

      for (final slot in slots) {
        final notificationId = buildSlotNotificationId(slot);
        final hourStr =
            slot.hour.toString().padLeft(ProfileDefaults.datePadWidth, '0');
        final bodyText = includeEyeRestHint
            ? 'Đã đến khung giờ $hourStr:00! Hãy uống một ngụm nước và cho mắt nghỉ ${HydrationConstants.eyeRestDurationSeconds} giây nhé!'
            : 'Đã đến khung giờ $hourStr:00! Hãy uống một ngụm nước mát để giữ tỉnh táo nhé!';
        final scheduledTz = tz.TZDateTime(
          tz.local,
          slot.year,
          slot.month,
          slot.day,
          slot.hour,
          slot.minute,
        );

        await _plugin.zonedSchedule(
          notificationId,
          'Mizubi • Chibi Văn Phòng nhắc nhở 💧',
          bodyText,
          scheduledTz,
          _defaultDetails,
          androidScheduleMode: scheduleMode,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
      _lastError = null;
    } catch (e) {
      _lastError = 'Lập lịch thông báo lỗi (${_formatError(e)})';
      debugPrint('Lỗi khi lập lịch thông báo: $e');
    }
  }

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
      } catch (e) {
        debugPrint('Lỗi khi hủy thông báo kế tiếp: $e');
      }
    }
    return nextNotificationId;
  }
}
