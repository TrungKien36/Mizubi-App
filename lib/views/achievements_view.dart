import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../controllers/app_controller.dart';
import 'app_theme.dart';

/// Màn hình Bảng Thành Tựu & Lộ Trình 5 Cấp Danh Hiệu (AchievementsView) đồng bộ Figma #19.
class AchievementsView extends StatelessWidget {
  const AchievementsView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final score = controller.totalStyleScore;
    final nextTier = controller.nextStyleRankTier;
    final achievements = controller.achievements;
    final unlockedBadges = achievements.where((a) => a.isCompleted).length;

    final double progressToNext = nextTier == null
        ? 1.0
        : (score / nextTier.minScore).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Thành Tựu & Danh Hiệu',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. THẺ DANH HIỆU HIỆN TẠI NỀN THAN CHÌ
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.charcoalSurface, AppColors.charcoal],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.amberGlow, width: 1.4),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.amberGold,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'DANH HIỆU HIỆN TẠI',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: AppColors.deepCharcoal,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          nextTier == null
                              ? '$scoređ (Tối đa)'
                              : '$score / ${nextTier.minScore} điểm',
                          style: const TextStyle(
                            color: AppColors.amberGlow,
                            fontWeight: FontWeight.w800,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      controller.styleRankTitle,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: AppColors.warmPaper,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      nextTier == null
                          ? 'Bạn đã chạm cấp bậc danh hiệu cao nhất của Mizubi!'
                          : 'Cần thêm ${nextTier.minScore - score} điểm phong cách để đạt [${nextTier.title}]',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.mutedCream,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: progressToNext,
                        minHeight: 8,
                        backgroundColor: const Color(0xFF3D342D),
                        color: AppColors.amberGlow,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 2. LỘ TRÌNH 5 CẤP BẬC DANH HIỆU
              const Text(
                'Lộ trình 5 cấp bậc danh hiệu văn phòng',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              ...AppController.styleRankTiers.map((tier) {
                final unlocked = score >= tier.minScore;
                final isCurrent = controller.styleRankTitle == tier.title;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isCurrent
                          ? AppColors.amberGold.withAlpha(42)
                          : (unlocked
                              ? AppColors.paperCard
                              : AppColors.warmPaper),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isCurrent
                            ? AppColors.amberGold
                            : (unlocked
                                ? AppColors.successSage.withAlpha(140)
                                : AppColors.kraftBrown),
                        width: isCurrent ? 1.6 : 1.0,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: unlocked
                                ? AppColors.successSage
                                : AppColors.kraftBrown,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Cấp ${tier.level}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppColors.warmPaper,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            isCurrent ? '${tier.title} (Đang giữ)' : tier.title,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight:
                                  isCurrent ? FontWeight.w800 : FontWeight.w700,
                              color: unlocked
                                  ? AppColors.charcoal
                                  : AppColors.mutedInk,
                            ),
                          ),
                        ),
                        Text(
                          '${tier.minScore}đ',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: unlocked
                                ? AppColors.successSage
                                : AppColors.mutedInk,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 16),

              // 3. LƯỚI 6 HUY HIỆU THÀNH TỰU (CÓ THƯỞNG VÉ GACHA)
              Text(
                'Huy hiệu thành tựu ($unlockedBadges/${achievements.length} đã đạt)',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              ...achievements.map((ach) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: ach.canClaim
                            ? AppColors.amberGold
                            : (ach.isCompleted
                                ? ach.color.withAlpha(160)
                                : AppColors.kraftBrown),
                        width: ach.canClaim ? 1.8 : 1.1,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 22,
                            backgroundColor: ach.color.withAlpha(28),
                            child: Icon(
                              ach.icon,
                              color: ach.color,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ach.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  ach.subtitle,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.mutedInk,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: LinearProgressIndicator(
                                          value: ach.progress,
                                          minHeight: 6,
                                          backgroundColor:
                                              AppColors.kraftBrown.withAlpha(65),
                                          color: ach.color,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${ach.current > ach.target ? ach.target : ach.current}/${ach.target}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.mutedInk,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          if (ach.canClaim)
                            FilledButton(
                              onPressed: () async {
                                HapticFeedback.mediumImpact();
                                final gained = await controller
                                    .claimAchievementReward(ach.id);
                                if (context.mounted && gained > 0) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      backgroundColor: AppColors.successSage,
                                      content: Text(
                                        'Đã nhận +$gained Vé Gacha từ thành tựu "${ach.title}"!',
                                      ),
                                    ),
                                  );
                                }
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.amberGold,
                                foregroundColor: AppColors.charcoal,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                              ),
                              child: Text('+${ach.rewardTickets} Vé'),
                            )
                          else if (ach.isClaimed)
                            const StatusPill(
                              icon: Icons.check_circle,
                              label: 'Đã nhận',
                              foregroundColor: AppColors.successSage,
                              backgroundColor: AppColors.successSoft,
                            )
                          else
                            StatusPill(
                              icon: Icons.confirmation_number_outlined,
                              label: '+${ach.rewardTickets} Vé',
                              foregroundColor: AppColors.mutedInk,
                              backgroundColor: AppColors.warmPaper,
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
}
