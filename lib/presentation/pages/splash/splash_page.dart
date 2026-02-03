import 'package:finance_app/core/notifier/theme_notifier.dart';
import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/core/router/route_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _floatController;
  late AnimationController _exitController;

  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _floatAnimation;
  late Animation<double> _exitOpacity;
  late Animation<Offset> _exitSlide;

  @override
  void initState() {
    super.initState();

    // Controller untuk animasi masuk (Sekali saja)
    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    // Controller untuk animasi mengambang (Looping)
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );

    // Controller untuk animasi keluar
    _exitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    // Animasi fade in
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );

    // Animasi scale up
    _scaleAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.8, curve: Curves.elasticOut),
      ),
    );

    // Animasi float
    _floatAnimation = Tween<double>(begin: -10.0, end: 10.0).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );

    // Animasi fade out
    _exitOpacity = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _exitController, curve: Curves.easeOut));

    _exitSlide = Tween<Offset>(begin: Offset.zero, end: const Offset(-0.2, 0))
        .animate(
          CurvedAnimation(parent: _exitController, curve: Curves.easeInQuint),
        );

    // mengatur system UI style
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: AppColors.transparent,
        systemNavigationBarColor: AppColors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarContrastEnforced: false,
      ),
    );

    // Mulai animasi masuk
    _mainController.forward();
    _floatController.repeat(reverse: true);

    // Mulai animasi keluar sebelum pindah halaman
    Future.delayed(const Duration(milliseconds: 3000), () async {
      if (mounted) {
        final prefs = await SharedPreferences.getInstance();
        final hasSeenOnboarding = prefs.getBool('has_seen_onboarding') ?? false;
        final isAppLockEnabled = prefs.getBool('app_lock_enabled') ?? false;

        if (mounted) {
          _exitController.forward().then((_) {
            if (isAppLockEnabled) {
              context.go(RoutePaths.auth);
            } else if (hasSeenOnboarding) {
              context.go(RoutePaths.home);
            } else {
              context.go(RoutePaths.onboarding);
            }
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _mainController.dispose();
    _floatController.dispose();
    _exitController.dispose();

    // mengatur system UI style untuk halaman berikutnya
    final isDark = themeNotifier.value == ThemeMode.dark;
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: AppColors.transparent,
        systemNavigationBarColor: AppColors.transparent,
        systemNavigationBarIconBrightness: isDark
            ? Brightness.light
            : Brightness.dark,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      ),
    );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: AnimatedBuilder(
        animation: _exitController,
        builder: (context, child) {
          return Opacity(
            opacity: _exitOpacity.value,
            child: Transform.translate(
              offset: Offset(
                _exitSlide.value.dx * MediaQuery.of(context).size.width,
                _exitSlide.value.dy * MediaQuery.of(context).size.height,
              ),
              child: child!,
            ),
          );
        },
        child: Stack(
          children: [
            Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: isDark
                      ? [AppColors.splashDarkStart, AppColors.splashDarkEnd]
                      : [AppColors.splashLightStart, AppColors.splashLightEnd],
                ),
              ),
            ),

            // Floating Circles
            AnimatedBuilder(
              animation: _floatController,
              builder: (context, child) {
                return Stack(
                  children: [
                    _buildCircle(
                      top: -100 + (_floatAnimation.value * 0.5),
                      left: -50 + (_floatAnimation.value * 0.3),
                      size: 300,
                      opacity: 0.05,
                    ),
                    _buildCircle(
                      bottom: -50 - (_floatAnimation.value * 0.4),
                      right: -50 - (_floatAnimation.value * 0.2),
                      size: 250,
                      opacity: 0.03,
                    ),
                  ],
                );
              },
            ),

            Center(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: AnimatedBuilder(
                    animation: _floatAnimation,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: Offset(0, _floatAnimation.value),
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: AppColors.white.withAlpha(30),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.black.withAlpha(20),
                                blurRadius: 30 + _floatAnimation.value.abs(),
                                spreadRadius: 5,
                              ),
                            ],
                            border: Border.all(
                              color: AppColors.white.withAlpha(40),
                              width: 1,
                            ),
                          ),
                          child: Image.asset(
                            'assets/icons/icon.png',
                            width: 110,
                            height: 110,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCircle({
    double? top,
    double? left,
    double? right,
    double? bottom,
    required double size,
    required double opacity,
  }) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.white.withAlpha((opacity * 255).toInt()),
        ),
      ),
    );
  }
}
