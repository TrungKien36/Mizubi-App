import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'controllers/app_controller.dart';
import 'views/app_theme.dart';
import 'views/character_setup_view.dart';
import 'views/gacha_view.dart';
import 'views/home_view.dart';
import 'views/onboarding_view.dart';
import 'views/settings_view.dart';
import 'views/stats_view.dart';
import 'views/wardrobe_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Khởi tạo AppController và tải dữ liệu Offline trước khi hiển thị UI
  final appController = AppController();
  await appController.initApp();

  runApp(
    ChangeNotifierProvider<AppController>.value(
      value: appController,
      child: const ChibiHydrationApp(showSplash: true),
    ),
  );
}

class ChibiHydrationApp extends StatefulWidget {
  final bool useGoogleFonts;
  final bool showSplash;

  const ChibiHydrationApp({
    super.key,
    this.useGoogleFonts = true,
    this.showSplash = false,
  });

  @override
  State<ChibiHydrationApp> createState() => _ChibiHydrationAppState();
}

class _ChibiHydrationAppState extends State<ChibiHydrationApp> {
  late bool _splashActive;

  @override
  void initState() {
    super.initState();
    _splashActive = widget.showSplash;
  }

  @override
  Widget build(BuildContext context) {
    final hasCompletedSetup = context.select<AppController, bool>(
      (c) => c.profile.hasCompletedCharacterSetup,
    );
    final hasSeenOnboarding = context.select<AppController, bool>(
      (c) => c.profile.hasSeenOnboarding,
    );

    Widget homeScreen;
    if (_splashActive) {
      homeScreen = MizubiSplashScreen(
        onFinished: () {
          if (mounted) {
            setState(() => _splashActive = false);
          }
        },
      );
    } else if (widget.showSplash && !hasSeenOnboarding && !hasCompletedSetup) {
      homeScreen = const OnboardingView();
    } else if (!hasCompletedSetup) {
      homeScreen = const CharacterSetupView();
    } else {
      homeScreen = const MainNavigationScreen();
    }

    return MaterialApp(
      title: 'Mizubi - Uống Nước & Chibi',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.buildLightTheme(useGoogleFonts: widget.useGoogleFonts),
      home: homeScreen,
    );
  }
}

/// Màn hình điều hướng chính với NavigationBar thống nhất 5 tab chức năng
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _screens = [
    HomeView(),
    GachaView(),
    WardrobeView(),
    StatsView(),
    SettingsView(),
  ];

  @override
  Widget build(BuildContext context) {
    final gachaTickets =
        context.select<AppController, int>((c) => c.profile.gachaTickets);

    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: AppColors.kraftBrown.withAlpha(150),
              width: 1,
            ),
          ),
        ),
        child: NavigationBar(
          backgroundColor: AppColors.paperCard,
          indicatorColor: AppColors.amberGold.withAlpha(55),
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.water_drop_outlined),
              selectedIcon: Icon(
                Icons.water_drop,
                color: AppColors.inkBlue,
              ),
              label: 'Trang chủ',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: gachaTickets > 0,
                backgroundColor: AppColors.amberGold,
                textColor: AppColors.charcoal,
                label: Text('$gachaTickets'),
                child: const Icon(Icons.casino_outlined),
              ),
              selectedIcon: Badge(
                isLabelVisible: gachaTickets > 0,
                backgroundColor: AppColors.amberGold,
                textColor: AppColors.charcoal,
                label: Text('$gachaTickets'),
                child: const Icon(
                  Icons.casino,
                  color: AppColors.inkBlue,
                ),
              ),
              label: 'Gacha',
            ),
            const NavigationDestination(
              icon: Icon(Icons.checkroom_outlined),
              selectedIcon: Icon(
                Icons.checkroom,
                color: AppColors.inkBlue,
              ),
              label: 'Phòng đồ',
            ),
            const NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(
                Icons.bar_chart,
                color: AppColors.inkBlue,
              ),
              label: 'Thống kê',
            ),
            const NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(
                Icons.settings,
                color: AppColors.inkBlue,
              ),
              label: 'Cài đặt',
            ),
          ],
        ),
      ),
    );
  }
}
