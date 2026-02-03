import 'dart:io';

import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/core/utils/currency_formatter.dart';
import 'package:finance_app/presentation/pages/transaction/list/widgets/transaction_item_card.dart';
import 'package:finance_app/presentation/pages/wallet/detail/bloc/wallet_detail_bloc.dart';
import 'package:finance_app/presentation/pages/wallet/detail/bloc/wallet_detail_event.dart';
import 'package:finance_app/presentation/pages/wallet/detail/bloc/wallet_detail_state.dart';
import 'package:finance_app/presentation/widgets/shared/primary_app_bar.dart';
import 'package:finance_app/presentation/widgets/shared/snackbar_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:finance_app/presentation/widgets/shared/delete_confirm_dialog.dart';

class WalletDetailPage extends StatefulWidget {
  final int walletId;

  const WalletDetailPage({super.key, required this.walletId});

  @override
  State<WalletDetailPage> createState() => _WalletDetailPageState();
}

class _WalletDetailPageState extends State<WalletDetailPage> {
  @override
  void initState() {
    super.initState();
    context.read<WalletDetailBloc>().add(LoadWalletDetail(widget.walletId));
  }

  Future<void> _deleteWallet(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => const DeleteConfirmDialog(
        title: 'Hapus Dompet',
        message: 'Yakin ingin menghapus dompet ini?',
      ),
    );

    if (confirm == true && context.mounted) {
      context.read<WalletDetailBloc>().add(DeleteWallet(widget.walletId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<WalletDetailBloc, WalletDetailState>(
      listener: (context, state) {
        if (state is WalletDetailError) {
          SnackBarHelper.showError(context, message: state.message);
        }
        if (state is WalletDetailActionSuccess) {
          SnackBarHelper.showSuccess(context, message: state.message);
          context.pop();
          context.pop(true);
        }
      },
      child: Scaffold(
        appBar: PrimaryAppBar(
          title: 'Detail Dompet',
          actions: [
            if (widget.walletId != 1)
              Builder(
                builder: (context) => IconButton(
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.white,
                  ),
                  onPressed: () => _deleteWallet(context),
                ),
              ),
          ],
        ),
        body: BlocBuilder<WalletDetailBloc, WalletDetailState>(
          builder: (context, state) {
            if (state is WalletDetailLoading || state is WalletDetailInitial) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is WalletDetailLoaded) {
              final wallet = state.wallet;
              final isDark = Theme.of(context).brightness == Brightness.dark;

              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.primary,
                                  AppColors.primary.withAlpha(200),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withAlpha(80),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: const BoxDecoration(
                                    color: AppColors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: _buildWalletIcon(wallet.icon),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  wallet.name,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.white,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  formatCurrency(wallet.balance.toDouble()),
                                  style: const TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              Expanded(
                                child: _buildSummaryCard(
                                  context,
                                  'Pemasukan',
                                  state.totalIncome.toDouble(),
                                  AppColors.income,
                                  Icons.arrow_downward_rounded,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildSummaryCard(
                                  context,
                                  'Pengeluaran',
                                  state.totalExpense.toDouble(),
                                  AppColors.expense,
                                  Icons.arrow_upward_rounded,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverToBoxAdapter(
                      child: Text(
                        'Riwayat Transaksi',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.white : AppColors.black,
                        ),
                      ),
                    ),
                  ),
                  const SliverPadding(padding: EdgeInsets.only(top: 16)),
                  if (state.transactions.isEmpty)
                    SliverToBoxAdapter(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(40.0),
                          child: Text(
                            'Belum ada transaksi',
                            style: TextStyle(color: AppColors.divider),
                          ),
                        ),
                      ),
                    )
                  else
                    SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final transaction = state.transactions[index];
                        final category = state.categories
                            .where((c) => c.id == transaction.categoryId)
                            .firstOrNull;

                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 6,
                          ),
                          child: TransactionItemCard(
                            transaction: transaction,
                            category: category,
                            cardColor: isDark
                                ? AppColors.darkCard
                                : AppColors.white,
                            onTap: () {
                              //
                            },
                          ),
                        );
                      }, childCount: state.transactions.length),
                    ),
                  const SliverPadding(padding: EdgeInsets.only(bottom: 40)),
                ],
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context,
    String label,
    double amount,
    Color color,
    IconData icon,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? AppColors.divider.withAlpha(50)
              : AppColors.divider.withAlpha(25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withAlpha(25),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 16),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.divider,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            formatShortCurrency(amount.toInt()),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWalletIcon(String? iconString) {
    if (iconString == null) {
      return const Icon(
        Icons.account_balance_wallet_rounded,
        color: AppColors.primary,
        size: 32,
      );
    }

    final codePoint = int.tryParse(iconString);
    if (codePoint != null) {
      return Icon(
        IconData(codePoint, fontFamily: 'MaterialIcons'),
        color: AppColors.primary,
        size: 32,
      );
    }

    if (iconString.startsWith('assets/')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.asset(
          iconString,
          width: 32,
          height: 32,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              const Icon(Icons.broken_image, color: AppColors.primary),
        ),
      );
    }

    try {
      final file = File(iconString);
      if (file.existsSync()) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(
            file,
            width: 32,
            height: 32,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                const Icon(Icons.broken_image, color: AppColors.primary),
          ),
        );
      }
    } catch (_) {}

    return const Icon(
      Icons.account_balance_wallet_rounded,
      color: AppColors.primary,
      size: 32,
    );
  }
}
