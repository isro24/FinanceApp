import 'package:finance_app/core/router/route_paths.dart';
import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/presentation/pages/home/bloc/home_bloc.dart';
import 'package:finance_app/presentation/pages/home/bloc/home_event.dart';
import 'package:finance_app/presentation/pages/home/bloc/home_state.dart';
import 'package:finance_app/presentation/pages/home/sections/home_balance_section.dart';
import 'package:finance_app/presentation/pages/home/sections/home_menu_section.dart';
import 'package:finance_app/presentation/pages/home/sections/home_recent_transactions_section.dart';
import 'package:finance_app/presentation/pages/home/sections/home_statistics_section.dart';
import 'package:finance_app/presentation/pages/home/sections/home_wallet_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    context.read<HomeBloc>().add(const LoadHomeData());
  }

  void _onMenuTap(String route) async {
    await Future.delayed(const Duration(milliseconds: 150));
    if (mounted) {
      await context.push(route);
      if (mounted) {
        context.read<HomeBloc>().add(const LoadHomeData());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;

    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        if (state is HomeLoading || state is HomeInitial) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is HomeError) {
          return Center(child: Text(state.message));
        }

        if (state is HomeLoaded) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HomeBalanceSection(
                  balance: state.balance,
                  income: state.income,
                  expense: state.expense,
                  showBalance: state.showBalance,
                  onToggleVisibility: () {
                    context.read<HomeBloc>().add(
                      const ToggleBalanceVisibility(),
                    );
                  },
                ),
                const SizedBox(height: 24),
                HomeWalletSection(
                  wallets: state.wallets,
                  showBalance: state.showBalance,
                ),
                const SizedBox(height: 24),
                HomeMenuSection(
                  items: const [
                    FeatureMenuItem(
                      icon: Icons.category,
                      label: 'Kategori',
                      color: Colors.orange,
                      route: RoutePaths.category,
                    ),
                    FeatureMenuItem(
                      icon: Icons.pie_chart,
                      label: 'Anggaran',
                      color: Colors.blue,
                      route: RoutePaths.budget,
                    ),
                    FeatureMenuItem(
                      icon: Icons.account_balance_wallet,
                      label: 'Utang',
                      color: Colors.redAccent,
                      route: RoutePaths.debt,
                    ),
                    FeatureMenuItem(
                      icon: Icons.wallet_rounded,
                      label: 'Dompet',
                      color: Colors.teal,
                      route: RoutePaths.wallet,
                    ),
                  ],
                  onItemTap: _onMenuTap,
                ),
                const SizedBox(height: 24),
                HomeStatisticsSection(
                  transactionCount: state.transactionCount,
                  avgExpense: state.avgExpense,
                  maxExpenseTransaction: state.maxExpenseTransaction,
                  maxExpenseCategoryName: state.maxExpenseCategoryName,
                  cardColor: cardColor,
                ),
                const SizedBox(height: 24),
                HomeRecentTransactionsSection(
                  transactions: state.recentTransactions,
                  categoriesMap: state.categoriesMap,
                  cardColor: cardColor,
                  onSeeMore: () => _onMenuTap(RoutePaths.transaction),
                ),
                const SizedBox(height: 100),
              ],
            ),
          );
        }

        return const Center(child: Text('Terjadi kesalahan data'));
      },
    );
  }
}
