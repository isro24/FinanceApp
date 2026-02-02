import 'package:collection/collection.dart';
import 'package:finance_app/core/services/global_event_bus.dart';
import 'package:finance_app/domain/usecases/transaction/add_transfer_usecase.dart';
import 'package:finance_app/domain/usecases/transaction/delete_transaction_usecase.dart';
import 'package:finance_app/domain/usecases/transaction/get_transaction_form_data_usecase.dart';
import 'package:finance_app/domain/usecases/transaction/save_transaction_usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'transaction_form_event.dart';
import 'transaction_form_state.dart';

class TransactionFormBloc
    extends Bloc<TransactionFormEvent, TransactionFormState> {
  final GetTransactionFormDataUseCase _getFormDataUseCase;
  final SaveTransactionUseCase _saveTransactionUseCase;
  final DeleteTransactionUseCase _deleteTransactionUseCase;
  final AddTransferUseCase _addTransferUseCase;

  TransactionFormBloc({
    required GetTransactionFormDataUseCase getFormDataUseCase,
    required SaveTransactionUseCase saveTransactionUseCase,
    required DeleteTransactionUseCase deleteTransactionUseCase,
    required AddTransferUseCase addTransferUseCase,
  }) : _getFormDataUseCase = getFormDataUseCase,
       _saveTransactionUseCase = saveTransactionUseCase,
       _deleteTransactionUseCase = deleteTransactionUseCase,
       _addTransferUseCase = addTransferUseCase,
       super(const TransactionFormInitial()) {
    on<LoadFormCategories>(_onLoadFormCategories);
    on<InitializeTransactionForm>(_onInitializeTransactionForm);
    on<SaveTransaction>(_onSaveTransaction);
    on<SaveTransferTransaction>(_onSaveTransferTransaction);
    on<DeleteFormTransaction>(_onDeleteFormTransaction);
  }

  Future<void> _onLoadFormCategories(
    LoadFormCategories event,
    Emitter<TransactionFormState> emit,
  ) async {
    try {
      final data = await _getFormDataUseCase.execute();
      final currentState = state;

      if (currentState is TransactionFormLoaded) {
        emit(
          currentState.copyWith(
            categories: data.categories,
            wallets: data.wallets,
          ),
        );
      } else {
        emit(
          TransactionFormLoaded(
            categories: data.categories,
            wallets: data.wallets,
          ),
        );
      }
    } catch (e) {
      emit(TransactionFormError('Gagal memuat kategori: $e'));
    }
  }

  Future<void> _onInitializeTransactionForm(
    InitializeTransactionForm event,
    Emitter<TransactionFormState> emit,
  ) async {
    emit(const TransactionFormLoading());
    try {
      final data = await _getFormDataUseCase.execute(transactionId: event.id);

      emit(
        TransactionFormLoaded(
          categories: data.categories,
          wallets: data.wallets,
          initialTransaction: data.initialTransaction,
          isSystemTransaction: data.isSystemTransaction,
          sourceWalletName: data.sourceWalletName,
          targetWalletName: data.targetWalletName,
        ),
      );
    } catch (e) {
      emit(TransactionFormError('Gagal menginisialisasi form: $e'));
    }
  }

  Future<void> _onSaveTransaction(
    SaveTransaction event,
    Emitter<TransactionFormState> emit,
  ) async {
    final currentState = state;
    if (currentState is TransactionFormLoaded) {
      emit(const TransactionFormLoading());
      try {
        await _saveTransactionUseCase.execute(event.transaction);
        GlobalEventBus.triggerTransactionUpdate();
        final msg = event.transaction.id == 0
            ? 'Transaksi berhasil disimpan'
            : 'Transaksi berhasil diperbarui';
        emit(TransactionFormActionSuccess(msg));
      } catch (e) {
        emit(TransactionFormError('Gagal menyimpan transaksi: $e'));
      }
    }
  }

  Future<void> _onSaveTransferTransaction(
    SaveTransferTransaction event,
    Emitter<TransactionFormState> emit,
  ) async {
    final currentState = state;
    if (currentState is TransactionFormLoaded) {
      emit(const TransactionFormLoading());
      try {
        final sourceWallet = currentState.wallets.firstWhereOrNull(
          (w) => w.id == event.sourceWalletId,
        );
        final targetWallet = currentState.wallets.firstWhereOrNull(
          (w) => w.id == event.targetWalletId,
        );

        await _addTransferUseCase.execute(
          amount: event.amount,
          date: event.date,
          note: event.note,
          sourceWalletId: event.sourceWalletId,
          targetWalletId: event.targetWalletId,
          sourceWalletName: sourceWallet?.name,
          targetWalletName: targetWallet?.name,
        );
        GlobalEventBus.triggerTransactionUpdate();
        emit(const TransactionFormActionSuccess('Transfer berhasil'));
      } catch (e) {
        emit(TransactionFormError('Gagal transfer: $e'));
      }
    }
  }

  Future<void> _onDeleteFormTransaction(
    DeleteFormTransaction event,
    Emitter<TransactionFormState> emit,
  ) async {
    emit(const TransactionFormLoading());
    try {
      await _deleteTransactionUseCase.execute(event.id);
      GlobalEventBus.triggerTransactionUpdate();
      emit(const TransactionFormActionSuccess('Transaksi berhasil dihapus'));
    } catch (e) {
      emit(TransactionFormError('Gagal menghapus transaksi: $e'));
    }
  }
}
