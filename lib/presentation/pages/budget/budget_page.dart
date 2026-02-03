import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/domain/entities/budget_entity.dart';
import 'package:finance_app/presentation/pages/budget/sections/budget_list_section.dart';
import 'package:finance_app/presentation/pages/budget/sections/budget_month_select_section.dart';
import 'package:finance_app/presentation/pages/budget/sections/budget_summary_section.dart';
import 'package:finance_app/presentation/pages/budget/widgets/add_budget_dialog.dart';
import 'package:finance_app/presentation/widgets/shared/primary_app_bar.dart';
import 'package:finance_app/presentation/widgets/shared/primary_button.dart';
import 'package:finance_app/presentation/widgets/shared/snackbar_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'bloc/budget_bloc.dart';
import 'bloc/budget_event.dart';
import 'bloc/budget_state.dart';

import 'package:finance_app/presentation/widgets/shared/delete_confirm_dialog.dart';

class BudgetPage extends StatefulWidget {
  const BudgetPage({super.key});

  @override
  State<BudgetPage> createState() => _BudgetPageState();
}

class _BudgetPageState extends State<BudgetPage> {
  @override
  void initState() {
    super.initState();
    context.read<BudgetBloc>().add(LoadBudgets(DateTime.now()));
  }

  void _changeMonth(int offset) {
    context.read<BudgetBloc>().add(UpdateSelectedMonth(offset));
  }

  Future<void> _showAddEditBudgetDialog(
    BudgetLoaded state, {
    BudgetEntity? budget,
  }) async {
    final existingCategoryIds = state.budgets.map((b) => b.categoryId).toSet();
    final availableCategories = state.categories.where((c) {
      if (budget != null && c.id == budget.categoryId) return true;
      return !existingCategoryIds.contains(c.id);
    }).toList();

    if (availableCategories.isEmpty && budget == null) {
      SnackBarHelper.show(
        context,
        message: 'Semua kategori pengeluaran sudah memiliki anggaran.',
      );
      return;
    }

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) => AddBudgetDialog(
        budget: budget,
        categories: state.categories,
        existingCategoryIds: existingCategoryIds,
      ),
    );

    if (result != null) {
      final amount = result['amount'] as int;
      final catId = result['categoryId'] as int;

      final newBudget = BudgetEntity(
        id: budget?.id ?? 0,
        categoryId: catId,
        amount: amount,
        month: state.selectedMonth.month,
        year: state.selectedMonth.year,
      );

      context.read<BudgetBloc>().add(SaveBudget(newBudget));
    }
  }

  Future<void> _deleteBudget(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => const DeleteConfirmDialog(
        title: 'Hapus Anggaran',
        message: 'Yakin ingin menghapus anggaran ini?',
      ),
    );

    if (confirm == true) {
      context.read<BudgetBloc>().add(DeleteBudget(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.darkCard : AppColors.white;

    return BlocListener<BudgetBloc, BudgetState>(
      listener: (context, state) {
        if (state is BudgetActionSuccess) {
          SnackBarHelper.show(context, message: state.message);
        }
        if (state is BudgetError) {
          SnackBarHelper.show(context, message: state.message, isError: true);
        }
      },
      child: BlocBuilder<BudgetBloc, BudgetState>(
        buildWhen: (previous, current) =>
            current is! BudgetActionSuccess && current is! BudgetError,
        builder: (context, state) {
          if (state is BudgetLoading || state is BudgetInitial) {
            return const Scaffold(
              appBar: PrimaryAppBar(title: 'Anggaran'),
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (state is BudgetLoaded) {
            int totalBudget = state.budgets.fold(0, (sum, b) => sum + b.amount);
            int totalSpent = state.expenseByCategory.values.fold(
              0,
              (sum, e) => sum + e,
            );

            return Scaffold(
              resizeToAvoidBottomInset: false,
              appBar: const PrimaryAppBar(title: 'Anggaran'),

              body: ListView(
                padding: const EdgeInsets.only(bottom: 100),
                children: [
                  BudgetMonthSelectSection(
                    selectedDate: state.selectedMonth,
                    onMonthChanged: _changeMonth,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: BudgetSummarySection(
                      totalBudget: totalBudget,
                      totalSpent: totalSpent,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: BudgetListSection(
                      budgets: state.budgets,
                      categories: state.categories,
                      expenseByCategory: state.expenseByCategory,
                      onEdit: (budget) =>
                          _showAddEditBudgetDialog(state, budget: budget),
                      onDelete: _deleteBudget,
                    ),
                  ),
                ],
              ),
              bottomNavigationBar: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardColor,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.black.withAlpha(13),
                      spreadRadius: 2,
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: PrimaryButton(
                    text: 'Tambah Anggaran',
                    onPressed: () => _showAddEditBudgetDialog(state),
                  ),
                ),
              ),
            );
          }

          return const Scaffold(body: Center(child: Text('Terjadi kesalahan')));
        },
      ),
    );
  }
}
