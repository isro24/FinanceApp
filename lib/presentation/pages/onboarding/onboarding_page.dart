import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/presentation/widgets/shared/primary_button.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingContent> _contents = [
    OnboardingContent(
      title: 'Selamat Datang di Finlog',
      description:
          'Teman setia untuk mencatat dan mengatur keuangan harianmu dengan simpel dan elegan.',
      imageAsset: 'assets/images/onboard/1.png',
    ),
    OnboardingContent(
      title: 'Catat Transaksi Mudah',
      description:
          'Rekam setiap pemasukan dan pengeluaran dalam hitungan detik. Praktis dan efisien.',
      imageAsset: 'assets/images/onboard/2.png',
    ),
    OnboardingContent(
      title: 'Analisis Keuanganmu',
      description:
          'Pahami pola pengeluaranmu melalui laporan visual yang jelas. Ambil kendali penuh atas uangmu.',
      imageAsset: 'assets/images/onboard/3.png',
    ),
  ];

  Future<void> _finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_onboarding', true);
    if (mounted) {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark
        ? Theme.of(context).scaffoldBackgroundColor
        : AppColors.white;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _contents.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemBuilder: (context, index) {
                  return _OnboardingContentWidget(content: _contents[index]);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _contents.length,
                      (index) => _buildDot(index, context),
                    ),
                  ),
                  const SizedBox(height: 32),
                  PrimaryButton(
                    text: _currentPage == _contents.length - 1
                        ? 'Mulai Sekarang'
                        : 'Lanjut',
                    onPressed: () {
                      if (_currentPage == _contents.length - 1) {
                        _finishOnboarding();
                      } else {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDot(int index, BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(right: 8),
      height: 8,
      width: _currentPage == index ? 24 : 8,
      decoration: BoxDecoration(
        color: _currentPage == index
            ? AppColors.primary
            : AppColors.divider.withAlpha(100),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

class OnboardingContent {
  final String title;
  final String description;
  final IconData? icon;
  final String? imageAsset;

  OnboardingContent({
    required this.title,
    required this.description,
    this.icon,
    this.imageAsset,
  });
}

class _OnboardingContentWidget extends StatefulWidget {
  final OnboardingContent content;

  const _OnboardingContentWidget({required this.content});

  @override
  State<_OnboardingContentWidget> createState() =>
      _OnboardingContentWidgetState();
}

class _OnboardingContentWidgetState extends State<_OnboardingContentWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);
    _animation = Tween<double>(
      begin: -15,
      end: 15,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, _animation.value),
                child: child,
              );
            },
            child: widget.content.imageAsset != null
                ? Image.asset(
                    widget.content.imageAsset!,
                    width: 250,
                    height: 250,
                  )
                : Icon(
                    widget.content.icon ?? Icons.help_outline,
                    size: 150,
                    color: AppColors.primary,
                  ),
          ),
          const SizedBox(height: 60),
          Text(
            widget.content.title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Text(
            widget.content.description,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: AppColors.divider.withAlpha(200),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
