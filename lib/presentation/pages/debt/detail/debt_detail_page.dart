import 'package:finance_app/core/constants/ui_constants.dart';
import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/core/utils/currency_formatter.dart';
import 'package:finance_app/core/utils/date_formatter.dart';
import 'package:finance_app/di/service_locator.dart';
import 'package:finance_app/domain/entities/debt_entity.dart';
import 'package:finance_app/domain/entities/transaction_entity.dart';
import 'package:finance_app/presentation/pages/debt/detail/bloc/debt_detail_bloc.dart';
import 'package:finance_app/presentation/pages/debt/detail/bloc/debt_detail_event.dart';
import 'package:finance_app/presentation/pages/debt/detail/bloc/debt_detail_state.dart';
import 'package:finance_app/presentation/widgets/shared/primary_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class DebtDetailPage extends StatelessWidget {
  final int debtId;
  final String? initialTitle;

  const DebtDetailPage({super.key, required this.debtId, this.initialTitle});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocProvider(
      create: (_) => DebtDetailBloc(
        getDebtDetailUseCase: sl.getDebtDetailUseCase,
        getDebtTransactionsUseCase: sl.getDebtTransactionsUseCase,
        deleteTransactionUseCase: sl.deleteTransactionUseCase,
        deleteDebtUseCase: sl.deleteDebtUseCase,
      )..add(LoadDebtDetail(debtId)),
      child: BlocListener<DebtDetailBloc, DebtDetailState>(
        listener: (context, state) {
          if (state is DebtDeletedSuccess) {
            context.pop();
          }
          if (state is DebtDetailError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.expense,
              ),
            );
          }
        },
        child: Scaffold(
          backgroundColor: isDark
              ? AppColors.darkBackground
              : AppColors.lightBackground,
          appBar: PrimaryAppBar(
            title: '',
            customTitle: BlocBuilder<DebtDetailBloc, DebtDetailState>(
              builder: (context, state) {
                String title = initialTitle ?? 'Detail Catatan';
                if (state is DebtDetailLoaded) {
                  title = state.debt.type.name == 'debt'
                      ? 'Detail Utang'
                      : 'Detail Piutang';
                }
                return Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.white,
                  ),
                );
              },
            ),
            actions: [
              Builder(
                builder: (context) => IconButton(
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.white,
                  ),
                  onPressed: () => _confirmDelete(context),
                ),
              ),
            ],
          ),
          body: BlocBuilder<DebtDetailBloc, DebtDetailState>(
            builder: (context, state) {
              if (state is DebtDetailLoading || state is DebtDetailInitial) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is DebtDetailError) {
                return Center(child: Text(state.message));
              }

              if (state is DebtDetailLoaded) {
                final debt = state.debt;
                final isDebt = debt.type.name == 'debt';
                final themeColor = isDebt
                    ? AppColors.expense
                    : AppColors.income;

                return Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: themeColor.withAlpha(20),
                        border: Border(
                          bottom: BorderSide(color: themeColor.withAlpha(30)),
                        ),
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: themeColor,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: themeColor.withAlpha(80),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Icon(
                              isDebt
                                  ? Icons.trending_down_rounded
                                  : Icons.trending_up_rounded,
                              color: AppColors.white,
                              size: 32,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            formatCurrency(debt.amount),
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: themeColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            debt.isPaid ? UiLabels.paid : UiLabels.unpaid,
                            style: TextStyle(
                              color: themeColor.withAlpha(200),
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildInfoSection(isDark, debt),
                            const SizedBox(height: 32),
                            _buildHistorySection(isDark, state.transactions),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildInfoSection(bool isDark, DebtEntity debt) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.info_outline_rounded,
              size: 20,
              color: AppColors.divider,
            ),
            const SizedBox(width: 8),
            Text(
              'INFORMASI',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.divider,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : AppColors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.divider.withAlpha(30)),
          ),
          child: Column(
            children: [
              _buildDetailRow(
                'Jenis',
                debt.type.name == 'debt'
                    ? 'Utang ke Orang'
                    : 'Piutang (Orang Utang)',
              ),
              const Divider(height: 32),
              _buildDetailRow(
                'Keterangan',
                debt.title.isEmpty ? '-' : debt.title,
              ),
              const Divider(height: 32),
              _buildDetailRow('Nama Orang', debt.personName),
              const Divider(height: 32),
              _buildDetailRow('Tanggal Dibuat', formatDate(debt.createdAt)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHistorySection(
    bool isDark,
    List<TransactionEntity> transactions,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.history_rounded,
              size: 20,
              color: AppColors.divider,
            ),
            const SizedBox(width: 8),
            Text(
              'RIWAYAT PEMBAYARAN',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.divider,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (transactions.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.divider.withAlpha(20)),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.history_toggle_off_rounded,
                  size: 48,
                  color: AppColors.divider,
                ),
                SizedBox(height: 12),
                Text(
                  'Belum ada riwayat pembayaran',
                  style: TextStyle(color: AppColors.divider),
                ),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: transactions.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) =>
                _buildTransactionItem(transactions[index], isDark),
          ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.divider,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionItem(TransactionEntity tx, bool isDark) {
    final isIncome = tx.type.name == 'income';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider.withAlpha(30)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: (isIncome ? AppColors.income : AppColors.expense)
                  .withAlpha(26),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isIncome
                  ? Icons.trending_up_rounded
                  : Icons.trending_down_rounded,
              color: isIncome ? AppColors.income : AppColors.expense,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.note ?? 'Transaksi',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  formatDate(tx.date),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.divider,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${isIncome ? '+' : '-'} ${formatCurrency(tx.amount)}',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: isIncome ? AppColors.income : AppColors.expense,
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Data'),
        content: const Text(
          'Apakah Anda yakin ingin menghapus data ini? Semua riwayat terkait juga akan terhapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<DebtDetailBloc>().add(DeleteDebt(debtId));
            },
            child: const Text(
              'Hapus',
              style: TextStyle(color: AppColors.expense),
            ),
          ),
        ],
      ),
    );
  }
}
