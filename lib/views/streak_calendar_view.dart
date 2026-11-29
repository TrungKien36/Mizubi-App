import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/app_controller.dart';
import 'app_theme.dart';

/// Màn hình Lịch Chuỗi Ngày Uống Nước (StreakCalendarView) đồng bộ thiết kế Figma #18:
/// Lưới lịch tháng T2–CN, xem chi tiết lượng nước/mục tiêu/nghỉ mắt của từng ngày.
class StreakCalendarView extends StatefulWidget {
  const StreakCalendarView({super.key});

  @override
  State<StreakCalendarView> createState() => _StreakCalendarViewState();
}

class _StreakCalendarViewState extends State<StreakCalendarView> {
  late DateTime _displayedMonth;
  late String _selectedDateKey;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _displayedMonth = DateTime(now.year, now.month, 1);
    _selectedDateKey = _formatKey(now);
  }

  String _formatKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  void _shiftMonth(int delta) {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month + delta,
        1,
      );
      _selectedDateKey = _formatKey(_displayedMonth);
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final profile = controller.profile;
    final monthStats = controller.getMonthDailyStats(
      _displayedMonth.year,
      _displayedMonth.month,
    );
    final now = DateTime.now();
    final todayKey = _formatKey(now);

    final selectedStat = monthStats.firstWhere(
      (s) => s.dateKey == _selectedDateKey,
      orElse: () => monthStats.last,
    );
    final selectedSnap = controller.getDailyProgressByKey(selectedStat.dateKey);
    final selectedPct = selectedStat.goalMl <= 0
        ? 0
        : ((selectedStat.totalMl / selectedStat.goalMl) * 100).round();

    // Offset thứ trong tuần (Thứ 2 = 0 ... Chủ Nhật = 6)
    final firstWeekdayOffset = _displayedMonth.weekday - 1;
    final totalCells = firstWeekdayOffset + monthStats.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Lịch Chuỗi Ngày',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. BA THẺ CHỈ SỐ CHUỖI NGÀY
              Row(
                children: [
                  Expanded(
                    child: _buildKpiCard(
                      label: 'Chuỗi hiện tại',
                      value: '${profile.streakDays} ngày',
                      color: AppColors.brickRed,
                      bg: AppColors.brickRed.withAlpha(20),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildKpiCard(
                      label: 'Kỷ lục',
                      value:
                          '${profile.bestStreakDays > profile.streakDays ? profile.bestStreakDays : profile.streakDays} ngày',
                      color: AppColors.amberGold,
                      bg: AppColors.amberGold.withAlpha(28),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildKpiCard(
                      label: 'Check-in',
                      value: '${profile.checkInDays} ngày',
                      color: AppColors.waterBlue,
                      bg: AppColors.waterSoft,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // 2. LƯỚI LỊCH THÁNG T2 - CN
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            onPressed: () => _shiftMonth(-1),
                            icon: const Icon(Icons.chevron_left_rounded),
                            tooltip: 'Tháng trước',
                          ),
                          Expanded(
                            child: Text(
                              'Tháng ${_displayedMonth.month.toString().padLeft(2, '0')}, ${_displayedMonth.year}',
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => _shiftMonth(1),
                            icon: const Icon(Icons.chevron_right_rounded),
                            tooltip: 'Tháng sau',
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Row(
                        children: [
                          _WeekdayLabel('T2'),
                          _WeekdayLabel('T3'),
                          _WeekdayLabel('T4'),
                          _WeekdayLabel('T5'),
                          _WeekdayLabel('T6'),
                          _WeekdayLabel('T7'),
                          _WeekdayLabel('CN'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          mainAxisSpacing: 6,
                          crossAxisSpacing: 6,
                        ),
                        itemCount: totalCells,
                        itemBuilder: (context, index) {
                          if (index < firstWeekdayOffset) {
                            return const SizedBox.shrink();
                          }
                          final stat = monthStats[index - firstWeekdayOffset];
                          final isToday = stat.dateKey == todayKey;
                          final isSelected =
                              stat.dateKey == selectedStat.dateKey;
                          final reached = stat.isGoalReached;
                          final partial = !reached && stat.totalMl > 0;

                          Color fillColor = AppColors.warmPaper;
                          Color borderColor =
                              AppColors.kraftBrown.withAlpha(90);
                          Color textColor = AppColors.mutedInk;

                          if (reached) {
                            fillColor = AppColors.successSage;
                            borderColor = AppColors.successSage;
                            textColor = AppColors.warmPaper;
                          } else if (partial) {
                            fillColor = AppColors.waterSoft;
                            borderColor = AppColors.waterBlue;
                            textColor = AppColors.inkBlue;
                          }
                          if (isToday && !reached) {
                            fillColor = AppColors.amberGold.withAlpha(42);
                            borderColor = AppColors.amberGold;
                            textColor = AppColors.charcoal;
                          }

                          return InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () {
                              setState(() => _selectedDateKey = stat.dateKey);
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: fillColor,
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.charcoal
                                      : borderColor,
                                  width: isSelected ? 2.2 : 1.2,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${stat.date.day}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: textColor,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 22),
                      Wrap(
                        spacing: 12,
                        runSpacing: 6,
                        alignment: WrapAlignment.center,
                        children: [
                          _buildLegendDot(AppColors.successSage, 'Đạt 100%'),
                          _buildLegendDot(AppColors.waterBlue, 'Chưa đủ'),
                          _buildLegendDot(AppColors.amberGold, 'Hôm nay'),
                          _buildLegendDot(AppColors.kraftBrown, 'Chưa ghi'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 3. CHI TIẾT NGÀY ĐANG CHỌN
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: selectedStat.isGoalReached
                        ? AppColors.successSage
                        : AppColors.kraftBrown,
                    width: 1.4,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Chi tiết ngày ${selectedStat.dateLabel}/${selectedStat.date.year}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          StatusPill(
                            icon: selectedStat.isGoalReached
                                ? Icons.check_circle_outline
                                : Icons.water_drop_outlined,
                            label: selectedStat.isGoalReached
                                ? 'Đạt $selectedPct%'
                                : '$selectedPct%',
                            foregroundColor: selectedStat.isGoalReached
                                ? AppColors.successSage
                                : AppColors.inkBlue,
                            backgroundColor: selectedStat.isGoalReached
                                ? AppColors.successSoft
                                : AppColors.waterSoft,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '• Lượng nước ghi nhận: ${selectedStat.totalMl} ml / ${selectedStat.goalMl} ml',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '• Phiên nghỉ mắt 20-20-20: ${selectedSnap?.eyeRestCount ?? 0} phiên',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.mutedInk,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // 4. LUẬT GIỮ CHUỖI NGÀY
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.amberGold.withAlpha(34),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.amberGold),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quy tắc thưởng chuỗi đạt mục tiêu',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Uống đủ 100% mục tiêu từ ngày thứ 2 liên tiếp trở đi sẽ nhận thêm +1 Vé quay Gacha mỗi ngày (tách biệt với Check-in mở app).',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.mutedInk,
                        height: 1.35,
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

  Widget _buildKpiCard({
    required String label,
    required String value,
    required Color color,
    required Color bg,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(130)),
      ),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.mutedInk,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(fontSize: 11.5, color: AppColors.mutedInk),
        ),
      ],
    );
  }
}

class _WeekdayLabel extends StatelessWidget {
  final String text;
  const _WeekdayLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          color: AppColors.mutedInk,
        ),
      ),
    );
  }
}
