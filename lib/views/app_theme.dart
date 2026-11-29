import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/costume_item.dart';

/// Hệ thống màu sắc "Dark Corporate Chibi" thống nhất cho toàn bộ ứng dụng.
/// Tông văn phòng ấm nhưng trầm, độ tương phản cao, tránh đen tuyệt đối (#000000).
class AppColors {
  // Bảng màu nền tảng (Dark Corporate Palette)
  static const Color charcoal = Color(0xFF211B17); // Than chì chủ đạo & viền nhân vật
  static const Color deepCharcoal = Color(0xFF17120F); // Nền phòng lưu trữ tối trầm
  static const Color charcoalSurface = Color(0xFF2B231E); // Card tối trong Phòng đồ / Gacha
  static const Color charcoalElevated = Color(0xFF352B24); // Header / thanh nhấn tối

  static const Color warmPaper = Color(0xFFF3EBDD); // Nền giấy ấm (Trang chủ, Thống kê, Cài đặt)
  static const Color paperCard = Color(0xFFFAF5EC); // Bề mặt thẻ sáng trên nền giấy ấm
  static const Color kraftBrown = Color(0xFFBCA58E); // Nâu giấy cho viền mảnh & nhãn phụ
  static const Color mutedInk = Color(0xFF5D534A); // Chữ phụ độ tương phản cao trên nền sáng
  static const Color mutedCream = Color(0xFFCBBBA8); // Chữ phụ độ tương phản cao trên nền tối

  static const Color inkBlue = Color(0xFF29324A); // Xanh mực chủ đạo (CTA, điểm nhấn công sở)
  static const Color brickRed = Color(0xFFB44A3C); // Đỏ gạch (cà vạt, cảnh báo, vạch mục tiêu)
  static const Color amberGold = Color(0xFFC98B3C); // Vàng hổ phách (viền đồng, SSR, vé Gacha)
  static const Color amberGlow = Color(0xFFE7B662); // Ánh sáng hổ phách nổi bật trên nền tối

  // Màu ngữ nghĩa trạng thái nhất quán trên mọi màn hình
  static const Color waterBlue = Color(0xFF2E6F95); // Xanh lam (< 80% mục tiêu)
  static const Color waterSoft = Color(0xFFDCEBF2); // Nền dịu cho thành phần nước
  static const Color tealProgress = Color(0xFF2A9D8F); // Xanh ngọc (80% - <100% mục tiêu)
  static const Color tealSoft = Color(0xFFD8F0EC); // Nền dịu cho xanh ngọc
  static const Color successSage = Color(0xFF3F7D63); // Xanh lá (100% - 150% / hoàn thành)
  static const Color successSoft = Color(0xFFE0EFE8); // Nền dịu cho trạng thái hoàn thành
  static const Color amberWarning = Color(0xFFD9822B); // Cam/hổ phách (> 150% đến trước ngưỡng khẩn)
  static const Color warningBg = Color(0xFFF6E7D6); // Nền cảnh báo nhẹ

  // Màu độ hiếm Gacha (phân biệt rõ R / SR / SSR cả trên nền sáng lẫn nền tối)
  static const Color rarityR = Color(0xFF4A7FA7);
  static const Color raritySR = Color(0xFF8C68BD);
  static const Color raritySSR = Color(0xFFC98B3C);

  static Color forRarity(Rarity rarity) {
    switch (rarity) {
      case Rarity.r:
        return rarityR;
      case Rarity.sr:
        return raritySR;
      case Rarity.ssr:
        return raritySSR;
    }
  }
}

/// Cấu hình ThemeData thống nhất theo ngôn ngữ "Dark Corporate Chibi".
class AppTheme {
  static ThemeData buildLightTheme({bool useGoogleFonts = true}) {
    final baseRaw = useGoogleFonts
        ? GoogleFonts.nunitoTextTheme()
        : Typography.material2021().black;
    final baseText = baseRaw.apply(
      bodyColor: AppColors.charcoal,
      displayColor: AppColors.charcoal,
    );
    TextStyle labelFont({
      FontWeight fontWeight = FontWeight.w700,
      double? fontSize,
      Color? color,
    }) {
      return useGoogleFonts
          ? GoogleFonts.nunito(
              fontWeight: fontWeight,
              fontSize: fontSize,
              color: color,
            )
          : TextStyle(
              fontWeight: fontWeight,
              fontSize: fontSize,
              color: color,
            );
    }

    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.inkBlue,
      onPrimary: AppColors.warmPaper,
      primaryContainer: Color(0xFFDCE2EE),
      onPrimaryContainer: AppColors.inkBlue,
      secondary: AppColors.amberGold,
      onSecondary: AppColors.charcoal,
      secondaryContainer: Color(0xFFF3E2C8),
      onSecondaryContainer: AppColors.charcoal,
      tertiary: AppColors.successSage,
      onTertiary: AppColors.warmPaper,
      error: AppColors.brickRed,
      onError: AppColors.warmPaper,
      surface: AppColors.warmPaper,
      onSurface: AppColors.charcoal,
      surfaceContainerHighest: AppColors.paperCard,
      onSurfaceVariant: AppColors.mutedInk,
      outline: AppColors.kraftBrown,
      outlineVariant: Color(0xFFD9C9B6),
      shadow: AppColors.charcoal,
      scrim: AppColors.charcoal,
      inverseSurface: AppColors.charcoal,
      onInverseSurface: AppColors.warmPaper,
      inversePrimary: AppColors.amberGlow,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.warmPaper,
      textTheme: baseText.copyWith(
        titleLarge: baseText.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.2,
        ),
        titleMedium: baseText.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        labelLarge: baseText.labelLarge?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.warmPaper,
        foregroundColor: AppColors.charcoal,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
      ),
      cardTheme: CardThemeData(
        color: AppColors.paperCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.kraftBrown, width: 1.1),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: labelFont(fontWeight: FontWeight.w700, fontSize: 14.5),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: AppColors.charcoal,
          side: const BorderSide(color: AppColors.kraftBrown, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: labelFont(fontWeight: FontWeight.w700, fontSize: 14),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 44),
          foregroundColor: AppColors.inkBlue,
          textStyle: labelFont(fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.warmPaper,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.kraftBrown),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.kraftBrown),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.inkBlue, width: 1.6),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.paperCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.amberGold, width: 1.2),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.charcoal,
        contentTextStyle: labelFont(
          color: AppColors.warmPaper,
          fontWeight: FontWeight.w600,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.paperCard,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.amberGold.withAlpha(48),
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return labelFont(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? AppColors.charcoal : AppColors.mutedInk,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? AppColors.inkBlue : AppColors.mutedInk,
            size: 24,
          );
        }),
      ),
    );
  }
}

/// Nhãn trạng thái dùng chung: luôn có Icon + Chữ + Màu để đảm bảo Accessibility.
class StatusPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color foregroundColor;
  final Color backgroundColor;
  final Color? borderColor;

  const StatusPill({
    super.key,
    required this.icon,
    required this.label,
    required this.foregroundColor,
    required this.backgroundColor,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: borderColor ?? foregroundColor.withAlpha(110),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: foregroundColor),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: foregroundColor,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
