import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/app_controller.dart';
import '../models/user_profile.dart';
import 'achievements_view.dart';
import 'app_theme.dart';
import 'character_setup_view.dart';
import 'chibi_character_widget.dart';
import 'notification_schedule_view.dart';
import 'onboarding_view.dart';

/// Màn hình Cài đặt thông minh (SettingsView) đồng bộ ngôn ngữ thiết kế Dark Corporate Chibi.
class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  late TextEditingController _weightController;
  late int _wakeUpHour;
  late int _sleepHour;
  bool _showHiddenDemo = false;

  @override
  void initState() {
    super.initState();
    final profile = context.read<AppController>().profile;
    _weightController = TextEditingController(
      text: profile.weightKg.toStringAsFixed(0),
    );
    _wakeUpHour = profile.wakeUpHour;
    _sleepHour = profile.sleepHour;
  }

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  int get _calculatedGoalMl {
    final weight = double.tryParse(_weightController.text) ?? 60.0;
    return (weight * 30).round();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();

    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onTap: () {
            setState(() {
              _showHiddenDemo = !_showHiddenDemo;
            });
          },
          child: const Text(
            'Cài Đặt Thông Minh',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 0. HỒ SƠ NHÂN VẬT & NÚT CHỈNH SỬA (TÊN, GIỚI TÍNH, TÓC, MÀU TÓC, TÔNG DA)
              _buildCharacterProfileCard(context, controller),
              const SizedBox(height: 16),

              // 1. TỰ TÍNH MỤC TIÊU NƯỚC THEO CÂN NẶNG (CÂN NẶNG * 30ML)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.monitor_weight_outlined,
                            color: AppColors.inkBlue,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Mục tiêu nước theo cân nặng',
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Khuyến nghị cơ bản = Cân nặng (kg) × 30ml. Khi thay đổi, các ngày lịch sử trước đó vẫn giữ nguyên mục tiêu cũ.',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppColors.mutedInk,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _weightController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Cân nặng của bạn (kg)',
                          suffixText: 'kg',
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.waterSoft,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.waterBlue.withAlpha(90),
                          ),
                        ),
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            const Text(
                              'Mục tiêu nước hôm nay:',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              '${_calculatedGoalMl}ml / ngày',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.inkBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 2. KHUNG GIỜ THỨC DẬY - ĐI NGỦ ĐỂ LẬP LỊCH THÔNG BÁO
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.notifications_active_outlined,
                            color: AppColors.amberGold,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Lịch nhắc uống nước tự động',
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Nhắc mỗi 2 giờ trong khung giờ làm việc. Khi bạn ghi nhận uống nước trên App, chỉ mốc thông báo kế tiếp trong ngày bị hủy mà không ảnh hưởng lịch ngày mai.',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppColors.mutedInk,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 16),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final stacked = constraints.maxWidth < 310 ||
                              MediaQuery.textScalerOf(context).scale(1.0) > 1.3;
                          final wakeSelector = _buildHourSelector(
                            label: 'Giờ thức dậy',
                            icon: Icons.wb_sunny_outlined,
                            currentHour: _wakeUpHour,
                            onChanged: (val) {
                              if (val != null && val < _sleepHour) {
                                setState(() => _wakeUpHour = val);
                              }
                            },
                          );
                          final sleepSelector = _buildHourSelector(
                            label: 'Giờ đi ngủ',
                            icon: Icons.bedtime_outlined,
                            currentHour: _sleepHour,
                            onChanged: (val) {
                              if (val != null && val > _wakeUpHour) {
                                setState(() => _sleepHour = val);
                              }
                            },
                          );
                          if (stacked) {
                            return Column(
                              children: [
                                wakeSelector,
                                const SizedBox(height: 12),
                                sleepSelector,
                              ],
                            );
                          }
                          return Row(
                            children: [
                              Expanded(child: wakeSelector),
                              const SizedBox(width: 12),
                              Expanded(child: sleepSelector),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        key: const Key('settings_notification_schedule_btn'),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const NotificationScheduleView(),
                          ),
                        ),
                        icon: const Icon(Icons.tune_rounded, size: 18),
                        label: const Text('Bật / tắt từng mốc giờ thông báo'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Nút Lưu cài đặt
              FilledButton.icon(
                onPressed: () async {
                  final weight =
                      (double.tryParse(_weightController.text) ?? 60.0)
                          .clamp(30.0, 200.0);
                  await controller.updateSmartSettings(
                    weightKg: weight,
                    wakeUpHour: _wakeUpHour,
                    sleepHour: _sleepHour,
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: AppColors.successSage,
                        content: Text(
                          'Đã lưu cài đặt! Mục tiêu mới: ${controller.profile.dailyGoalMl}ml/ngày (${_wakeUpHour}h - ${_sleepHour}h)',
                        ),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.save_outlined),
                label: const Text('Lưu Cài Đặt & Cập Nhật Lịch Nhắc'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 52),
                  backgroundColor: AppColors.inkBlue,
                  foregroundColor: AppColors.warmPaper,
                ),
              ),
              const SizedBox(height: 24),

              // 3. CHẾ ĐỘ DEMO THUYẾT TRÌNH ĐỒ ÁN
              Card(
                child: Theme(
                  data: Theme.of(context)
                      .copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    initiallyExpanded: _showHiddenDemo,
                    leading: const Icon(
                      Icons.science_outlined,
                      color: AppColors.amberGold,
                    ),
                    title: const Text(
                      'Chế độ Demo thuyết trình đồ án',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: const Text(
                      'Tạo nhanh vé quay và dữ liệu mẫu 3 tháng để kiểm thử',
                      style: TextStyle(fontSize: 11.5),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Cộng ngay +10 Vé Gacha, +120 Điểm thân mật và nạp dữ liệu mẫu 3 tháng cho biểu đồ Thống kê (7 ngày / 1 tháng / 3 tháng).',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.mutedInk,
                              ),
                            ),
                            const SizedBox(height: 12),
                            FilledButton.tonalIcon(
                              onPressed: () async {
                                await controller.triggerDemoFastForward();
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      backgroundColor: AppColors.charcoal,
                                      content: Text(
                                        'Đã kích hoạt Demo: +10 Vé Gacha, +120 Điểm thân mật & dữ liệu mẫu 3 tháng!',
                                      ),
                                    ),
                                  );
                                }
                              },
                              icon: const Icon(Icons.fast_forward),
                              label: const Text('Demo: +10 Vé & Tua nhanh'),
                              style: FilledButton.styleFrom(
                                backgroundColor:
                                    AppColors.amberGold.withAlpha(48),
                                foregroundColor: AppColors.charcoal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 4. TIỆN ÍCH MỞ RỘNG: THÀNH TỰU & GIỚI THIỆU APP
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.emoji_events_outlined,
                        color: AppColors.amberGold,
                      ),
                      title: const Text(
                        'Thành tựu & Danh hiệu văn phòng',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        'Hiện tại: ${controller.styleRankTitle} (${controller.totalStyleScore}đ)',
                        style: const TextStyle(fontSize: 11.5),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AchievementsView(),
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(
                        Icons.auto_stories_outlined,
                        color: AppColors.inkBlue,
                      ),
                      title: const Text(
                        'Xem lại giới thiệu Mizubi',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: const Text(
                        'Phiên bản v1.1.0 • 100% Offline • 24 ngoại trang',
                        style: TextStyle(fontSize: 11.5),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const OnboardingView(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Thẻ hiển thị tên, thông tin diện mạo và thumbnail nhân vật trong Cài đặt
  Widget _buildCharacterProfileCard(
    BuildContext context,
    AppController controller,
  ) {
    final profile = controller.profile;
    final appearance = profile.appearance;
    final hairName = appearance.resolvedBaseHair.name;
    final colorName =
        CharacterCreationCatalog.getHairColorById(profile.baseHairColor).name;
    final skinName = appearance.resolvedSkinTone.name.trim();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 84,
                  height: 102,
                  child: ChibiCharacterWidget(
                    outfit: controller.equippedOutfit,
                    hair: controller.equippedHair,
                    accessory: controller.equippedAccessory,
                    appearance: appearance,
                    desk: controller.equippedDesk,
                    mood: controller.characterMood,
                    expression: controller.activeExpression,
                    height: 102,
                    showDeskBadge: false,
                    enableIdleAnimation: false,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'HỒ SƠ NHÂN VẬT',
                        style: TextStyle(
                          fontSize: 11,
                          letterSpacing: 0.9,
                          fontWeight: FontWeight.w800,
                          color: AppColors.mutedInk,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        controller.characterDisplayName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.charcoal,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${appearance.gender.label} • $hairName ($colorName) • Da $skinName',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.mutedInk,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Danh hiệu: ${controller.styleRankTitle}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.inkBlue,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const CharacterSetupView(isEditing: true),
                  ),
                );
              },
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('Đổi tên & ngoại hình nhân vật'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHourSelector({
    required String label,
    required IconData icon,
    required int currentHour,
    required ValueChanged<int?> onChanged,
  }) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20, color: AppColors.inkBlue),
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: currentHour,
          isExpanded: true,
          dropdownColor: AppColors.paperCard,
          items: List.generate(24, (hour) {
            return DropdownMenuItem(
              value: hour,
              child: Text('${hour.toString().padLeft(2, '0')}:00'),
            );
          }),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
