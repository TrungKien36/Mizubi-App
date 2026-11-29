import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/app_controller.dart';
import 'app_theme.dart';

/// Màn hình Quản Lý Lịch Nhắc Thông Báo Chi Tiết (NotificationScheduleView) đồng bộ Figma #20:
/// Xem trước thông báo đẩy, bật/tắt từng khung giờ mỗi 2 giờ và bật/tắt lời nhắc nghỉ mắt 20-20-20.
class NotificationScheduleView extends StatefulWidget {
  const NotificationScheduleView({super.key});

  @override
  State<NotificationScheduleView> createState() =>
      _NotificationScheduleViewState();
}

class _NotificationScheduleViewState extends State<NotificationScheduleView> {
  late Set<int> _disabledHours;
  late bool _eyeRestEnabled;

  @override
  void initState() {
    super.initState();
    final profile = context.read<AppController>().profile;
    _disabledHours = profile.disabledReminderHours.toSet();
    _eyeRestEnabled = profile.eyeRestReminderEnabled;
  }

  String _slotHint(int hour) {
    if (hour <= 9) return 'Khởi động ngày làm việc';
    if (hour <= 11) return 'Giữa buổi sáng • tự hủy nếu đã uống';
    if (hour <= 13) return 'Trước / sau giờ nghỉ trưa';
    if (hour <= 15) return 'Đầu giờ chiều chống buồn ngủ';
    if (hour <= 17) return 'Giữa buổi chiều & nghỉ mắt 20s';
    if (hour <= 19) return 'Tan làm bổ sung nước';
    return 'Buổi tối thư giãn nhẹ nhàng';
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final profile = controller.profile;

    final List<int> allSlots = [];
    for (int h = profile.wakeUpHour; h <= profile.sleepHour; h += 2) {
      allSlots.add(h);
    }
    final activeCount =
        allSlots.where((h) => !_disabledHours.contains(h)).length;
    final sampleHour = allSlots.firstWhere(
      (h) => !_disabledHours.contains(h),
      orElse: () => profile.wakeUpHour,
    );
    final sampleStr = '${sampleHour.toString().padLeft(2, '0')}:00';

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
              // 1. XEM TRƯỚC THÔNG BÁO ĐẨY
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
                        color: AppColors.waterSoft,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Icon(
                        Icons.water_drop_rounded,
                        color: AppColors.inkBlue,
                        size: 20,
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
                                ? 'Đã đến khung giờ $sampleStr! Hãy uống một ngụm nước và cho mắt nghỉ 20 giây nhé!'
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
              const SizedBox(height: 16),

              // 2. BẬT / TẮT TỪNG MỐC GIỜ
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

              // 3. TÙY CHỌN NHẮC NGHỈ MẮT 20-20-20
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
                      onChanged: (val) =>
                          setState(() => _eyeRestEnabled = val),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 4. NÚT ÁP DỤNG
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
                  minimumSize: const Size(double.infinity, 52),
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
}
