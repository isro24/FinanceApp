import 'dart:async';
import 'package:finance_app/core/services/global_event_bus.dart';
import 'package:finance_app/domain/usecases/budget/delete_budget_usecase.dart';
import 'package:finance_app/domain/usecases/budget/get_budget_list_data_usecase.dart';
import 'package:finance_app/domain/usecases/budget/set_budget_usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'budget_event.dart';
import 'budget_state.dart';

class BudgetBloc extends Bloc<BudgetEvent, BudgetState> {
  final GetBudgetListDataUseCase _getBudgetListDataUseCase;
  final SetBudgetUseCase _setBudgetUseCase;
  final DeleteBudgetUseCase _deleteBudgetUseCase;

  BudgetBloc({
    required GetBudgetListDataUseCase getBudgetListDataUseCase,
    required SetBudgetUseCase setBudgetUseCase,
    required DeleteBudgetUseCase deleteBudgetUseCase,
  }) : _getBudgetListDataUseCase = getBudgetListDataUseCase,
       _setBudgetUseCase = setBudgetUseCase,
       _deleteBudgetUseCase = deleteBudgetUseCase,
       super(const BudgetInitial()) {
    on<LoadBudgets>(_onLoadBudgets);
    on<UpdateSelectedMonth>(_onUpdateSelectedMonth);
    on<SaveBudget>(_onSaveBudget);
    on<DeleteBudget>(_onDeleteBudget);

    GlobalEventBus.onDataChanged.addListener(_onGlobalUpdate);
  }

  void _onGlobalUpdate() {
    if (state is BudgetLoaded) {
      add(LoadBudgets((state as BudgetLoaded).selectedMonth));
    } else {
      add(LoadBudgets(DateTime.now()));
    }
  }

  Future<void> _onLoadBudgets(
    LoadBudgets event,
    Emitter<BudgetState> emit,
  ) async {
    final currentState = state;
    if (currentState is! BudgetLoaded) {
      emit(const BudgetLoading());
    }

    try {
      final data = await _getBudgetListDataUseCase.execute(event.date);

      emit(
        BudgetLoaded(
          budgets: data.budgets,
          categories: data.categories,
          expenseByCategory: data.expenseByCategory.map(
            (key, value) => MapEntry(key, value.toInt()),
          ),
          selectedMonth: data.selectedMonth,
        ),
      );
    } catch (e) {
      emit(BudgetError('Gagal memuat data anggaran: $e'));
    }
  }

  void _onUpdateSelectedMonth(
    UpdateSelectedMonth event,
    Emitter<BudgetState> emit,
  ) {
    if (state is BudgetLoaded) {
      final currentMonth = (state as BudgetLoaded).selectedMonth;
      final newMonth = DateTime(
        currentMonth.year,
        currentMonth.month + event.monthOffset,
      );
      add(LoadBudgets(newMonth));
    }
  }

  Future<void> _onSaveBudget(
    SaveBudget event,
    Emitter<BudgetState> emit,
  ) async {
    final currentState = state;
    DateTime? selectedMonth;
    if (currentState is BudgetLoaded) {
      selectedMonth = currentState.selectedMonth;
    }

    try {
      await _setBudgetUseCase.execute(event.budget);
      GlobalEventBus.triggerDataChanged();
      emit(const BudgetActionSuccess('Anggaran berhasil disimpan'));

      if (selectedMonth != null) {
        add(LoadBudgets(selectedMonth));
      }
    } catch (e) {
      emit(BudgetError('Gagal menyimpan anggaran: $e'));
    }
  }

  Future<void> _onDeleteBudget(
    DeleteBudget event,
    Emitter<BudgetState> emit,
  ) async {
    final currentState = state;
    DateTime? selectedMonth;
    if (currentState is BudgetLoaded) {
      selectedMonth = currentState.selectedMonth;
    }

    try {
      await _deleteBudgetUseCase.execute(event.id);
      GlobalEventBus.triggerDataChanged();
      emit(const BudgetActionSuccess('Anggaran berhasil dihapus'));

      if (selectedMonth != null) {
        add(LoadBudgets(selectedMonth));
      }
    } catch (e) {
      emit(BudgetError('Gagal menghapus anggaran: $e'));
    }
  }

  @override
  Future<void> close() {
    GlobalEventBus.onDataChanged.removeListener(_onGlobalUpdate);
    return super.close();
  }
}
