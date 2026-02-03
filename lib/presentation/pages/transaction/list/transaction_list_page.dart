import 'package:collection/collection.dart';
import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/core/router/route_paths.dart';
import 'package:finance_app/presentation/pages/transaction/list/sections/transaction_date_select_section.dart';
import 'package:finance_app/presentation/pages/transaction/list/sections/transaction_list_section.dart';
import 'package:finance_app/presentation/pages/transaction/list/sections/transaction_search_section.dart';
import 'package:finance_app/presentation/pages/transaction/list/sections/transaction_summary_section.dart';
import 'package:finance_app/presentation/pages/transaction/list/widgets/transaction_filter_modal.dart';
import 'package:finance_app/domain/entities/category_entity.dart';
import 'package:finance_app/domain/entities/transaction_entity.dart';
import 'package:finance_app/domain/entities/wallet_entity.dart';
import 'package:finance_app/presentation/pages/transaction/list/bloc/transaction_list_bloc.dart';
import 'package:finance_app/presentation/pages/transaction/list/bloc/transaction_list_event.dart';
import 'package:finance_app/presentation/pages/transaction/list/bloc/transaction_list_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finance_app/presentation/widgets/shared/snackbar_helper.dart';
import 'package:go_router/go_router.dart';
import 'package:finance_app/presentation/pages/transaction/list/widgets/transaction_detail_modal.dart';
import 'package:finance_app/presentation/widgets/shared/delete_confirm_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TransactionListPage extends StatefulWidget {
  const TransactionListPage({super.key});

  @override
  State<TransactionListPage> createState() => _TransactionListPageState();
}

class _TransactionListPageState extends State<TransactionListPage> {
  final TextEditingController _searchController = TextEditingController();
  bool _showSummary = true;
  bool _showTransfers = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
    context.read<TransactionListBloc>().add(const LoadTransactions());
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _showSummary = prefs.getBool('show_summary') ?? true;
      _showTransfers = prefs.getBool('show_transfers') ?? true;
    });
  }

  void _goToEditPage(TransactionEntity transaction) {
    if (transaction.debtId != null && transaction.debtId! > 0) {
      SnackBarHelper.show(
        context,
        message:
            'Transaksi ini dikelola otomatis. Silakan edit melalui halaman Utang Piutang.',
        isError: true,
      );
      return;
    }
    context.push(RoutePaths.transactionAdd, extra: transaction.id);
  }

  Future<void> _deleteTransaction(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => const DeleteConfirmDialog(
        title: 'Hapus Transaksi',
        message: 'Yakin ingin menghapus transaksi ini?',
      ),
    );

    if (confirm == true && mounted) {
      context.read<TransactionListBloc>().add(DeleteTransaction(id));
    }
  }

  void _showDetailModal(
    TransactionEntity transaction,
    Map<int, CategoryEntity> categoriesMap,
    Map<int, WalletEntity> walletsMap,
    List<TransactionEntity> allTransactions,
  ) {
    String? counterpartWalletName;
    if (transaction.categoryId == 0) {
      final counterpart = allTransactions.firstWhereOrNull(
        (t) =>
            t.id != transaction.id &&
            t.categoryId == 0 &&
            t.amount == transaction.amount &&
            t.date.isAtSameMomentAs(transaction.date),
      );
      if (counterpart != null) {
        counterpartWalletName = walletsMap[counterpart.walletId]?.name;
      }
    }

    showDialog(
      context: context,
      builder: (context) => TransactionDetailModal(
        transaction: transaction,
        category: categoriesMap[transaction.categoryId],
        walletsMap: walletsMap,
        counterpartWalletName: counterpartWalletName,
        onDelete: () {
          Navigator.pop(context);
          _deleteTransaction(transaction.id);
        },
      ),
    );
  }

  void _showFilterModal(BuildContext context, TransactionListLoaded state) {
    final bloc = context.read<TransactionListBloc>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: AppColors.transparent,
      builder: (context) => BlocProvider.value(
        value: bloc,
        child: TransactionFilterModal(
          currentSort: state.sortOption,
          currentFilterType: state.filterType,
          showSummary: _showSummary,
          showTransfers: _showTransfers,
          onApply: (sort, filter, summary, showTransfers) async {
            setState(() {
              _showSummary = summary;
              _showTransfers = showTransfers;
            });
            final prefs = await SharedPreferences.getInstance();
            await prefs.setBool('show_summary', summary);
            await prefs.setBool('show_transfers', showTransfers);
            bloc.add(
              LoadTransactions(
                query: _searchController.text,
                month: state.filterMonth,
                date: state.filterDate,
                filterType: filter,
                sortOption: sort,
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<TransactionListBloc, TransactionListState>(
        builder: (context, state) {
          if (state is TransactionListLoading ||
              state is TransactionListInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is TransactionListError) {
            return Center(child: Text(state.message));
          }

          if (state is TransactionListLoaded) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              children: [
                TransactionDateSelectSection(
                  selectedDate: state.filterDate,
                  selectedMonth: state.filterMonth,
                  onMonthChanged: (offset) {
                    final currentMonth = state.filterMonth ?? DateTime.now();
                    final newMonth = DateTime(
                      currentMonth.year,
                      currentMonth.month + offset,
                    );
                    context.read<TransactionListBloc>().add(
                      LoadTransactions(
                        query: _searchController.text,
                        month: newMonth,
                        date: null,
                        filterType: state.filterType,
                        sortOption: state.sortOption,
                      ),
                    );
                  },
                  onDateTap: () async {
                    final pickedDate = await showDatePicker(
                      context: context,
                      initialDate:
                          state.filterDate ??
                          state.filterMonth ??
                          DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                      locale: const Locale('id', 'ID'),
                    );

                    if (pickedDate != null) {
                      if (context.mounted) {
                        context.read<TransactionListBloc>().add(
                          LoadTransactions(
                            query: _searchController.text,
                            month: null,
                            date: pickedDate,
                            filterType: state.filterType,
                            sortOption: state.sortOption,
                          ),
                        );
                      }
                    }
                  },
                ),
                const SizedBox(height: 16),
                TransactionSearchSection(
                  controller: _searchController,
                  onChanged: (val) {
                    context.read<TransactionListBloc>().add(
                      SearchTransactions(val),
                    );
                  },
                  onFilterTap: () => _showFilterModal(context, state),
                ),
                const SizedBox(height: 12),
                if (_showSummary) ...[
                  TransactionSummarySection(
                    totalIncome: state.totalIncome,
                    totalExpense: state.totalExpense,
                  ),
                  const SizedBox(height: 6),
                ],
                TransactionListSection(
                  transactions: _showTransfers
                      ? state.transactions
                      : state.transactions
                            .where((t) => t.categoryId != 0)
                            .toList(),
                  categoriesMap: state.categoriesMap,
                  walletsMap: state.walletsMap,
                  onTap: (transaction) => _showDetailModal(
                    transaction,
                    state.categoriesMap,
                    state.walletsMap,
                    state.transactions,
                  ),
                  onEditTap: (transaction) => _goToEditPage(transaction),
                ),
              ],
            );
          }

          return const Center(child: Text('Terjadi kesalahan data'));
        },
      ),
    );
  }
}
