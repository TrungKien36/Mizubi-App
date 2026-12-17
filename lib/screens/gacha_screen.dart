import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants.dart';
import '../main.dart';
import '../data/costume_data.dart';
import '../data/water_data.dart';
import '../theme.dart';
import '../widgets/chibi_character_widget.dart';
import '../widgets/drink_and_history_sheets.dart';

class GachaScreen extends StatelessWidget {
  const GachaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = MizubiApp.of(context);
    final profile = controller.profile;
    final remainingPity = MizubiAppState.ssrPityLimit - profile.ssrPityCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Gacha',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          TextButton.icon(
            key: const Key('gacha_history_btn'),
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              backgroundColor: AppColors.warmPaper,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(AppLayout.sheetTopRadius),
                ),
              ),
              builder: (_) => GachaHistorySheet(controller: controller),
            ),
            icon: const Icon(Icons.history_rounded, size: 18),
            label: const Text('Lịch sử'),
          ),
          TextButton.icon(
            onPressed: () => _showProbabilityDialog(context),
            icon: const Icon(Icons.info_outline, size: 18),
            label: const Text('Tỷ lệ'),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            18,
            8,
            18,
            MediaQuery.paddingOf(context).bottom + 28,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildResourceCard(
                      icon: Icons.confirmation_number,
                      accentColor: AppColors.amberGold,
                      title: 'Vé quay hiện có',
                      value: '${profile.gachaTickets} Vé',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildResourceCard(
                      icon: Icons.favorite,
                      accentColor: AppColors.brickRed,
                      title: 'Điểm thân mật',
                      value: '${profile.intimacyPoints} Điểm',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.charcoalSurface, AppColors.charcoal],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.amberGold, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.charcoal.withAlpha(55),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.amberGold.withAlpha(32),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.amberGold.withAlpha(140),
                        ),
                      ),
                      child: const Text(
                        'GACHA NGOẠI TRANG',
                        style: TextStyle(
                          color: AppColors.amberGlow,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Hồ Sơ Ngoại Trang Văn Phòng',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.warmPaper,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      '1 Vé / lượt • Quay x5 bảo đảm ít nhất 1 món SR hoặc SSR. Vật phẩm trùng tự quy đổi thành Điểm thân mật.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.mutedCream,
                        fontSize: 12.5,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _RarityLegendChip(
                          tier: 'R',
                          percent: '${GachaConstants.rDropPercent}%',
                          color: AppColors.rarityR,
                          icon: Icons.circle_outlined,
                        ),
                        _RarityLegendChip(
                          tier: 'SR',
                          percent: '${GachaConstants.srDropPercent}%',
                          color: AppColors.raritySR,
                          icon: Icons.change_history,
                        ),
                        _RarityLegendChip(
                          tier: 'SSR',
                          percent: '${GachaConstants.ssrDropPercent}%',
                          color: AppColors.amberGlow,
                          icon: Icons.auto_awesome,
                          highlighted: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.deepCharcoal,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.kraftBrown.withAlpha(90),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Expanded(
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.shield_outlined,
                                      size: 16,
                                      color: AppColors.amberGlow,
                                    ),
                                    SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        'Bảo hiểm SSR',
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: AppColors.amberGlow,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${profile.ssrPityCount}/${MizubiAppState.ssrPityLimit}',
                                style: const TextStyle(
                                  color: AppColors.warmPaper,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'monospace',
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: profile.ssrPityCount /
                                  MizubiAppState.ssrPityLimit,
                              minHeight: 8,
                              backgroundColor:
                                  AppColors.kraftBrown.withAlpha(45),
                              color: AppColors.amberGold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Còn tối đa $remainingPity lượt quay sẽ chắc chắn nhận vật phẩm SSR.',
                            style: const TextStyle(
                              color: AppColors.mutedCream,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final stacked = constraints.maxWidth <
                                AppLayout.compactGachaButtonsWidth ||
                            MediaQuery.textScalerOf(context).scale(1.0) >
                                AppLayout.extraLargeTextScaleThreshold;
                        final btn1 = FilledButton.icon(
                          onPressed: profile.gachaTickets >=
                                  GachaConstants.singleRollCount
                              ? () => _handleRoll(
                                    context,
                                    controller,
                                    GachaConstants.singleRollCount,
                                  )
                              : null,
                          icon: const Icon(Icons.casino_outlined, size: 19),
                          label: const Text(
                            'Quay x${GachaConstants.singleRollCount}',
                          ),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(
                              AppLayout.minTouchTarget,
                              AppLayout.primaryButtonHeight,
                            ),
                            backgroundColor: AppColors.warmPaper,
                            foregroundColor: AppColors.charcoal,
                            disabledBackgroundColor:
                                AppColors.warmPaper.withAlpha(65),
                            disabledForegroundColor:
                                AppColors.warmPaper.withAlpha(140),
                          ),
                        );

                        final btn5 = FilledButton.icon(
                          onPressed: profile.gachaTickets >=
                                  GachaConstants.multiRollCount
                              ? () => _handleRoll(
                                    context,
                                    controller,
                                    GachaConstants.multiRollCount,
                                  )
                              : null,
                          icon: const Icon(Icons.auto_awesome, size: 19),
                          label: const Text(
                            'Quay x${GachaConstants.multiRollCount}',
                          ),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(
                              AppLayout.minTouchTarget,
                              AppLayout.primaryButtonHeight,
                            ),
                            backgroundColor: AppColors.amberGold,
                            foregroundColor: AppColors.charcoal,
                            disabledBackgroundColor:
                                AppColors.amberGold.withAlpha(60),
                            disabledForegroundColor:
                                AppColors.warmPaper.withAlpha(140),
                          ),
                        );

                        if (stacked) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [btn5, const SizedBox(height: 10), btn1],
                          );
                        }
                        return Row(
                          children: [
                            Expanded(child: btn1),
                            const SizedBox(width: 10),
                            Expanded(child: btn5),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'Nhiệm vụ nhận Vé hàng ngày',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              _buildMissionTile(
                icon: Icons.water_drop_outlined,
                accentColor: AppColors.waterBlue,
                title: 'Đạt 100% mục tiêu nước ngày',
                subtitle:
                    'Tiến độ: ${controller.todayWaterMl}ml / ${controller.todayGoalMl}ml',
                rewardText: '+1 Vé',
                state: controller.dailyGoalMissionState,
              ),
              const SizedBox(height: 8),
              _buildMissionTile(
                icon: Icons.local_fire_department_outlined,
                accentColor: AppColors.brickRed,
                title: 'Giữ chuỗi đạt mục tiêu từ ngày thứ 2',
                subtitle:
                    'Chuỗi đạt chuẩn hiện tại: ${profile.streakDays} ngày liên tiếp',
                rewardText: '+1 Vé/ngày',
                state: controller.streakMissionState,
              ),
              const SizedBox(height: 8),
              _buildMissionTile(
                icon: Icons.remove_red_eye_outlined,
                accentColor: AppColors.successSage,
                title: 'Nghỉ mắt 20 giây (Tối đa 3 phiên/ngày)',
                subtitle:
                    'Đã hoàn thành: ${controller.todayEyeRestCount.clamp(0, MizubiAppState.maxEyeRestPerDay)}/${MizubiAppState.maxEyeRestPerDay} phiên hôm nay',
                rewardText: '+1 Vé/phiên',
                state: controller.eyeRestMissionState,
                progressBadge:
                    '${controller.todayEyeRestCount.clamp(0, MizubiAppState.maxEyeRestPerDay)}/${MizubiAppState.maxEyeRestPerDay}',
              ),
              const SizedBox(height: 24),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  const Text(
                    'Cửa hàng Điểm Thân Mật',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () =>
                        _showDirectCostumeRedeemDialog(context, controller),
                    icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                    label: const Text('Đổi ngoại trang'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: AppColors.amberGold.withAlpha(38),
                        child: const Icon(
                          Icons.confirmation_number,
                          color: AppColors.amberGold,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Đổi +1 Vé Quay Gacha',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14.5,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Tiêu điểm tích lũy từ vật phẩm trùng lặp',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.mutedInk,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.tonal(
                        onPressed: profile.intimacyPoints >=
                                MizubiAppState.ticketIntimacyCost
                            ? () async {
                                HapticFeedback.lightImpact();
                                await controller.exchangeIntimacyForTicket();
                              }
                            : null,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.inkBlue,
                          foregroundColor: AppColors.warmPaper,
                        ),
                        child: const Text(
                          '${MizubiAppState.ticketIntimacyCost}đ',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              ...DeskCatalog.allDesks.map((desk) {
                final isOwned = controller.isDeskUnlocked(desk.id);
                final isEquipped = profile.equippedDeskId == desk.id;
                final canAfford = profile.intimacyPoints >= desk.intimacyCost;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: isEquipped
                            ? AppColors.successSage
                            : AppColors.kraftBrown,
                        width: isEquipped ? 1.8 : 1.1,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () => showDialog<void>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                backgroundColor: AppColors.charcoal,
                                contentPadding: const EdgeInsets.all(14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: BorderSide(
                                    color: desk.borderColor,
                                    width: 1.5,
                                  ),
                                ),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: AspectRatio(
                                        aspectRatio: 16 / 9,
                                        child: Image.asset(
                                          desk.assetPath,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              Container(
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [
                                                  desk.topGradient,
                                                  desk.bottomGradient,
                                                ],
                                              ),
                                            ),
                                            child: Icon(
                                              desk.icon,
                                              color: AppColors.amberGlow,
                                              size: 40,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      desk.name,
                                      style: const TextStyle(
                                        color: AppColors.warmPaper,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      desk.description,
                                      style: const TextStyle(
                                        color: AppColors.mutedCream,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ],
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.of(ctx).pop(),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.amberGlow,
                                    ),
                                    child: const Text('Đóng'),
                                  ),
                                  if (!isEquipped)
                                    FilledButton(
                                      onPressed: (isOwned || canAfford)
                                          ? () {
                                              Navigator.of(ctx).pop();
                                              controller
                                                  .unlockOrEquipDesk(desk);
                                            }
                                          : null,
                                      style: FilledButton.styleFrom(
                                        backgroundColor: AppColors.amberGold,
                                        foregroundColor: AppColors.charcoal,
                                      ),
                                      child: Text(
                                        isOwned
                                            ? 'Áp dụng nền'
                                            : 'Mua (${desk.intimacyCost}đ)',
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            child: Container(
                              width: 68,
                              height: 48,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    desk.topGradient,
                                    desk.bottomGradient,
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: desk.borderColor,
                                  width: 1.3,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.asset(
                                    desk.assetPath,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Icon(
                                      desk.icon,
                                      color: AppColors.amberGlow,
                                      size: 20,
                                    ),
                                  ),
                                  Positioned(
                                    right: 3,
                                    bottom: 3,
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: BoxDecoration(
                                        color:
                                            AppColors.charcoal.withAlpha(185),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Icon(
                                        Icons.zoom_in_rounded,
                                        size: 11,
                                        color: AppColors.warmPaper,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  desk.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  desk.description,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.mutedInk,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (isEquipped)
                            const StatusPill(
                              icon: Icons.check_circle,
                              label: 'Đang dùng',
                              foregroundColor: AppColors.successSage,
                              backgroundColor: AppColors.successSoft,
                            )
                          else
                            FilledButton.tonal(
                              onPressed: (isOwned || canAfford)
                                  ? () => controller.unlockOrEquipDesk(desk)
                                  : null,
                              style: FilledButton.styleFrom(
                                backgroundColor: isOwned
                                    ? AppColors.inkBlue
                                    : AppColors.amberGold.withAlpha(45),
                                foregroundColor: isOwned
                                    ? AppColors.warmPaper
                                    : AppColors.charcoal,
                              ),
                              child: Text(
                                isOwned ? 'Dùng' : '${desk.intimacyCost}đ',
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResourceCard({
    required IconData icon,
    required Color accentColor,
    required String title,
    required String value,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: accentColor.withAlpha(30),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: accentColor, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.mutedInk,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.charcoal,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMissionTile({
    required IconData icon,
    required Color accentColor,
    required String title,
    required String subtitle,
    required String rewardText,
    required MissionState state,
    String? progressBadge,
  }) {
    late IconData stateIcon;
    late Color fg;
    late Color bg;
    late String label;

    switch (state) {
      case MissionState.claimed:
        stateIcon = Icons.check_circle_outline;
        fg = AppColors.successSage;
        bg = AppColors.successSoft;
        label = 'Đã nhận';
        break;
      case MissionState.inProgress:
        stateIcon = Icons.timelapse_rounded;
        fg = AppColors.inkBlue;
        bg = AppColors.waterSoft;
        label =
            progressBadge != null ? 'Đang làm ($progressBadge)' : 'Đang làm';
        break;
      case MissionState.notStarted:
        stateIcon = Icons.confirmation_number_outlined;
        fg = AppColors.charcoal;
        bg = AppColors.amberGold.withAlpha(36);
        label = rewardText;
        break;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: accentColor.withAlpha(24),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: accentColor, size: 21),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.mutedInk,
                    ),
                  ),
                  const SizedBox(height: 8),
                  StatusPill(
                    icon: stateIcon,
                    label: label,
                    foregroundColor: fg,
                    backgroundColor: bg,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleRoll(
    BuildContext context,
    MizubiAppState controller,
    int count,
  ) async {
    final results = await controller.rollGacha(count);
    if (!context.mounted || results.isEmpty) return;

    final hasSsr = results.any((r) => r.item.rarity == Rarity.ssr);
    if (hasSsr) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.mediumImpact();
    }

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => GachaRevealDialog(
        results: results,
        controller: controller,
      ),
    );
  }

  void _showDirectCostumeRedeemDialog(
    BuildContext context,
    MizubiAppState controller,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        final lockedItems = CostumeCatalog.allItems
            .where(
              (item) =>
                  !controller.isUnlocked(item.id) &&
                  item.isRedeemableWithIntimacy,
            )
            .toList();

        return AlertDialog(
          title: const Text(
            'Đổi Ngoại Trang R / SR',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: AppColors.amberGold.withAlpha(32),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.amberGold.withAlpha(140),
                    ),
                  ),
                  child: const Text(
                    'Vật phẩm SSR chỉ mở khóa độc quyền qua Quay Gacha (Bảo hiểm ${GachaConstants.ssrPityLimit} lượt).',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.charcoal,
                    ),
                  ),
                ),
                Flexible(
                  child: lockedItems.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            'Bạn đã sở hữu toàn bộ ngoại trang R & SR! Hãy quay Gacha để săn thêm SSR nhé.',
                            textAlign: TextAlign.center,
                          ),
                        )
                      : ListView.separated(
                          shrinkWrap: true,
                          itemCount: lockedItems.length,
                          separatorBuilder: (_, __) =>
                              const Divider(height: 12),
                          itemBuilder: (context, index) {
                            final item = lockedItems[index];
                            final canAfford =
                                controller.profile.intimacyPoints >=
                                    item.shopIntimacyCost;
                            return Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: item.placeholderColor,
                                  child: Icon(
                                    item.placeholderIcon,
                                    color: AppColors.warmPaper,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '[${item.rarityLabel}] ${item.name}',
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        '${item.categoryLabel} • +${item.styleScore}đ phong cách',
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          color: AppColors.mutedInk,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                FilledButton.tonal(
                                  onPressed: canAfford
                                      ? () async {
                                          await controller
                                              .redeemCostumeWithIntimacy(item);
                                          if (dialogContext.mounted) {
                                            Navigator.of(dialogContext).pop();
                                          }
                                        }
                                      : null,
                                  child: Text('${item.shopIntimacyCost}đ'),
                                ),
                              ],
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Đóng'),
            ),
          ],
        );
      },
    );
  }

  void _showProbabilityDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Bảng Tỷ Lệ & Luật Bảo Hiểm',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildRateRow(
                  'SSR — Siêu hiếm',
                  '${GachaConstants.ssrDropPercent}%',
                  'Trùng: +${GachaConstants.duplicatePointsSSR} Điểm • Bảo hiểm ${GachaConstants.ssrPityLimit} lượt chắc chắn SSR',
                  AppColors.raritySSR,
                ),
                const SizedBox(height: 8),
                _buildRateRow(
                  'SR — Cao cấp',
                  '${GachaConstants.srDropPercent}%',
                  'Trùng: +${GachaConstants.duplicatePointsSR} Điểm • Quay x${GachaConstants.multiRollCount} bảo đảm tối thiểu 1 SR/SSR',
                  AppColors.raritySR,
                ),
                const SizedBox(height: 8),
                _buildRateRow(
                  'R — Tiêu chuẩn',
                  '${GachaConstants.rDropPercent}%',
                  'Trùng: +${GachaConstants.duplicatePointsR} Điểm thân mật',
                  AppColors.rarityR,
                ),
                const Divider(height: 24),
                Text(
                  'Danh sách ${CostumeCatalog.allItems.length} vật phẩm trong bể Gacha:',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 8),
                ...CostumeCatalog.allItems.map(
                  (item) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3.5),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.forRarity(item.rarity),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            item.rarityLabel,
                            style: const TextStyle(
                              color: AppColors.warmPaper,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${item.name} (${item.styleScore}đ)',
                            style: const TextStyle(fontSize: 12.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Đóng'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRateRow(
    String rarity,
    String percent,
    String duplicateRule,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: color.withAlpha(22),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withAlpha(120)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rarity,
                  style: TextStyle(fontWeight: FontWeight.w800, color: color),
                ),
                Text(
                  duplicateRule,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.mutedInk,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            percent,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _RarityLegendChip extends StatelessWidget {
  final String tier;
  final String percent;
  final Color color;
  final IconData icon;
  final bool highlighted;

  const _RarityLegendChip({
    required this.tier,
    required this.percent,
    required this.color,
    required this.icon,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withAlpha(highlighted ? 42 : 24),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withAlpha(highlighted ? 220 : 140),
          width: highlighted ? 1.4 : 1.0,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            '$tier $percent',
            style: TextStyle(
              color: highlighted ? AppColors.amberGlow : AppColors.warmPaper,
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }
}

class GachaRevealDialog extends StatefulWidget {
  final List<GachaRollResult> results;
  final MizubiAppState controller;

  const GachaRevealDialog({
    super.key,
    required this.results,
    required this.controller,
  });

  static List<GachaRollResult> sortResultsByRarity(
    List<GachaRollResult> input,
  ) {
    int rank(Rarity r) {
      switch (r) {
        case Rarity.ssr:
          return GachaConstants.raritySortRankSsr;
        case Rarity.sr:
          return GachaConstants.raritySortRankSr;
        case Rarity.r:
          return GachaConstants.raritySortRankR;
      }
    }

    final indexed = input.asMap().entries.toList()
      ..sort((a, b) {
        final byRarity =
            rank(a.value.item.rarity).compareTo(rank(b.value.item.rarity));
        return byRarity != 0 ? byRarity : a.key.compareTo(b.key);
      });
    return indexed.map((e) => e.value).toList();
  }

  @override
  State<GachaRevealDialog> createState() => _GachaRevealDialogState();
}

class _GachaRevealDialogState extends State<GachaRevealDialog> {
  late final List<GachaRollResult> _sortedResults;
  int _revealedCount = 0;
  Timer? _revealTimer;

  bool get _allRevealed => _revealedCount >= _sortedResults.length;

  @override
  void initState() {
    super.initState();
    _sortedResults = GachaRevealDialog.sortResultsByRarity(widget.results);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final reducedMotion =
          MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      if (reducedMotion || _sortedResults.length == 1) {
        setState(() => _revealedCount = _sortedResults.length);
        return;
      }
      setState(() => _revealedCount = 1);
      _revealTimer = Timer.periodic(AppDurations.gachaRevealStep, (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }
        if (_revealedCount >= _sortedResults.length) {
          timer.cancel();
        } else {
          setState(() => _revealedCount += 1);
        }
      });
    });
  }

  void _skipAnimation() {
    _revealTimer?.cancel();
    setState(() => _revealedCount = _sortedResults.length);
  }

  void _showItemDetail(BuildContext context, CostumeItem item) {
    final tierColor = AppColors.forRarity(item.rarity);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.charcoal,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: tierColor, width: 1.6),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: tierColor,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                item.rarityLabel,
                style: const TextStyle(
                  color: AppColors.charcoal,
                  fontWeight: FontWeight.w900,
                  fontSize: 11,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                item.name,
                style: const TextStyle(
                  color: AppColors.warmPaper,
                  fontWeight: FontWeight.w800,
                  fontSize: 15.5,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${item.categoryLabel} • +${item.styleScore}đ phong cách',
              style: TextStyle(
                color: tierColor,
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              item.description,
              style: const TextStyle(
                color: AppColors.warmPaper,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: TextButton.styleFrom(foregroundColor: AppColors.amberGlow),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _revealTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasSsr = _sortedResults.any((r) => r.item.rarity == Rarity.ssr);
    final reducedMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    return AlertDialog(
      backgroundColor: AppColors.charcoal,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: hasSsr ? AppColors.amberGlow : AppColors.amberGold,
          width: hasSsr ? 2.2 : 1.3,
        ),
      ),
      title: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(
              hasSsr ? Icons.auto_awesome : Icons.casino_outlined,
              color: hasSsr ? AppColors.amberGlow : AppColors.kraftBrown,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              hasSsr
                  ? 'Chúc mừng! Bạn nhận được SSR'
                  : 'Kết quả quay x${_sortedResults.length}',
              style: TextStyle(
                color: hasSsr ? AppColors.amberGlow : AppColors.warmPaper,
                fontWeight: FontWeight.w800,
                fontSize: 16.5,
              ),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hasSsr) ...[
                ChibiCharacterWidget(
                  outfit: widget.controller.equippedOutfit,
                  hair: widget.controller.equippedHair,
                  accessory: widget.controller.equippedAccessory,
                  appearance: widget.controller.profile.appearance,
                  desk: widget.controller.equippedDesk,
                  mood: 'Bất ngờ SSR',
                  expression: ChibiExpression.ssrSurprise,
                  ssrSparkleTick: widget.controller.ssrSparkleTick,
                  height: 132,
                  showDeskBadge: false,
                  enableIdleAnimation: false,
                ),
                const SizedBox(height: 10),
              ],
              ...List.generate(_sortedResults.length, (index) {
                final visible = index < _revealedCount;
                final res = _sortedResults[index];
                final item = res.item;
                final tierColor = AppColors.forRarity(item.rarity);
                final isSsr = item.rarity == Rarity.ssr;

                return AnimatedOpacity(
                  duration: reducedMotion
                      ? Duration.zero
                      : AppDurations.gachaRevealOpacity,
                  opacity: visible ? 1.0 : AppLayout.gachaHiddenOpacity,
                  child: AnimatedScale(
                    duration: reducedMotion
                        ? Duration.zero
                        : AppDurations.gachaRevealScale,
                    scale: visible ? 1.0 : AppLayout.gachaHiddenScale,
                    child: Tooltip(
                      message: '${item.name} — ${item.description}',
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => _showItemDetail(context, item),
                        child: Container(
                          key: ValueKey('gacha_result_card_$index'),
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: EdgeInsets.all(isSsr ? 13 : 10),
                          decoration: BoxDecoration(
                            gradient: isSsr
                                ? LinearGradient(
                                    colors: [
                                      AppColors.amberGold.withAlpha(65),
                                      AppColors.charcoalElevated,
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                : null,
                            color: isSsr ? null : AppColors.charcoalSurface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSsr
                                  ? AppColors.amberGlow
                                  : tierColor.withAlpha(160),
                              width: isSsr ? 2.2 : 1.1,
                            ),
                            boxShadow: isSsr
                                ? [
                                    BoxShadow(
                                      color: AppColors.amberGlow.withAlpha(75),
                                      blurRadius: 10,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: isSsr ? 50 : 42,
                                height: isSsr ? 50 : 42,
                                decoration: BoxDecoration(
                                  color: item.placeholderColor
                                      .withAlpha(isSsr ? 85 : 55),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color:
                                        isSsr ? AppColors.amberGlow : tierColor,
                                    width: isSsr ? 1.8 : 1.2,
                                  ),
                                ),
                                child: Icon(
                                  item.placeholderIcon,
                                  color: AppColors.warmPaper,
                                  size: isSsr ? 26 : 21,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 4,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isSsr
                                                ? AppColors.amberGlow
                                                : tierColor,
                                            borderRadius:
                                                BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            isSsr ? '★ SSR' : item.rarityLabel,
                                            style: const TextStyle(
                                              color: AppColors.charcoal,
                                              fontWeight: FontWeight.w900,
                                              fontSize: 10.5,
                                              fontFamily: 'monospace',
                                            ),
                                          ),
                                        ),
                                        Text(
                                          item.categoryLabel,
                                          style: const TextStyle(
                                            color: AppColors.mutedCream,
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item.name,
                                      maxLines: isSsr ? null : 2,
                                      overflow: isSsr
                                          ? TextOverflow.visible
                                          : TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: isSsr
                                            ? AppColors.amberGlow
                                            : AppColors.warmPaper,
                                        fontWeight: FontWeight.w800,
                                        fontSize: isSsr ? 15 : 13.5,
                                        height: 1.25,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      res.isDuplicate
                                          ? 'Đã sở hữu • Quy đổi +${res.intimacyGained} Điểm thân mật'
                                          : (res.wasPityTriggered
                                              ? 'Bảo hiểm SSR • Đã thêm vào Phòng đồ'
                                              : 'Mở khóa MỚI • Đã thêm vào Phòng đồ'),
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: res.isDuplicate
                                            ? AppColors.mutedCream
                                            : AppColors.amberGlow,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
      actions: [
        if (!_allRevealed)
          TextButton(
            onPressed: _skipAnimation,
            style: TextButton.styleFrom(foregroundColor: AppColors.amberGlow),
            child: const Text('Bỏ qua'),
          ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.amberGold,
            foregroundColor: AppColors.charcoal,
          ),
          child: const Text('Xác nhận'),
        ),
      ],
    );
  }
}
