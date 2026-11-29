import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../controllers/app_controller.dart';
import 'app_theme.dart';

/// Màn hình Khởi động (Splash Screen) đồng bộ thiết kế Figma #16:
/// Nền than chì ấm, biểu tượng giọt nước Chibi Mizubi và chuyển mượt vào luồng chính.
class MizubiSplashScreen extends StatefulWidget {
  final VoidCallback onFinished;
  final Duration duration;

  const MizubiSplashScreen({
    super.key,
    required this.onFinished,
    this.duration = const Duration(milliseconds: 1400),
  });

  @override
  State<MizubiSplashScreen> createState() => _MizubiSplashScreenState();
}

class _MizubiSplashScreenState extends State<MizubiSplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.duration, () {
      if (mounted) {
        widget.onFinished();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.charcoalSurface,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 2),
                Container(
                  width: 124,
                  height: 124,
                  decoration: BoxDecoration(
                    color: const Color(0xFF233240),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: AppColors.amberGlow,
                      width: 2.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.amberGold.withAlpha(55),
                        blurRadius: 24,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.asset(
                    'assets/icon/mizubi_logo.png',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Center(
                      child: Icon(
                        Icons.water_drop_rounded,
                        size: 64,
                        color: AppColors.waterBlue,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Mizubi',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: AppColors.warmPaper,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.deepCharcoal,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.amberGold),
                  ),
                  child: const Text(
                    'CHIBI OFFICE HYDRATION',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                      color: AppColors.amberGlow,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Đồng nghiệp Chibi nhắc bạn uống nước\n& thư giãn mắt 20-20-20 mỗi ngày.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.45,
                    color: AppColors.mutedCream,
                  ),
                ),
                const Spacer(flex: 2),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: const SizedBox(
                    width: 180,
                    height: 6,
                    child: LinearProgressIndicator(
                      backgroundColor: Color(0xFF3D342D),
                      color: AppColors.amberGlow,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  '100% Offline • v1.1',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppColors.mutedCream,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Màn hình Giới thiệu ứng dụng 3 bước (OnboardingView) đồng bộ thiết kế Figma #17.
class OnboardingView extends StatefulWidget {
  final VoidCallback? onCompleted;

  const OnboardingView({super.key, this.onCompleted});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;

  static const _slides = [
    (
      title: 'Uống đủ nước theo cân nặng',
      desc:
          'Tự động tính mục tiêu ml/ngày (Cân nặng × 30ml), ghi nhận nhanh 6 loại đồ uống và cảnh báo an toàn thông minh.',
      badge: 'Cân nặng × 30ml',
      icon: Icons.water_drop_rounded,
      color: AppColors.waterBlue,
    ),
    (
      title: 'Thư giãn mắt chuẩn 20-20-20',
      desc:
          'Mỗi 20 phút làm việc, dành 20 giây nhìn xa 6 mét để giảm mỏi mắt và nhận ngay +1 Vé Gacha (tối đa 3 phiên/ngày).',
      badge: 'Nghỉ mắt 20 giây',
      icon: Icons.remove_red_eye_rounded,
      color: AppColors.tealProgress,
    ),
    (
      title: 'Gacha 0đ & 24 ngoại trang Chibi',
      desc:
          'Dùng Vé miễn phí sưu tầm 24 món Trang phục, Kiểu tóc, Phụ kiện R/SR/SSR cùng 6 góc bàn làm việc hoàn toàn offline.',
      badge: 'Bảo hiểm SSR 20 lượt',
      icon: Icons.auto_awesome_rounded,
      color: AppColors.amberGold,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    HapticFeedback.lightImpact();
    await context.read<AppController>().markOnboardingSeen();
    if (!mounted) return;
    if (widget.onCompleted != null) {
      widget.onCompleted!();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _pageIndex == _slides.length - 1;

    return Scaffold(
      backgroundColor: AppColors.warmPaper,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  StatusPill(
                    icon: Icons.flag_outlined,
                    label: 'Bước ${_pageIndex + 1} / ${_slides.length}',
                    foregroundColor: AppColors.charcoal,
                    backgroundColor: AppColors.amberGold.withAlpha(42),
                    borderColor: AppColors.amberGold,
                  ),
                  TextButton(
                    onPressed: _finish,
                    child: const Text('Bỏ qua'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (idx) => setState(() => _pageIndex = idx),
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            height: 220,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  AppColors.charcoalSurface,
                                  AppColors.charcoal,
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: AppColors.amberGold,
                                width: 1.4,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircleAvatar(
                                  radius: 42,
                                  backgroundColor: slide.color.withAlpha(48),
                                  child: Icon(
                                    slide.icon,
                                    size: 46,
                                    color: AppColors.warmPaper,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                StatusPill(
                                  icon: Icons.verified_outlined,
                                  label: slide.badge,
                                  foregroundColor: AppColors.charcoal,
                                  backgroundColor: AppColors.warmPaper,
                                  borderColor: AppColors.amberGlow,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 22),
                          Text(
                            slide.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              color: AppColors.charcoal,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            slide.desc,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.45,
                              color: AppColors.mutedInk,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                children: [
                                  _buildHighlightRow(
                                    Icons.notifications_active_outlined,
                                    AppColors.waterBlue,
                                    'Nhắc mỗi 2 giờ — tự hủy mốc kế tiếp khi đã uống',
                                  ),
                                  const SizedBox(height: 10),
                                  _buildHighlightRow(
                                    Icons.calendar_month_outlined,
                                    AppColors.successSage,
                                    'Lịch chuỗi ngày & biểu đồ 7 ngày / 1 tháng / 3 tháng',
                                  ),
                                  const SizedBox(height: 10),
                                  _buildHighlightRow(
                                    Icons.offline_pin_outlined,
                                    AppColors.amberGold,
                                    'Hoạt động 100% Offline, không quảng cáo, không nạp tiền',
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (i) {
                  final active = i == _pageIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active ? AppColors.inkBlue : AppColors.kraftBrown,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  if (isLast) {
                    _finish();
                  } else {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOutCubic,
                    );
                  }
                },
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 52),
                  backgroundColor: AppColors.inkBlue,
                  foregroundColor: AppColors.warmPaper,
                ),
                child: Text(isLast ? 'Bắt đầu cùng Mizubi' : 'Tiếp theo'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHighlightRow(IconData icon, Color color, String text) {
    return Row(
      children: [
        Icon(icon, size: 19, color: color),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.charcoal,
            ),
          ),
        ),
      ],
    );
  }
}
