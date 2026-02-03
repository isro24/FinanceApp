import 'package:finance_app/core/router/route_paths.dart';
import 'package:finance_app/domain/entities/debt_entity.dart';
import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/presentation/pages/debt/list/bloc/debt_list_bloc.dart';
import 'package:finance_app/presentation/pages/debt/list/bloc/debt_list_event.dart';
import 'package:finance_app/presentation/pages/debt/list/bloc/debt_list_state.dart';
import 'package:finance_app/presentation/pages/debt/list/sections/debt_list_section.dart';
import 'package:finance_app/presentation/pages/debt/list/sections/debt_summary_section.dart';
import 'package:finance_app/presentation/pages/debt/list/widgets/debt_filter_modal.dart';

import 'package:finance_app/presentation/pages/transaction/list/sections/transaction_search_section.dart';
import 'package:finance_app/presentation/widgets/shared/primary_app_bar.dart';
import 'package:finance_app/presentation/widgets/shared/primary_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class DebtListPage extends StatefulWidget {
  const DebtListPage({super.key});

  @override
  State<DebtListPage> createState() => _DebtListPageState();
}

class _DebtListPageState extends State<DebtListPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<DebtListBloc>().add(const LoadDebts());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _navigateToAdd() {
    context.push(RoutePaths.debtAdd);
  }

  void _navigateToEdit(DebtEntity debt) {
    context.push(RoutePaths.debtAdd, extra: debt.id);
  }

  void _showDetail(BuildContext context, DebtEntity debt) {
    final title = debt.type.name == 'debt' ? 'Detail Utang' : 'Detail Piutang';
    context
        .push(RoutePaths.debtDetail, extra: {'id': debt.id, 'title': title})
        .then((_) {
          if (mounted) {
            context.read<DebtListBloc>().add(const LoadDebts());
          }
        });
  }

  void _showFilterModal(BuildContext context, DebtListLoaded state) {
    final bloc = context.read<DebtListBloc>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (context) => BlocProvider.value(
        value: bloc,
        child: DebtFilterModal(
          currentSort: state.sortOption,
          currentFilterStatus: state.filterStatus,
          currentFilterType: state.filterType,
          onApply: (sortOption, filterStatus, filterType) {
            bloc.add(
              LoadDebts(
                query: _searchController.text,
                sortOption: sortOption,
                filterStatus: filterStatus,
                filterType: filterType,
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: const PrimaryAppBar(title: 'Utang Piutang'),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(13),
              spreadRadius: 2,
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: PrimaryButton(
            text: 'Tambah Catatan Baru',
            onPressed: _navigateToAdd,
          ),
        ),
      ),
      body: BlocBuilder<DebtListBloc, DebtListState>(
        builder: (context, state) {
          if (state is DebtListLoading || state is DebtListInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is DebtListError) {
            return Center(child: Text(state.message));
          }

          if (state is DebtListLoaded) {
            if (_searchController.text.isEmpty && state.query.isNotEmpty) {
              _searchController.text = state.query;
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<DebtListBloc>().add(const LoadDebts());
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                children: [
                  TransactionSearchSection(
                    controller: _searchController,
                    onChanged: (value) {
                      context.read<DebtListBloc>().add(SearchDebts(value));
                    },
                    onFilterTap: () => _showFilterModal(context, state),
                  ),
                  const SizedBox(height: 16),
                  DebtSummarySection(
                    totalDebt: state.totalDebt,
                    totalCredit: state.totalCredit,
                  ),
                  const SizedBox(height: 24),
                  DebtListSection(
                    debts: state.debts,
                    onTap: (debt) => _showDetail(context, debt),
                    onEdit: _navigateToEdit,
                  ),
                ],
              ),
            );
          }

          return const Center(child: Text('Terjadi kesalahan data'));
        },
      ),
    );
  }
}
