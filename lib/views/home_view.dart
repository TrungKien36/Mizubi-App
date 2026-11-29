import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../controllers/app_controller.dart';
import '../models/water_log.dart';
import 'achievements_view.dart';
import 'app_theme.dart';
import 'chibi_character_widget.dart';
import 'custom_drink_sheet.dart';
import 'streak_calendar_view.dart';

/// Màn hình Trang chủ (HomeView) theo phong cách Dark Corporate Chibi:
/// Nhân vật làm trọng tâm, đồng hồ vòng tròn tiến độ nước trực quan, nút Uống nước nổi bật,
/// cảnh báo nhập liệu bất thường và lịch sử hôm nay gọn gàng, dễ sửa/xóa.
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  /// Đồng bộ màu vòng tiến độ lượng nước theo 5 dải ngưỡng chuẩn:
  /// - Dưới 80%: xanh lam
  /// - 80% đến dưới 100%: xanh ngọc
  /// - 100% đến 150%: xanh lá
  /// - Trên 150% đến trước mức khẩn: cam/hổ phách
  /// - Mức khẩn: đỏ gạch
  static Color ringColorFor(HydrationStatus status) {
    switch (status) {
      case HydrationStatus.dehydrated:
      case HydrationStatus.focused:
        return AppColors.waterBlue;
      case HydrationStatus.almostThere:
        return AppColors.tealProgress;
      case HydrationStatus.goalReached:
        return AppColors.successSage;
      case HydrationStatus.exceeded:
        return AppColors.amberWarning;
      case HydrationStatus.urgentCheck:
        return AppColors.brickRed;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final profile = controller.profile;
    final todayLogs = controller.todayLogs;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        title: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AchievementsView()),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Mizubi',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
              ),
              Text(
                controller.styleRankTitle,
                maxLines: 2,
                softWrap: true,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.mutedInk,
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Chuỗi ngày ĐẠT MỤC TIÊU NƯỚC (bấm mở Lịch Chuỗi Ngày)
                Tooltip(
                  message:
                      'Xem Lịch chuỗi đạt 100% nước (Check-in: ${profile.checkInDays} ngày)',
                  child: InkWell(
                    key: const Key('home_streak_pill_btn'),
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const StreakCalendarView(),
                      ),
                    ),
                    child: StatusPill(
                      icon: Icons.local_fire_department,
                      label: '${profile.streakDays}d',
                      foregroundColor: AppColors.brickRed,
                      backgroundColor: AppColors.paperCard,
                      borderColor: AppColors.brickRed.withAlpha(120),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                // Số Vé quay Gacha hiện có (bấm mở Thành tựu nhận thêm vé)
                Tooltip(
                  message: 'Vé quay Gacha • Chạm để xem Thành tựu',
                  child: InkWell(
                    key: const Key('home_achievements_pill_btn'),
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const AchievementsView(),
                      ),
                    ),
                    child: Badge(
                      isLabelVisible: controller.unclaimedAchievementCount > 0,
                      backgroundColor: AppColors.brickRed,
                      label: Text('${controller.unclaimedAchievementCount}'),
                      child: StatusPill(
                        icon: Icons.confirmation_number,
                        label: '${profile.gachaTickets}',
                        foregroundColor: AppColors.charcoal,
                        backgroundColor: AppColors.amberGold.withAlpha(42),
                        borderColor: AppColors.amberGold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16, 6, 16, bottomInset + 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. NHÂN VẬT CHIBI & BONG BÓNG THOẠI GỌN GÀNG
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  controller.randomizeSpeechBubble();
                },
                child: ChibiCharacterWidget(
                  outfit: controller.equippedOutfit,
                  hair: controller.equippedHair,
                  accessory: controller.equippedAccessory,
                  appearance: profile.appearance,
                  desk: controller.equippedDesk,
                  mood: controller.characterMood,
                  expression: controller.activeExpression,
                  waterProgress: controller.waterProgress,
                  reactionTick: controller.reactionTick,
                  celebrationTick: controller.celebrationTick,
                  ssrSparkleTick: controller.ssrSparkleTick,
                  height: 188,
                ),
              ),
              const SizedBox(height: 8),

              // Bong bóng thoại tối đa 2 dòng theo ngữ cảnh trạng thái hiện tại
              _buildSpeechBubble(controller),
              const SizedBox(height: 10),

              // 2. THẺ TIẾN ĐỘ NƯỚC GỌN, DỄ ĐỌC, VÒNG MÀU ĐỒNG BỘ NGƯỠNG
              _buildHydrationGaugeCard(context, controller),
              if (controller.hydrationAlertLevel !=
                  HydrationAlertLevel.none) ...[
                const SizedBox(height: 10),
                _buildHydrationSafetyAlert(controller),
              ],
              const SizedBox(height: 10),

              // 3. CTA CHÍNH NỔI BẬT NHẤT: UỐNG NƯỚC
              FilledButton.icon(
                onPressed: () => _handleAddWater(
                  context,
                  controller,
                  profile.lastUsedPresetMl,
                ),
                icon: const Icon(Icons.water_drop, size: 22),
                label: Text(
                  'Uống nước (+${profile.lastUsedPresetMl}ml)',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: AppColors.inkBlue,
                  foregroundColor: AppColors.warmPaper,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: AppColors.amberGold.withAlpha(140),
                      width: 1.1,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // Các mốc định lượng nhanh (responsive, không vỡ ở màn hình nhỏ / chữ lớn)
              LayoutBuilder(
                builder: (context, constraints) {
                  final textScale = MediaQuery.textScalerOf(context).scale(1.0);
                  final useWrap = constraints.maxWidth < 340 || textScale > 1.25;
                  final presets = [100, 250, 350, 500];

                  Widget buildPresetBtn(int amount) {
                    final isSelected = profile.lastUsedPresetMl == amount;
                    return OutlinedButton(
                      onPressed: () =>
                          _handleAddWater(context, controller, amount),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(68, 48),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 10,
                        ),
                        backgroundColor: isSelected
                            ? AppColors.waterSoft
                            : AppColors.paperCard,
                        foregroundColor: isSelected
                            ? AppColors.inkBlue
                            : AppColors.charcoal,
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.waterBlue
                              : AppColors.kraftBrown,
                          width: isSelected ? 1.6 : 1.1,
                        ),
                      ),
                      child: Text(
                        '+${amount}ml',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              isSelected ? FontWeight.w800 : FontWeight.w600,
                        ),
                      ),
                    );
                  }

                  if (useWrap) {
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: presets
                          .map(
                            (amount) => SizedBox(
                              width: (constraints.maxWidth - 8) / 2,
                              child: buildPresetBtn(amount),
                            ),
                          )
                          .toList(),
                    );
                  }
                  return Row(
                    children: [
                      for (int i = 0; i < presets.length; i++) ...[
                        Expanded(child: buildPresetBtn(presets[i])),
                        if (i < presets.length - 1) const SizedBox(width: 8),
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: 8),

              // 4. HÀNG HÀNH ĐỘNG PHỤ: HOÀN TÁC & NGHỈ MẮT 20 GIÂY
              LayoutBuilder(
                builder: (context, constraints) {
                  final textScale = MediaQuery.textScalerOf(context).scale(1.0);
                  final stacked = constraints.maxWidth < 340 || textScale > 1.3;
                  final eyeCount = controller.todayEyeRestCount
                      .clamp(0, AppController.maxEyeRestPerDay);

                  final undoBtn = OutlinedButton.icon(
                    onPressed: controller.canUndoToday
                        ? () async {
                            HapticFeedback.selectionClick();
                            await controller.undoLastWater();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(controller.speechBubble),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            }
                          }
                        : null,
                    icon: const Icon(Icons.undo, size: 18),
                    label: const Text('Hoàn tác'),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.paperCard,
                    ),
                  );

                  final eyeRestBtn = FilledButton.tonalIcon(
                    onPressed: () => _showEyeRestDialog(context, controller),
                    icon: const Icon(Icons.remove_red_eye_outlined, size: 18),
                    label: Text(
                      'Nghỉ mắt 20s ($eyeCount/${AppController.maxEyeRestPerDay})',
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.amberGold.withAlpha(42),
                      foregroundColor: AppColors.charcoal,
                      side: BorderSide(
                        color: AppColors.amberGold.withAlpha(150),
                      ),
                    ),
                  );

                  if (stacked) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        eyeRestBtn,
                        const SizedBox(height: 8),
                        undoBtn,
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: undoBtn),
                      const SizedBox(width: 10),
                      Expanded(flex: 2, child: eyeRestBtn),
                    ],
                  );
                },
              ),
              const SizedBox(height: 14),

              // 5. LỊCH SỬ UỐNG NƯỚC HÔM NAY + NÚT CHỌN ĐỒ UỐNG TÙY CHỈNH
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Nhật ký nước hôm nay',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${todayLogs.length} lần ghi',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.mutedInk,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    key: const Key('home_custom_drink_btn'),
                    onPressed: () => _showCustomDrinkSheet(context, controller),
                    icon: const Icon(Icons.local_cafe_outlined, size: 17),
                    label: const Text('Đồ uống khác'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      backgroundColor: AppColors.paperCard,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (todayLogs.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Row(
                      children: [
                        Icon(
                          Icons.local_drink_outlined,
                          color: AppColors.kraftBrown,
                          size: 24,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Chưa có lần uống nước nào hôm nay. Bấm "Uống nước" để bắt đầu nhé!',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppColors.mutedInk,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...todayLogs.map(
                  (log) => _buildTodayLogTile(context, controller, log),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Bong bóng thoại giấy ấm gọn gàng tối đa 2 dòng, đồng bộ màu theo trạng thái lượng nước
  Widget _buildSpeechBubble(AppController controller) {
    final expr = controller.activeExpression;
    final status = controller.hydrationStatus;
    Color accent;
    IconData icon;

    if (status == HydrationStatus.urgentCheck) {
      accent = AppColors.brickRed;
      icon = Icons.priority_high_rounded;
    } else if (status == HydrationStatus.exceeded) {
      accent = AppColors.amberWarning;
      icon = Icons.warning_amber_rounded;
    } else if (expr == ChibiExpression.ssrSurprise) {
      accent = AppColors.amberGold;
      icon = Icons.stars_rounded;
    } else if (expr == ChibiExpression.eyeRested) {
      accent = AppColors.successSage;
      icon = Icons.spa_outlined;
    } else if (status == HydrationStatus.goalReached) {
      accent = AppColors.successSage;
      icon = Icons.auto_awesome;
    } else if (status == HydrationStatus.almostThere) {
      accent = AppColors.tealProgress;
      icon = Icons.trending_up_rounded;
    } else if (status == HydrationStatus.dehydrated) {
      accent = AppColors.waterBlue;
      icon = Icons.water_drop_outlined;
    } else {
      accent = AppColors.inkBlue;
      icon = Icons.chat_bubble_outline;
    }

    return Tooltip(
      message: 'Chạm để đổi lời nhắn của ${controller.characterDisplayName}',
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          HapticFeedback.selectionClick();
          controller.randomizeSpeechBubble();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: AppColors.paperCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: accent.withAlpha(140), width: 1.2),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: accent.withAlpha(26),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: accent, size: 17),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  controller.speechBubble,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.3,
                    fontWeight: FontWeight.w600,
                    color: AppColors.charcoal,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Thẻ đo tiến độ nước gọn gàng với vòng tròn đồng bộ màu theo 5 dải ngưỡng & nhãn 6 trạng thái
  Widget _buildHydrationGaugeCard(
    BuildContext context,
    AppController controller,
  ) {
    final todayMl = controller.todayWaterMl;
    final goalMl = controller.todayGoalMl;
    final progress = controller.waterProgress;
    final percentage = controller.waterPercentage;
    final status = controller.hydrationStatus;
    final expr = controller.activeExpression;
    final isGoalClaimed =
        controller.dailyGoalMissionState == MissionState.claimed;
    final ringColor = HomeView.ringColorFor(status);

    Color chipColor;
    Color chipBg;
    IconData chipIcon;

    if (status == HydrationStatus.urgentCheck) {
      chipColor = AppColors.brickRed;
      chipBg = AppColors.brickRed.withAlpha(22);
      chipIcon = Icons.health_and_safety_outlined;
    } else if (status == HydrationStatus.exceeded) {
      chipColor = AppColors.amberWarning;
      chipBg = AppColors.amberWarning.withAlpha(26);
      chipIcon = Icons.warning_amber_rounded;
    } else if (expr == ChibiExpression.ssrSurprise) {
      chipColor = AppColors.amberGold;
      chipBg = AppColors.amberGold.withAlpha(32);
      chipIcon = Icons.auto_awesome;
    } else if (expr == ChibiExpression.eyeRested) {
      chipColor = AppColors.successSage;
      chipBg = AppColors.successSoft;
      chipIcon = Icons.visibility_outlined;
    } else {
      switch (status) {
        case HydrationStatus.dehydrated:
          chipColor = AppColors.brickRed;
          chipBg = AppColors.brickRed.withAlpha(22);
          chipIcon = Icons.battery_2_bar_rounded;
          break;
        case HydrationStatus.focused:
          chipColor = AppColors.waterBlue;
          chipBg = AppColors.waterSoft;
          chipIcon = Icons.schedule_rounded;
          break;
        case HydrationStatus.almostThere:
          chipColor = AppColors.tealProgress;
          chipBg = AppColors.tealSoft;
          chipIcon = Icons.trending_up_rounded;
          break;
        case HydrationStatus.goalReached:
          chipColor = AppColors.successSage;
          chipBg = AppColors.successSoft;
          chipIcon = Icons.verified_rounded;
          break;
        case HydrationStatus.exceeded:
        case HydrationStatus.urgentCheck:
          chipColor = ringColor;
          chipBg = ringColor.withAlpha(24);
          chipIcon = Icons.warning_amber_rounded;
          break;
      }
    }

    final reducedMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Vòng tròn bình nước trực quan đồng bộ màu theo ngưỡng an toàn
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.0, end: progress),
              duration: reducedMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              builder: (context, animVal, _) {
                return Semantics(
                  label: 'Tiến độ uống nước $percentage phần trăm',
                  child: SizedBox(
                    width: 72,
                    height: 72,
                    child: CustomPaint(
                      key: const Key('hydration_progress_ring'),
                      painter: HydrationRingPainter(
                        progress: animVal,
                        ringColor: ringColor,
                        trackColor: AppColors.kraftBrown.withAlpha(70),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.water_drop,
                              size: 14,
                              color: ringColor,
                            ),
                            Text(
                              '$percentage%',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: AppColors.charcoal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(width: 12),

            // Số liệu chi tiết & chip trạng thái
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'LƯỢNG NƯỚC HÔM NAY',
                    style: TextStyle(
                      fontSize: 10.5,
                      letterSpacing: 0.8,
                      fontWeight: FontWeight.w700,
                      color: AppColors.mutedInk,
                    ),
                  ),
                  const SizedBox(height: 1),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${todayMl}ml / ${goalMl}ml',
                      style: const TextStyle(
                        fontSize: 19.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.charcoal,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 5,
                    children: [
                      StatusPill(
                        icon: chipIcon,
                        label: controller.activeExpressionLabel,
                        foregroundColor: chipColor,
                        backgroundColor: chipBg,
                      ),
                      StatusPill(
                        icon: isGoalClaimed
                            ? Icons.check_circle_outline
                            : Icons.confirmation_number_outlined,
                        label: isGoalClaimed
                            ? 'Đã nhận +1 Vé'
                            : 'Đủ 100% +1 Vé',
                        foregroundColor: isGoalClaimed
                            ? AppColors.successSage
                            : AppColors.charcoal,
                        backgroundColor: isGoalClaimed
                            ? AppColors.successSoft
                            : AppColors.amberGold.withAlpha(35),
                        borderColor: isGoalClaimed
                            ? AppColors.successSage.withAlpha(110)
                            : AppColors.amberGold,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Mở Bottom Sheet chọn 6 loại đồ uống & thanh trượt dung tích tùy chỉnh
  void _showCustomDrinkSheet(BuildContext context, AppController controller) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.warmPaper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => CustomDrinkSheet(
        onSubmit: ({
          required drinkType,
          required rawVolumeMl,
          required effectiveWaterMl,
          required note,
        }) =>
            _handleAddWater(
          context,
          controller,
          effectiveWaterMl,
          drinkType: drinkType,
          rawVolumeMl: rawVolumeMl,
          note: note,
        ),
      ),
    );
  }

  /// Xử lý bấm uống nước kèm xác nhận an toàn nếu vượt ngưỡng & rung phản hồi nhẹ
  Future<void> _handleAddWater(
    BuildContext context,
    AppController controller,
    int amountMl, {
    DrinkType drinkType = DrinkType.water,
    int? rawVolumeMl,
    String note = '',
  }) async {
    final projectedLevel = controller.hydrationAlertFor(
      controller.todayWaterMl + amountMl,
    );
    if (projectedLevel != HydrationAlertLevel.none) {
      final shouldContinue = await _confirmUnusualWaterEntry(
        context,
        controller,
        amountMl,
        projectedLevel,
      );
      if (!shouldContinue) return;
    }

    HapticFeedback.lightImpact();
    final grantedTickets = await controller.addWater(
      amountMl,
      drinkType: drinkType,
      rawVolumeMl: rawVolumeMl,
      note: note,
    );
    if (context.mounted && grantedTickets > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.successSage,
          content: Text(
            'Đạt 100% mục tiêu nước! Chuỗi ${controller.profile.streakDays} ngày • Nhận +$grantedTickets Vé Gacha!',
          ),
        ),
      );
    }
  }

  /// Yêu cầu xác nhận khi thao tác sẽ đưa tổng ngày vào vùng nhập liệu bất thường.
  Future<bool> _confirmUnusualWaterEntry(
    BuildContext context,
    AppController controller,
    int amountMl,
    HydrationAlertLevel level,
  ) async {
    final isUrgent = level == HydrationAlertLevel.urgent;
    final response = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          isUrgent
              ? Icons.health_and_safety_outlined
              : Icons.fact_check_outlined,
          color: isUrgent ? AppColors.brickRed : AppColors.amberGold,
        ),
        title: Text(
          isUrgent ? 'Kiểm tra lại lượng nước' : 'Xác nhận lượng vừa nhập',
        ),
        content: Text(
          isUrgent
              ? 'Thêm ${amountMl}ml sẽ đưa tổng hôm nay lên ${controller.todayWaterMl + amountMl}ml, cao bất thường so với mục tiêu ${controller.todayGoalMl}ml. Hãy kiểm tra lại lịch sử hoặc sửa bản ghi nếu bấm nhầm. Đây không phải công cụ chẩn đoán y tế.'
              : 'Thêm ${amountMl}ml sẽ đưa tổng hôm nay lên ${controller.todayWaterMl + amountMl}ml, vượt đáng kể mục tiêu ${controller.todayGoalMl}ml. Bạn có muốn ghi nhận đúng số này không?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Kiểm tra lại'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor:
                  isUrgent ? AppColors.brickRed : AppColors.inkBlue,
            ),
            child: const Text('Vẫn ghi nhận'),
          ),
        ],
      ),
    );
    return response ?? false;
  }

  /// Cảnh báo an toàn có thể nhìn thấy khi tổng nước hôm nay ở mức bất thường.
  Widget _buildHydrationSafetyAlert(AppController controller) {
    final isUrgent =
        controller.hydrationAlertLevel == HydrationAlertLevel.urgent;
    final color = isUrgent ? AppColors.brickRed : AppColors.amberWarning;
    final title = isUrgent
        ? 'Lượng ghi nhận rất cao — cần kiểm tra'
        : 'Bạn đã vượt đáng kể mục tiêu hôm nay';
    final message = isUrgent
        ? 'Ứng dụng đã ghi ${controller.todayWaterMl}ml, cao bất thường so với mục tiêu ${controller.todayGoalMl}ml. Hãy kiểm tra hoặc sửa các bản ghi bên dưới. Nếu con số là chính xác và bạn có đau đầu, buồn nôn/nôn, lú lẫn, co giật hoặc giảm tỉnh táo, hãy liên hệ hỗ trợ y tế khẩn cấp.'
        : 'Bạn đã ghi ${controller.todayWaterMl}ml cho mục tiêu ${controller.todayGoalMl}ml. Hãy kiểm tra lịch sử để tránh nhập lặp; không cần cố uống thêm để tăng tiến độ.';

    return Semantics(
      liveRegion: true,
      label: '$title. $message',
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.warningBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color, width: 1.3),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isUrgent ? Icons.health_and_safety_outlined : Icons.info_outline,
              color: color,
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: isUrgent ? AppColors.brickRed : AppColors.charcoal,
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.charcoal,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Thông tin an toàn, không thay thế tư vấn chẩn đoán hoặc điều trị.',
                    style: TextStyle(fontSize: 11, color: AppColors.mutedInk),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Một dòng lịch sử uống nước với nút Sửa và Xóa có vùng chạm >= 48dp
  Widget _buildTodayLogTile(
    BuildContext context,
    AppController controller,
    WaterLog log,
  ) {
    final timeStr =
        '${log.timestamp.hour.toString().padLeft(2, '0')}:${log.timestamp.minute.toString().padLeft(2, '0')}';
    final drink = log.drinkType;
    final subtitleParts = <String>['Ghi lúc $timeStr'];
    if (drink != DrinkType.water) {
      subtitleParts.add(
        log.rawVolumeMl != null && log.rawVolumeMl != log.amountMl
            ? '${drink.label} (${log.rawVolumeMl}ml)'
            : drink.label,
      );
    }
    if (log.note.isNotEmpty) {
      subtitleParts.add(log.note);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: ListTile(
          contentPadding: const EdgeInsets.only(left: 14, right: 6),
          leading: CircleAvatar(
            radius: 18,
            backgroundColor: drink.color.withAlpha(32),
            child: Icon(
              drink.icon,
              size: 18,
              color: drink.color,
            ),
          ),
          title: Text(
            '+${log.amountMl}ml',
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 14.5,
              color: AppColors.charcoal,
            ),
          ),
          subtitle: Text(
            subtitleParts.join(' • '),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: AppColors.mutedInk),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 20,
                  color: AppColors.inkBlue,
                ),
                tooltip: 'Sửa lượng nước',
                onPressed: () => _showEditLogDialog(context, controller, log),
              ),
              IconButton(
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                icon: const Icon(
                  Icons.delete_outline,
                  size: 20,
                  color: AppColors.brickRed,
                ),
                tooltip: 'Xóa bản ghi',
                onPressed: () => controller.deleteWaterLog(log.id),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Hộp thoại chỉnh sửa lượng nước của một bản ghi đã nhập
  void _showEditLogDialog(
    BuildContext context,
    AppController controller,
    WaterLog log,
  ) {
    final textCtrl = TextEditingController(text: '${log.amountMl}');
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Chỉnh sửa lượng nước',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          content: TextField(
            controller: textCtrl,
            keyboardType: TextInputType.number,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Lượng nước (ml)',
              suffixText: 'ml',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () async {
                final newVal =
                    int.tryParse(textCtrl.text.trim()) ?? log.amountMl;
                Navigator.of(dialogContext).pop();
                await controller.updateWaterLog(log.id, newVal);
              },
              child: const Text('Lưu'),
            ),
          ],
        );
      },
    );
  }

  /// Hộp thoại đếm ngược nghỉ mắt 20 giây theo quy tắc 20-20-20
  void _showEyeRestDialog(BuildContext context, AppController controller) {
    int remainingSeconds = 20;
    Timer? timer;
    bool timerStarted = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            if (!timerStarted) {
              timerStarted = true;
              timer = Timer.periodic(const Duration(seconds: 1), (t) async {
                if (remainingSeconds > 1) {
                  setDialogState(() {
                    remainingSeconds -= 1;
                  });
                } else {
                  t.cancel();
                  final earned = await controller.completeEyeRest();
                  if (dialogContext.mounted) {
                    Navigator.of(dialogContext).pop();
                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                      SnackBar(
                        backgroundColor: earned
                            ? AppColors.successSage
                            : AppColors.inkBlue,
                        content: Text(controller.speechBubble),
                      ),
                    );
                  }
                }
              });
            }

            final doneToday = controller.todayEyeRestCount;
            final canEarnMore = doneToday < AppController.maxEyeRestPerDay;

            return AlertDialog(
              title: const Row(
                children: [
                  Icon(Icons.remove_red_eye_outlined, color: AppColors.inkBlue),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Nghỉ mắt 20-20-20',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Quy tắc 20-20-20: mỗi 20 phút, nhìn xa khoảng 6 mét trong 20 giây để cơ mắt thư giãn hoàn toàn.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13.5, color: AppColors.charcoal),
                  ),
                  const SizedBox(height: 24),
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 100,
                        height: 100,
                        child: CircularProgressIndicator(
                          value: remainingSeconds / 20.0,
                          strokeWidth: 8,
                          color: AppColors.successSage,
                          backgroundColor: AppColors.kraftBrown.withAlpha(70),
                        ),
                      ),
                      Text(
                        '${remainingSeconds}s',
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: AppColors.charcoal,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    canEarnMore
                        ? 'Tiến độ hôm nay: $doneToday/${AppController.maxEyeRestPerDay} phiên (+1 Vé khi hoàn thành)'
                        : 'Đã nhận đủ ${AppController.maxEyeRestPerDay}/${AppController.maxEyeRestPerDay} Vé hôm nay • Nghỉ thêm vẫn tốt cho mắt!',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.mutedInk,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    timer?.cancel();
                    Navigator.of(dialogContext).pop();
                  },
                  child: const Text('Hủy'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

/// Vòng tròn đo lượng nước tối giản, rõ ràng với đường tiến độ bo tròn.
class HydrationRingPainter extends CustomPainter {
  final double progress;
  final Color ringColor;
  final Color trackColor;

  const HydrationRingPainter({
    required this.progress,
    required this.ringColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (min(size.width, size.height) - 10) / 2;

    // Nền vòng đo
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7.0,
    );

    // Cung tiến độ nước
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -pi / 2,
        2 * pi * progress.clamp(0.0, 1.0),
        false,
        Paint()
          ..color = ringColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7.0
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant HydrationRingPainter old) {
    return old.progress != progress ||
        old.ringColor != ringColor ||
        old.trackColor != trackColor;
  }
}
