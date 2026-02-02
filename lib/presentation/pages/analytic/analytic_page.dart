import 'package:finance_app/presentation/pages/analytic/bloc/analytic_bloc.dart';
import 'package:finance_app/presentation/pages/analytic/bloc/analytic_event.dart';
import 'package:finance_app/presentation/pages/analytic/bloc/analytic_state.dart';
import 'package:finance_app/presentation/pages/analytic/sections/analytic_budget_section.dart';
import 'package:finance_app/presentation/pages/analytic/sections/analytic_insight_section.dart';
import 'package:finance_app/presentation/pages/analytic/sections/analytic_pie_chart_section.dart';
import 'package:finance_app/presentation/pages/analytic/sections/analytic_trend_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AnalyticPage extends StatefulWidget {
  const AnalyticPage({super.key});

  @override
  State<AnalyticPage> createState() => _AnalyticPageState();
}

class _AnalyticPageState extends State<AnalyticPage> {
  @override
  void initState() {
    super.initState();
    context.read<AnalyticBloc>().add(const LoadAnalyticData());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AnalyticBloc, AnalyticState>(
      builder: (context, state) {
        if (state is AnalyticLoading || state is AnalyticInitial) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is AnalyticError) {
          return Center(child: Text(state.message));
        }

        if (state is AnalyticLoaded) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnalyticPieChartSection(
                  categoryData: state.expenseByCategory,
                  walletData: state.expenseByWallet,
                  total: state.totalExpense,
                ),
                const SizedBox(height: 16),

                AnalyticTrendSection(
                  incomeData: state.weeklyIncome,
                  expenseData: state.weeklyExpense,
                  dates: state.weeklyDates,
                ),
                const SizedBox(height: 16),

                AnalyticBudgetSection(
                  data: state.budgetVsSpendingData,
                  totalBudget: state.totalBudget,
                  totalSpent: state.totalBudgetSpent,
                  selectedMonth: state.selectedBudgetMonth,
                  onMonthChanged: (newMonth) {
                    context.read<AnalyticBloc>().add(
                      ChangeAnalyticBudgetMonth(newMonth),
                    );
                  },
                ),
                const SizedBox(height: 16),

                AnalyticInsightSection(
                  title: 'Insight',
                  message: state.insightMessage,
                  icon: Icons.lightbulb,
                ),
                const SizedBox(height: 80),
              ],
            ),
          );
        }

        return const Center(child: Text('Terjadi kesalahan data'));
      },
    );
  }
}
