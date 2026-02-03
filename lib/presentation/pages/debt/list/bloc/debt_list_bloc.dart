import 'package:finance_app/core/services/global_event_bus.dart';
import 'package:finance_app/domain/usecases/debt/get_debts_usecase.dart';
import 'package:finance_app/domain/usecases/debt/pay_debt_usecase.dart';
import 'package:finance_app/presentation/pages/debt/list/bloc/debt_list_event.dart';
import 'package:finance_app/presentation/pages/debt/list/bloc/debt_list_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';

class DebtListBloc extends Bloc<DebtListEvent, DebtListState> {
  final GetDebtsUseCase _getDebtsUseCase;
  final PayDebtUseCase _payDebtUseCase;

  DebtListBloc({
    required GetDebtsUseCase getDebtsUseCase,
    required PayDebtUseCase payDebtUseCase,
  }) : _getDebtsUseCase = getDebtsUseCase,
       _payDebtUseCase = payDebtUseCase,
       super(const DebtListInitial()) {
    on<LoadDebts>(_onLoadDebts);
    on<SearchDebts>(
      _onSearchDebts,
      transformer: _debounce(const Duration(milliseconds: 300)),
    );
    on<ChangeSort>(_onChangeSort);
    on<ChangeFilterStatus>(_onChangeFilterStatus);
    on<UpdateDebtStatusEvent>(
      (event, emit) => _onUpdateDebtStatus(event, emit),
    );

    GlobalEventBus.onDebtUpdated.addListener(_onGlobalUpdate);
  }

  EventTransformer<T> _debounce<T>(Duration duration) {
    return (events, mapper) => events.debounceTime(duration).flatMap(mapper);
  }

  void _onGlobalUpdate() {
    final currentState = state;
    if (currentState is DebtListLoaded) {
      add(
        LoadDebts(
          query: currentState.query,
          sortOption: currentState.sortOption,
          filterStatus: currentState.filterStatus,
          filterType: currentState.filterType,
        ),
      );
    } else {
      add(const LoadDebts());
    }
  }

  Future<void> _onLoadDebts(
    LoadDebts event,
    Emitter<DebtListState> emit,
  ) async {
    if (state is! DebtListLoaded) {
      emit(const DebtListLoading());
    }

    try {
      final data = await _getDebtsUseCase.execute(
        query: event.query,
        sortOption: event.sortOption,
        filterStatus: event.filterStatus,
        filterType: event.filterType,
      );

      emit(
        DebtListLoaded(
          debts: data.debts,
          totalDebt: data.totalDebt,
          totalCredit: data.totalCredit,
          query: event.query,
          sortOption: event.sortOption,
          filterStatus: event.filterStatus,
          filterType: event.filterType,
        ),
      );
    } catch (e) {
      emit(DebtListError('Gagal memuat daftar utang: $e'));
    }
  }

  Future<void> _onSearchDebts(
    SearchDebts event,
    Emitter<DebtListState> emit,
  ) async {
    final currentState = state;
    if (currentState is DebtListLoaded) {
      add(
        LoadDebts(
          query: event.query,
          sortOption: currentState.sortOption,
          filterStatus: currentState.filterStatus,
          filterType: currentState.filterType,
        ),
      );
    }
  }

  Future<void> _onChangeSort(
    ChangeSort event,
    Emitter<DebtListState> emit,
  ) async {
    final currentState = state;
    if (currentState is DebtListLoaded) {
      add(
        LoadDebts(
          query: currentState.query,
          sortOption: event.sortOption,
          filterStatus: currentState.filterStatus,
          filterType: currentState.filterType,
        ),
      );
    }
  }

  Future<void> _onChangeFilterStatus(
    ChangeFilterStatus event,
    Emitter<DebtListState> emit,
  ) async {
    final currentState = state;
    if (currentState is DebtListLoaded) {
      add(
        LoadDebts(
          query: currentState.query,
          sortOption: currentState.sortOption,
          filterStatus: event.filterStatus,
          filterType: currentState.filterType,
        ),
      );
    }
  }

  Future<void> _onUpdateDebtStatus(
    UpdateDebtStatusEvent event,
    Emitter<DebtListState> emit,
  ) async {
    try {
      await _payDebtUseCase.execute(event.debtId, event.isPaid);
      GlobalEventBus.triggerDebtUpdate();
    } catch (e) {
      emit(DebtListError('Gagal mengubah status: $e'));
    }
  }

  @override
  Future<void> close() {
    GlobalEventBus.onDebtUpdated.removeListener(_onGlobalUpdate);
    return super.close();
  }
}
