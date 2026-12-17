import 'package:flutter/material.dart';
import '../constants.dart';
import '../data/local_notifier.dart';
import '../main.dart';
import '../theme.dart';

class NotificationScheduleScreen extends StatefulWidget {
  const NotificationScheduleScreen({super.key});

  @override
  State<NotificationScheduleScreen> createState() =>
      _NotificationScheduleScreenState();
}

class _NotificationScheduleScreenState
    extends State<NotificationScheduleScreen> {
  late Set<int> _disabledHours;
  late bool _eyeRestEnabled;
  NotificationPermissionStatus? _permStatus;

  @override
  void initState() {
    super.initState();
    final controller = MizubiApp.read(context);
    final profile = controller.profile;
    _disabledHours = profile.disabledReminderHours.toSet();
    _eyeRestEnabled = profile.eyeRestReminderEnabled;
    _refreshPermissionStatus();
  }

  Future<void> _refreshPermissionStatus() async {
    final status = await MizubiApp.read(context).getNotificationStatus();
    if (mounted) {
      setState(() => _permStatus = status);
    }
  }

  String _slotHint(int hour) {
    if (hour <= ScheduleConstants.morningStartEndHour) {
      return 'Khởi động ngày làm việc';
    }
    if (hour <= ScheduleConstants.midMorningEndHour) {
      return 'Giữa buổi sáng • tự hủy nếu đã uống';
    }
    if (hour <= ScheduleConstants.lunchEndHour) {
      return 'Trước / sau giờ nghỉ trưa';
    }
    if (hour <= ScheduleConstants.earlyAfternoonEndHour) {
      return 'Đầu giờ chiều chống buồn ngủ';
    }
    if (hour <= ScheduleConstants.lateAfternoonEndHour) {
      return 'Giữa buổi chiều & nghỉ mắt ${HydrationConstants.eyeRestDurationSeconds}s';
    }
    if (hour <= ScheduleConstants.eveningEndHour) {
      return 'Tan làm bổ sung nước';
    }
    return 'Buổi tối thư giãn nhẹ nhàng';
  }

  @override
  Widget build(BuildContext context) {
    final controller = MizubiApp.of(context);
    final profile = controller.profile;

    final List<int> allSlots = [];
    for (int h = profile.wakeUpHour;
        h <= profile.sleepHour;
        h += ScheduleConstants.reminderIntervalHours) {
      allSlots.add(h);
    }
    final activeCount =
        allSlots.where((h) => !_disabledHours.contains(h)).length;
    final sampleHour = allSlots.firstWhere(
      (h) => !_disabledHours.contains(h),
      orElse: () => profile.wakeUpHour,
    );
    final sampleStr =
        '${sampleHour.toString().padLeft(ProfileDefaults.datePadWidth, '0')}:00';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Lịch Nhắc Thông Báo',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: StatusPill(
                icon: activeCount > 0
                    ? Icons.notifications_active_outlined
                    : Icons.notifications_off_outlined,
                label: activeCount > 0 ? '$activeCount mốc bật' : 'Đang tắt',
                foregroundColor: activeCount > 0
                    ? AppColors.successSage
                    : AppColors.mutedInk,
                backgroundColor: activeCount > 0
                    ? AppColors.successSoft
                    : AppColors.warmPaper,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.charcoalSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.amberGold, width: 1.3),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.inkBlue,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.asset(
                        'assets/icon/mizubi_logo.png',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.water_drop_rounded,
                          color: AppColors.warmPaper,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Expanded(
                                child: Text(
                                  'Mizubi • Chibi Văn Phòng nhắc nhở',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: AppColors.warmPaper,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                sampleStr,
                                style: const TextStyle(
                                  color: AppColors.amberGlow,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _eyeRestEnabled
                                ? 'Đã đến khung giờ $sampleStr! Hãy uống một ngụm nước và cho mắt nghỉ ${HydrationConstants.eyeRestDurationSeconds} giây nhé!'
                                : 'Đã đến khung giờ $sampleStr! Hãy uống một ngụm nước mát để giữ tỉnh táo nhé!',
                            style: const TextStyle(
                              color: AppColors.mutedCream,
                              fontSize: 12,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _buildPermissionAndTestCard(context, controller),
              const SizedBox(height: 16),
              Text(
                'Bật / tắt từng mốc nhắc (${profile.wakeUpHour.toString().padLeft(2, '0')}:00 – ${profile.sleepHour.toString().padLeft(2, '0')}:00)',
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              ...allSlots.map((hour) {
                final enabled = !_disabledHours.contains(hour);
                final timeStr = '${hour.toString().padLeft(2, '0')}:00';
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: enabled
                                  ? AppColors.waterSoft
                                  : AppColors.warmPaper,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: enabled
                                    ? AppColors.waterBlue
                                    : AppColors.kraftBrown,
                              ),
                            ),
                            child: Text(
                              timeStr,
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 12.5,
                                color: enabled
                                    ? AppColors.inkBlue
                                    : AppColors.mutedInk,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _slotHint(hour),
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: enabled
                                    ? AppColors.charcoal
                                    : AppColors.mutedInk,
                              ),
                            ),
                          ),
                          Switch(
                            value: enabled,
                            activeThumbColor: AppColors.warmPaper,
                            activeTrackColor: AppColors.successSage,
                            onChanged: (val) {
                              setState(() {
                                if (val) {
                                  _disabledHours.remove(hour);
                                } else {
                                  _disabledHours.add(hour);
                                }
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.amberGold.withAlpha(36),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.amberGold),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Nhắc nghỉ mắt 20-20-20 kèm theo',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Gợi ý thư giãn mắt 20 giây ngay trong thông báo uống nước',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AppColors.mutedInk,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _eyeRestEnabled,
                      activeThumbColor: AppColors.warmPaper,
                      activeTrackColor: AppColors.successSage,
                      onChanged: (val) => setState(() => _eyeRestEnabled = val),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () async {
                  await controller.updateNotificationSchedule(
                    disabledHours: _disabledHours.toList(),
                    eyeRestReminderEnabled: _eyeRestEnabled,
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: AppColors.successSage,
                        content: Text(
                          'Đã cập nhật lịch nhắc ($activeCount mốc giờ hoạt động)!',
                        ),
                      ),
                    );
                    Navigator.of(context).pop();
                  }
                },
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Áp Dụng Lịch Nhắc Thông Báo'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(
                    double.infinity,
                    AppLayout.primaryButtonHeight,
                  ),
                  backgroundColor: AppColors.inkBlue,
                  foregroundColor: AppColors.warmPaper,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPermissionAndTestCard(
    BuildContext context,
    MizubiAppState controller,
  ) {
    final status = _permStatus;
    final notifOk = status?.notificationsEnabled ?? true;
    final exactOk = status?.exactAlarmsEnabled ?? true;
    final pending = status?.pendingCount ?? 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  notifOk
                      ? Icons.verified_user_outlined
                      : Icons.notifications_off_outlined,
                  color: notifOk ? AppColors.successSage : AppColors.brickRed,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    notifOk
                        ? 'Thông báo đã sẵn sàng ($pending mốc đang chờ)'
                        : 'Chưa cấp quyền thông báo',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                      color: notifOk ? AppColors.charcoal : AppColors.brickRed,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              !notifOk
                  ? 'Hãy bấm "Cấp quyền" để Mizubi có thể nhắc bạn uống nước.'
                  : (exactOk
                      ? 'Hẹn giờ chính xác đã bật • Trên Xiaomi/Samsung/Oppo nên đặt Pin ở mức Không hạn chế.'
                      : 'Chưa bật quyền Báo thức & lời nhắc — máy có thể gửi trễ giờ. Bấm "Bật đúng giờ" để khắc phục.'),
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.mutedInk,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (!notifOk || !exactOk)
                  FilledButton.icon(
                    onPressed: () async {
                      await controller.requestNotificationPermissions(
                        requestExactAlarm: true,
                      );
                      await _refreshPermissionStatus();
                    },
                    icon: const Icon(Icons.lock_open_rounded, size: 17),
                    label: Text(!notifOk ? 'Cấp quyền' : 'Bật đúng giờ'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.brickRed,
                      foregroundColor: AppColors.warmPaper,
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                  ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final ok = await controller.sendTestNotification();
                    await _refreshPermissionStatus();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor:
                              ok ? AppColors.successSage : AppColors.brickRed,
                          content: Text(
                            ok
                                ? 'Đã gửi thông báo thử ngay! Hãy kéo thanh trạng thái xuống kiểm tra.'
                                : 'Chưa gửi được — vui lòng cấp quyền thông báo trong Cài đặt máy.',
                          ),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.send_rounded, size: 16),
                  label: const Text('Thử ngay'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final ok =
                        await controller.sendTestNotification(delayed: true);
                    await _refreshPermissionStatus();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor:
                              ok ? AppColors.inkBlue : AppColors.brickRed,
                          content: Text(
                            ok
                                ? 'Đã hẹn thông báo thử sau 5 giây! Bạn có thể bấm Home ra ngoài để kiểm tra.'
                                : 'Chưa hẹn được — vui lòng cấp quyền thông báo và báo thức.',
                          ),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.timer_outlined, size: 16),
                  label: const Text('Hẹn thử 5s'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
