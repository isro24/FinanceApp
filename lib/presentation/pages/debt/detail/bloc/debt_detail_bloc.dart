import 'package:finance_app/domain/usecases/debt/delete_debt_usecase.dart';
import 'package:finance_app/domain/usecases/debt/get_debt_detail_usecase.dart';
import 'package:finance_app/domain/usecases/debt/get_debt_transactions_usecase.dart';
import 'package:finance_app/domain/usecases/transaction/delete_transaction_usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'debt_detail_event.dart';
import 'debt_detail_state.dart';

class DebtDetailBloc extends Bloc<DebtDetailEvent, DebtDetailState> {
  final GetDebtDetailUseCase _getDebtDetailUseCase;
  final GetDebtTransactionsUseCase _getDebtTransactionsUseCase;
  final DeleteTransactionUseCase _deleteTransactionUseCase;
  final DeleteDebtUseCase _deleteDebtUseCase;

  DebtDetailBloc({
    required GetDebtDetailUseCase getDebtDetailUseCase,
    required GetDebtTransactionsUseCase getDebtTransactionsUseCase,
    required DeleteTransactionUseCase deleteTransactionUseCase,
    required DeleteDebtUseCase deleteDebtUseCase,
  }) : _getDebtDetailUseCase = getDebtDetailUseCase,
       _getDebtTransactionsUseCase = getDebtTransactionsUseCase,
       _deleteTransactionUseCase = deleteTransactionUseCase,
       _deleteDebtUseCase = deleteDebtUseCase,
       super(DebtDetailInitial()) {
    on<LoadDebtDetail>(_onLoadDebtDetail);
    on<DeleteDebtHistoryItem>(_onDeleteDebtHistoryItem);
    on<DeleteDebt>(_onDeleteDebt);
  }

  Future<void> _onLoadDebtDetail(
    LoadDebtDetail event,
    Emitter<DebtDetailState> emit,
  ) async {
    emit(DebtDetailLoading());
    try {
      final debt = await _getDebtDetailUseCase.execute(event.debtId);
      if (debt == null) {
        emit(const DebtDetailError('Data tidak ditemukan'));
        return;
      }

      final transactions = await _getDebtTransactionsUseCase.execute(
        event.debtId,
      );

      emit(DebtDetailLoaded(debt: debt, transactions: transactions));
    } catch (e) {
      emit(DebtDetailError('Gagal memuat detail: $e'));
    }
  }

  Future<void> _onDeleteDebtHistoryItem(
    DeleteDebtHistoryItem event,
    Emitter<DebtDetailState> emit,
  ) async {
    try {
      await _deleteTransactionUseCase.execute(event.transactionId);
      add(LoadDebtDetail(event.debtId));
    } catch (e) {
      emit(DebtDetailError('Gagal menghapus riwayat: $e'));
    }
  }

  Future<void> _onDeleteDebt(
    DeleteDebt event,
    Emitter<DebtDetailState> emit,
  ) async {
    try {
      await _deleteDebtUseCase.execute(event.debtId);
      emit(DebtDeletedSuccess());
    } catch (e) {
      emit(DebtDetailError('Gagal menghapus utang: $e'));
    }
  }
}
