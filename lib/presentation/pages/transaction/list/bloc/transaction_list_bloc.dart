import 'dart:async';
import 'package:finance_app/core/utils/date_time_helper.dart';
import 'package:finance_app/domain/usecases/transaction/delete_transaction_usecase.dart';
import 'package:finance_app/domain/usecases/transaction/get_transactions_usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'transaction_list_event.dart';
import 'transaction_list_state.dart';

class TransactionListBloc
    extends Bloc<TransactionListEvent, TransactionListState> {
  final GetTransactionsUseCase _getTransactionsUseCase;
  final DeleteTransactionUseCase _deleteTransactionUseCase;
  StreamSubscription? _eventSubscription;

  TransactionListBloc({
    required GetTransactionsUseCase getTransactionsUseCase,
    required DeleteTransactionUseCase deleteTransactionUseCase,
  }) : _getTransactionsUseCase = getTransactionsUseCase,
       _deleteTransactionUseCase = deleteTransactionUseCase,
       super(const TransactionListInitial()) {
    on<LoadTransactions>(_onLoadTransactions);
    on<SearchTransactions>(_onSearchTransactions);
    on<DeleteTransaction>(_onDeleteTransaction);

    on<ChangeSort>(_onChangeSort);
    _eventSubscription = _getTransactionsUseCase.onTransactionChange.listen((
      event,
    ) {
      _onGlobalUpdate();
    });
  }

  void _onGlobalUpdate() {
    final currentState = state;
    final query = (currentState is TransactionListLoaded)
        ? currentState.searchQuery
        : '';
    final month = (currentState is TransactionListLoaded)
        ? currentState.filterMonth
        : null;
    final date = (currentState is TransactionListLoaded)
        ? currentState.filterDate
        : null;

    String filterType = 'all';
    String sortOption = 'date_desc';

    if (currentState is TransactionListLoaded) {
      filterType = currentState.filterType;
      sortOption = currentState.sortOption;
    }

    add(
      LoadTransactions(
        query: query,
        month: month,
        date: date,
        filterType: filterType,
        sortOption: sortOption,
      ),
    );
  }

  Future<void> _onLoadTransactions(
    LoadTransactions event,
    Emitter<TransactionListState> emit,
  ) async {
    if (state is! TransactionListLoaded) {
      emit(const TransactionListLoading());
    }

    try {
      DateTime? startDate;
      DateTime? endDate;

      if (event.date != null) {
        startDate = DateTimeHelper.getStartOfDay(event.date!);
        endDate = DateTimeHelper.getEndOfDay(event.date!);
      } else if (event.month != null) {
        startDate = DateTimeHelper.getStartOfMonth(event.month!);
        endDate = DateTimeHelper.getEndOfMonth(event.month!);
      }

      final data = await _getTransactionsUseCase.execute(
        query: event.query,
        sortOption: event.sortOption,
        filterType: event.filterType,
        startDate: startDate,
        endDate: endDate,
      );

      emit(
        TransactionListLoaded(
          transactions: data.transactions,
          categoriesMap: data.categoriesMap,
          walletsMap: data.walletsMap,
          totalIncome: data.totalIncome,
          totalExpense: data.totalExpense,
          searchQuery: event.query,
          filterMonth: event.month,
          filterDate: event.date,
          filterType: event.filterType,
          sortOption: event.sortOption,
        ),
      );
    } catch (e) {
      emit(TransactionListError('Gagal memuat transaksi: $e'));
    }
  }

  Future<void> _onSearchTransactions(
    SearchTransactions event,
    Emitter<TransactionListState> emit,
  ) async {
    final currentState = state;
    final month = (currentState is TransactionListLoaded)
        ? currentState.filterMonth
        : null;
    final date = (currentState is TransactionListLoaded)
        ? currentState.filterDate
        : null;

    String filterType = 'all';
    String sortOption = 'date_desc';

    if (currentState is TransactionListLoaded) {
      filterType = currentState.filterType;
      sortOption = currentState.sortOption;
    }

    add(
      LoadTransactions(
        query: event.query,
        month: month,
        date: date,
        filterType: filterType,
        sortOption: sortOption,
      ),
    );
  }

  Future<void> _onChangeSort(
    ChangeSort event,
    Emitter<TransactionListState> emit,
  ) async {
    final currentState = state;
    final query = (currentState is TransactionListLoaded)
        ? currentState.searchQuery
        : '';
    final month = (currentState is TransactionListLoaded)
        ? currentState.filterMonth
        : null;
    final date = (currentState is TransactionListLoaded)
        ? currentState.filterDate
        : null;

    final filterType = (currentState is TransactionListLoaded)
        ? currentState.filterType
        : 'all';

    add(
      LoadTransactions(
        query: query,
        month: month,
        date: date,
        filterType: filterType,
        sortOption: event.sortOption,
      ),
    );
  }

  Future<void> _onDeleteTransaction(
    DeleteTransaction event,
    Emitter<TransactionListState> emit,
  ) async {
    final currentState = state;
    if (currentState is TransactionListLoaded) {
      try {
        await _deleteTransactionUseCase.execute(event.id);
      } catch (e) {
        emit(TransactionListError('Gagal menghapus transaksi: $e'));
      }
    }
  }

  @override
  Future<void> close() {
    _eventSubscription?.cancel();
    return super.close();
  }
}
