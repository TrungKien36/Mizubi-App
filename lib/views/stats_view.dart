import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../controllers/app_controller.dart';
import 'achievements_view.dart';
import 'app_theme.dart';
import 'streak_calendar_view.dart';

/// Màn hình Thống kê lượng nước hỗ trợ 3 khung quan sát: 7 ngày, 1 tháng (30 ngày) và 3 tháng (90 ngày).
/// Mỗi ngày được đánh giá theo đúng snapshot mục tiêu của chính ngày đó.
class StatsView extends StatefulWidget {
  const StatsView({super.key});

  @override
  State<StatsView> createState() => _StatsViewState();
}

class _StatsViewState extends State<StatsView> {
  StatsPeriod _selectedPeriod = StatsPeriod.week7;

  String get _appBarTitle {
    switch (_selectedPeriod) {
      case StatsPeriod.week7:
        return 'Thống Kê 7 Ngày';
      case StatsPeriod.month30:
        return 'Thống Kê 1 Tháng';
      case StatsPeriod.quarter90:
        return 'Thống Kê 3 Tháng';
    }
  }

  String get _avgCardTitle {
    switch (_selectedPeriod) {
      case StatsPeriod.week7:
        return 'TB 7 ngày';
      case StatsPeriod.month30:
        return 'TB 30 ngày';
      case StatsPeriod.quarter90:
        return 'TB 3 tháng';
    }
  }

  String get _chartHeaderTitle {
    switch (_selectedPeriod) {
      case StatsPeriod.week7:
        return 'Lượng nước 7 ngày gần nhất (ml)';
      case StatsPeriod.month30:
        return 'Lượng nước 30 ngày gần nhất (ml)';
      case StatsPeriod.quarter90:
        return 'Trung bình mỗi tuần trong 3 tháng (ml/ngày)';
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final todayGoalMl = controller.todayGoalMl;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    final List<DailyWaterStat> dailyStats = switch (_selectedPeriod) {
      StatsPeriod.week7 => controller.getLast7DaysStats(),
      StatsPeriod.month30 => controller.getLast30DaysStats(),
      StatsPeriod.quarter90 => controller.getLast90DaysStats(),
    };

    final totalPeriodMl =
        dailyStats.fold<int>(0, (sum, item) => sum + item.totalMl);
    final avgPeriodMl = dailyStats.isEmpty
        ? 0
        : (totalPeriodMl / dailyStats.length).round();
    final achievedDays = dailyStats.where((item) => item.isGoalReached).length;

    final List<PeriodWaterBucket> weeklyBuckets =
        _selectedPeriod == StatsPeriod.week7
            ? const []
            : controller.getWeeklyBucketsForDays(
                _selectedPeriod == StatsPeriod.month30 ? 30 : 90,
              );
    final List<PeriodWaterBucket> monthlySummary =
        _selectedPeriod == StatsPeriod.quarter90
            ? controller.getMonthlySummaryForLast90Days()
            : const [];

    // Tính maxY làm tròn lên theo đúng bước chia 500/1000ml để nhãn trục Y không bao giờ đè lên nhau
    final int maxDataMl = _selectedPeriod == StatsPeriod.quarter90
        ? weeklyBuckets.fold<int>(
            todayGoalMl,
            (prev, b) => max(prev, max(b.avgMl, b.avgGoalMl)),
          )
        : dailyStats.fold<int>(
            todayGoalMl,
            (prev, s) => max(prev, max(s.totalMl, s.goalMl)),
          );
    final double yInterval = maxDataMl > 3500 ? 1000.0 : 500.0;
    final double maxY = max(
      2500.0,
      (((max(maxDataMl, todayGoalMl) * 1.18) / yInterval).ceil() * yInterval),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _appBarTitle,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            key: const Key('stats_calendar_btn'),
            tooltip: 'Lịch chuỗi ngày',
            icon: const Icon(Icons.calendar_month_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const StreakCalendarView()),
            ),
          ),
          IconButton(
            key: const Key('stats_achievements_btn'),
            tooltip: 'Thành tựu & Danh hiệu',
            icon: const Icon(Icons.emoji_events_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AchievementsView()),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(18, 6, 18, bottomInset + 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 0. BỘ CHỌN KHUNG QUAN SÁT: 7 NGÀY / 1 THÁNG / 3 THÁNG
              _buildPeriodSelector(),
              const SizedBox(height: 14),

              // 1. THẺ TỔNG QUAN CHỈ SỐ THEO KHUNG THỜI GIAN
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryCard(
                      title: 'Mục tiêu',
                      value: '${todayGoalMl}ml',
                      icon: Icons.flag_outlined,
                      color: AppColors.brickRed,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildSummaryCard(
                      title: _avgCardTitle,
                      value: '${avgPeriodMl}ml',
                      icon: Icons.water_drop_outlined,
                      color: AppColors.waterBlue,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildSummaryCard(
                      title: 'Đạt chuẩn',
                      value: '$achievedDays/${dailyStats.length} ngày',
                      icon: Icons.emoji_events_outlined,
                      color: AppColors.successSage,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 2. BIỂU ĐỒ CỘT (FL_CHART) SO VỚI VẠCH MỤC TIÊU
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 16, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _chartHeaderTitle,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 14,
                        runSpacing: 6,
                        children: [
                          _buildLegendDot(
                            AppColors.successSage,
                            _selectedPeriod == StatsPeriod.quarter90
                                ? 'TB tuần đạt mục tiêu'
                                : 'Đạt mục tiêu ngày đó',
                          ),
                          _buildLegendDot(
                            AppColors.waterBlue,
                            'Chưa đạt',
                          ),
                          _buildLegendDot(
                            AppColors.brickRed,
                            'Mục tiêu hiện tại',
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 240,
                        child: _buildBarChart(
                          dailyStats: dailyStats,
                          weeklyBuckets: weeklyBuckets,
                          todayGoalMl: todayGoalMl,
                          maxY: maxY,
                          yInterval: yInterval,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // 3. DANH SÁCH CHI TIẾT PHÙ HỢP TỪNG KHUNG THỜI GIAN
              if (_selectedPeriod == StatsPeriod.week7) ...[
                const Text(
                  'Chi tiết 7 ngày gần nhất',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                ...dailyStats.reversed.map(_buildDailyStatCard),
              ] else if (_selectedPeriod == StatsPeriod.month30) ...[
                const Text(
                  'Tổng hợp theo tuần (1 tháng)',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                ...weeklyBuckets.reversed
                    .map((b) => _buildBucketCard(b, prefix: 'Tuần ')),
                const SizedBox(height: 14),
                const Text(
                  'Chi tiết 30 ngày gần nhất',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                ...dailyStats.reversed.map(_buildDailyStatCard),
              ] else ...[
                const Text(
                  'Tổng hợp theo tháng (3 tháng gần nhất)',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                ...monthlySummary
                    .map((m) => _buildBucketCard(m, showTotalLiters: true)),
                const SizedBox(height: 14),
                Text(
                  'Chi tiết ${weeklyBuckets.length} tuần gần nhất',
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                ...weeklyBuckets.reversed
                    .map((b) => _buildBucketCard(b, prefix: 'Tuần ')),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Thanh chuyển khung thời gian 7 ngày / 1 tháng / 3 tháng gọn đẹp trên mobile
  Widget _buildPeriodSelector() {
    const items = <(StatsPeriod, String, String)>[
      (StatsPeriod.week7, '7 ngày', 'stats_period_week7'),
      (StatsPeriod.month30, '1 tháng', 'stats_period_month30'),
      (StatsPeriod.quarter90, '3 tháng', 'stats_period_quarter90'),
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.paperCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.kraftBrown.withAlpha(180)),
      ),
      child: Row(
        children: items.map((entry) {
          final (period, label, keyName) = entry;
          final selected = _selectedPeriod == period;
          return Expanded(
            child: InkWell(
              key: Key(keyName),
              borderRadius: BorderRadius.circular(9),
              onTap: () {
                if (_selectedPeriod != period) {
                  HapticFeedback.selectionClick();
                  setState(() => _selectedPeriod = period);
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
                decoration: BoxDecoration(
                  color: selected ? AppColors.inkBlue : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected ? AppColors.warmPaper : AppColors.charcoal,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBarChart({
    required List<DailyWaterStat> dailyStats,
    required List<PeriodWaterBucket> weeklyBuckets,
    required int todayGoalMl,
    required double maxY,
    required double yInterval,
  }) {
    final isQuarter = _selectedPeriod == StatsPeriod.quarter90;
    final isMonth = _selectedPeriod == StatsPeriod.month30;
    final count = isQuarter ? weeklyBuckets.length : dailyStats.length;

    return BarChart(
      BarChartData(
        maxY: maxY,
        alignment: isMonth
            ? BarChartAlignment.spaceBetween
            : BarChartAlignment.spaceAround,
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => AppColors.charcoal,
            tooltipPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 6,
            ),
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              if (isQuarter) {
                final b = weeklyBuckets[groupIndex];
                return BarTooltipItem(
                  '${b.rangeLabel}\nTB ${b.avgMl}ml/ngày (${b.achievedDays}/${b.totalDays} đạt)',
                  const TextStyle(
                    color: AppColors.warmPaper,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                );
              }
              final d = dailyStats[groupIndex];
              return BarTooltipItem(
                'Ngày ${d.dateLabel}\n${d.totalMl} / ${d.goalMl}ml',
                const TextStyle(
                  color: AppColors.warmPaper,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              );
            },
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: yInterval,
          getDrawingHorizontalLine: (value) => FlLine(
            color: AppColors.kraftBrown.withAlpha(80),
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(
              y: todayGoalMl.toDouble(),
              color: AppColors.brickRed,
              strokeWidth: 2,
              dashArray: [6, 4],
              label: HorizontalLineLabel(
                show: true,
                alignment: Alignment.topRight,
                style: const TextStyle(
                  color: AppColors.brickRed,
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                ),
                labelResolver: (_) => 'Mục tiêu: ${todayGoalMl}ml',
              ),
            ),
          ],
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 48,
              interval: yInterval,
              getTitlesWidget: (value, meta) {
                // Chỉ hiện các mốc chẵn theo yInterval, tránh tuyệt đối đè chữ ở đỉnh trục Y
                if (value % yInterval != 0) {
                  return const SizedBox.shrink();
                }
                return Text(
                  '${value.toInt()}',
                  maxLines: 1,
                  softWrap: false,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColors.mutedInk,
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= count) {
                  return const SizedBox.shrink();
                }
                // Lọc nhãn trục X cho 1 tháng và 3 tháng để không bao giờ chồng chữ trên mobile
                if (isMonth &&
                    idx != 0 &&
                    idx != count - 1 &&
                    idx % 6 != 0) {
                  return const SizedBox.shrink();
                }
                if (isQuarter &&
                    idx != 0 &&
                    idx != count - 1 &&
                    idx % 3 != 0) {
                  return const SizedBox.shrink();
                }
                final label = isQuarter
                    ? weeklyBuckets[idx].label
                    : dailyStats[idx].dateLabel;
                return Padding(
                  padding: const EdgeInsets.only(top: 7),
                  child: Text(
                    label,
                    maxLines: 1,
                    softWrap: false,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.charcoal,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: List.generate(count, (index) {
          if (isQuarter) {
            final bucket = weeklyBuckets[index];
            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: bucket.avgMl.toDouble(),
                  width: 12,
                  color: bucket.isGoalReached
                      ? AppColors.successSage
                      : AppColors.waterBlue,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(5),
                  ),
                ),
              ],
            );
          }
          final dayStat = dailyStats[index];
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: dayStat.totalMl.toDouble(),
                width: isMonth ? 5.5 : 20,
                color: dayStat.isGoalReached
                    ? AppColors.successSage
                    : AppColors.waterBlue,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(isMonth ? 3 : 6),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildDailyStatCard(DailyWaterStat stat) {
    final reached = stat.isGoalReached;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: ListTile(
          leading: CircleAvatar(
            radius: 18,
            backgroundColor:
                reached ? AppColors.successSoft : AppColors.waterSoft,
            child: Icon(
              reached ? Icons.check_circle : Icons.timelapse,
              color: reached ? AppColors.successSage : AppColors.waterBlue,
              size: 19,
            ),
          ),
          title: Text(
            'Ngày ${stat.dateLabel}',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            reached ? 'Đạt mục tiêu của ngày' : 'Chưa đạt mục tiêu ngày',
            style: TextStyle(
              fontSize: 12,
              color: reached ? AppColors.successSage : AppColors.mutedInk,
            ),
          ),
          trailing: Text(
            '${stat.totalMl} / ${stat.goalMl}ml',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: reached ? AppColors.successSage : AppColors.charcoal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBucketCard(
    PeriodWaterBucket bucket, {
    String prefix = '',
    bool showTotalLiters = false,
  }) {
    final reached = bucket.isGoalReached;
    final liters = (bucket.totalMl / 1000).toStringAsFixed(1);
    final subtitle = showTotalLiters
        ? 'Đạt ${bucket.achievedDays}/${bucket.totalDays} ngày • Tổng ${liters}L'
        : 'Đạt ${bucket.achievedDays}/${bucket.totalDays} ngày trong giai đoạn';

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: ListTile(
          leading: CircleAvatar(
            radius: 18,
            backgroundColor:
                reached ? AppColors.successSoft : AppColors.waterSoft,
            child: Icon(
              reached ? Icons.check_circle : Icons.calendar_today_outlined,
              color: reached ? AppColors.successSage : AppColors.waterBlue,
              size: 18,
            ),
          ),
          title: Text(
            '$prefix${bucket.rangeLabel}',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          ),
          subtitle: Text(
            subtitle,
            style: TextStyle(
              fontSize: 12,
              color: reached ? AppColors.successSage : AppColors.mutedInk,
            ),
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${bucket.avgMl}ml',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: reached ? AppColors.successSage : AppColors.charcoal,
                ),
              ),
              const Text(
                'TB/ngày',
                style: TextStyle(
                  fontSize: 10.5,
                  color: AppColors.mutedInk,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 5),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.mutedInk,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ),
          ],
        ),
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
        Flexible(
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.mutedInk),
          ),
        ),
      ],
    );
  }
}
