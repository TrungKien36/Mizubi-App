import 'package:flutter/material.dart';
import 'constants.dart';
import 'data/costume_data.dart';

class AppColors {
  static const Color charcoal = Color(0xFF211B17);
  static const Color deepCharcoal = Color(0xFF17120F);
  static const Color charcoalSurface = Color(0xFF2B231E);
  static const Color charcoalElevated = Color(0xFF352B24);
  static const Color progressTrackDark = Color(0xFF3D342D);

  static const Color warmPaper = Color(0xFFF3EBDD);
  static const Color paperCard = Color(0xFFFAF5EC);
  static const Color kraftBrown = Color(0xFFBCA58E);
  static const Color mutedInk = Color(0xFF5D534A);
  static const Color mutedCream = Color(0xFFCBBBA8);

  static const Color inkBlue = Color(0xFF29324A);
  static const Color brickRed = Color(0xFFB44A3C);
  static const Color amberGold = Color(0xFFC98B3C);
  static const Color amberGlow = Color(0xFFE7B662);

  static const Color waterBlue = Color(0xFF2E6F95);
  static const Color waterSoft = Color(0xFFDCEBF2);
  static const Color tealProgress = Color(0xFF2A9D8F);
  static const Color tealSoft = Color(0xFFD8F0EC);
  static const Color successSage = Color(0xFF3F7D63);
  static const Color successSoft = Color(0xFFE0EFE8);
  static const Color amberWarning = Color(0xFFD9822B);
  static const Color warningBg = Color(0xFFF6E7D6);
  static const Color drinkCoffee = Color(0xFF795548);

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

class AppTheme {
  static ThemeData buildLightTheme() {
    final baseText = Typography.material2021().black.apply(
          bodyColor: AppColors.charcoal,
          displayColor: AppColors.charcoal,
        );
    TextStyle labelFont({
      FontWeight fontWeight = FontWeight.w700,
      double? fontSize,
      Color? color,
    }) {
      return TextStyle(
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
          borderRadius: BorderRadius.circular(AppLayout.cardRadius),
          side: const BorderSide(color: AppColors.kraftBrown, width: 1.1),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(
            AppLayout.minTouchTarget,
            AppLayout.minTouchTarget,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppLayout.controlRadius),
          ),
          textStyle: labelFont(fontWeight: FontWeight.w700, fontSize: 14.5),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(
            AppLayout.minTouchTarget,
            AppLayout.minTouchTarget,
          ),
          foregroundColor: AppColors.charcoal,
          side: const BorderSide(color: AppColors.kraftBrown, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppLayout.controlRadius),
          ),
          textStyle: labelFont(fontWeight: FontWeight.w700, fontSize: 14),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(AppLayout.minTouchTarget, 44),
          foregroundColor: AppColors.inkBlue,
          textStyle: labelFont(fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.warmPaper,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppLayout.controlRadius),
          borderSide: const BorderSide(color: AppColors.kraftBrown),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppLayout.controlRadius),
          borderSide: const BorderSide(color: AppColors.kraftBrown),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppLayout.controlRadius),
          borderSide: const BorderSide(color: AppColors.inkBlue, width: 1.6),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.paperCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppLayout.dialogRadius),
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
          borderRadius: BorderRadius.circular(AppLayout.controlRadius),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.paperCard,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.amberGold.withAlpha(48),
        height: AppLayout.navigationBarHeight,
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
        borderRadius: BorderRadius.circular(AppLayout.pillRadius),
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
