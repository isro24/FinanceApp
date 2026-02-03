import 'package:finance_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:finance_app/core/router/route_paths.dart';
import 'package:finance_app/core/services/global_event_bus.dart';
import 'custom_bottom_bar.dart';

class MainLayout extends StatelessWidget {
  final Widget child;

  const MainLayout({super.key, required this.child});

  int _getIndex(BuildContext context) {
    final path = GoRouterState.of(context).uri.toString();

    if (path.startsWith(RoutePaths.transaction)) return 1;
    if (path.startsWith(RoutePaths.analytic)) return 2;
    if (path.startsWith(RoutePaths.setting)) return 3;
    return 0;
  }

  String _getTitle(BuildContext context) {
    final path = GoRouterState.of(context).uri.toString();

    if (path.startsWith(RoutePaths.transaction)) return 'Transaksi';
    if (path.startsWith(RoutePaths.analytic)) return 'Analitik';
    if (path.startsWith(RoutePaths.setting)) return 'Pengaturan';
    return 'Finlog';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: AppColors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        resizeToAvoidBottomInset: false,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: _buildHeader(context),
              ),
              Expanded(child: child),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            final result = await context.push(RoutePaths.transactionAdd);
            if (result == true) {
              GlobalEventBus.triggerTransactionUpdate();
            }
          },
          shape: const CircleBorder(),
          elevation: 6,
          child: const Icon(Icons.add, size: 28),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        bottomNavigationBar: CustomBottomBar(
          currentIndex: _getIndex(context),
          onTap: (index) {
            switch (index) {
              case 0:
                context.go(RoutePaths.home);
                break;
              case 1:
                context.go(RoutePaths.transaction);
                break;
              case 2:
                context.go(RoutePaths.analytic);
                break;
              case 3:
                context.go(RoutePaths.setting);
                break;
            }
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final path = GoRouterState.of(context).uri.toString();
    final isHome =
        !path.startsWith(RoutePaths.transaction) &&
        !path.startsWith(RoutePaths.analytic) &&
        !path.startsWith(RoutePaths.setting);

    if (isHome) {
      return Row(
        children: [
          Image.asset(
            Theme.of(context).brightness == Brightness.dark
                ? 'assets/icons/icon-white-big.png'
                : 'assets/icons/icon-blue-big.png',
            width: 32,
            height: 32,
          ),
          const SizedBox(width: 8),
          const Text(
            'Finlog',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ],
      );
    }

    return Text(
      _getTitle(context),
      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
    );
  }
}
