import 'package:finance_app/core/services/global_event_bus.dart';
import 'package:finance_app/domain/usecases/analytic/get_analytic_stats_usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'analytic_event.dart';
import 'analytic_state.dart';

class AnalyticBloc extends Bloc<AnalyticEvent, AnalyticState> {
  final GetAnalyticStatsUseCase _getAnalyticStatsUseCase;

  AnalyticBloc({required GetAnalyticStatsUseCase getAnalyticStatsUseCase})
    : _getAnalyticStatsUseCase = getAnalyticStatsUseCase,
      super(const AnalyticInitial()) {
    on<LoadAnalyticData>(_onLoadAnalyticData);
    on<ChangeAnalyticBudgetMonth>(_onChangeAnalyticBudgetMonth);

    GlobalEventBus.onTransactionUpdated.addListener(_onGlobalUpdate);
  }

  void _onGlobalUpdate() {
    add(const LoadAnalyticData());
  }

  Future<void> _onLoadAnalyticData(
    LoadAnalyticData event,
    Emitter<AnalyticState> emit,
  ) async {
    emit(const AnalyticLoading());

    try {
      final stats = await _getAnalyticStatsUseCase.execute(DateTime.now());

      emit(
        AnalyticLoaded(
          expenseByCategory: stats.expenseByCategory,
          totalExpense: stats.totalExpense,
          weeklyIncome: stats.weeklyIncome,
          weeklyExpense: stats.weeklyExpense,
          weeklyDates: stats.weeklyDates,
          budgetVsSpendingData: stats.budgetVsSpendingData,
          totalBudget: stats.totalBudget,
          totalBudgetSpent: stats.totalBudgetSpent,
          selectedBudgetMonth: stats.selectedBudgetMonth,
          expenseByWallet: stats.expenseByWallet,
          insightMessage: stats.insightMessage,
        ),
      );
    } catch (e) {
      emit(AnalyticError('Gagal memuat data analitik: $e'));
    }
  }

  Future<void> _onChangeAnalyticBudgetMonth(
    ChangeAnalyticBudgetMonth event,
    Emitter<AnalyticState> emit,
  ) async {
    final currentState = state;
    if (currentState is AnalyticLoaded) {
      try {
        final stats = await _getAnalyticStatsUseCase.execute(event.month);

        emit(
          AnalyticLoaded(
            expenseByCategory: stats.expenseByCategory,
            totalExpense: stats.totalExpense,
            weeklyIncome: stats.weeklyIncome,
            weeklyExpense: stats.weeklyExpense,
            weeklyDates: stats.weeklyDates,
            budgetVsSpendingData: stats.budgetVsSpendingData,
            totalBudget: stats.totalBudget,
            totalBudgetSpent: stats.totalBudgetSpent,
            selectedBudgetMonth: stats.selectedBudgetMonth,
            expenseByWallet: stats.expenseByWallet,
            insightMessage: stats.insightMessage,
          ),
        );
      } catch (e) {
        emit(AnalyticError('Gagal merubah bulan anggaran: $e'));
      }
    }
  }

  @override
  Future<void> close() {
    GlobalEventBus.onTransactionUpdated.removeListener(_onGlobalUpdate);
    return super.close();
  }
}
