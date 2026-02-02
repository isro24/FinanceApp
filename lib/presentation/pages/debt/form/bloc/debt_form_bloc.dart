import 'package:finance_app/core/services/global_event_bus.dart';
import 'package:finance_app/domain/usecases/debt/delete_debt_usecase.dart';
import 'package:finance_app/domain/usecases/debt/get_debt_detail_usecase.dart';
import 'package:finance_app/domain/usecases/debt/save_debt_usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'debt_form_event.dart';
import 'debt_form_state.dart';

class DebtFormBloc extends Bloc<DebtFormEvent, DebtFormState> {
  final SaveDebtUseCase _saveDebtUseCase;
  final GetDebtDetailUseCase _getDebtDetailUseCase;
  final DeleteDebtUseCase _deleteDebtUseCase;

  DebtFormBloc({
    required SaveDebtUseCase saveDebtUseCase,
    required GetDebtDetailUseCase getDebtDetailUseCase,
    required DeleteDebtUseCase deleteDebtUseCase,
  }) : _saveDebtUseCase = saveDebtUseCase,
       _getDebtDetailUseCase = getDebtDetailUseCase,
       _deleteDebtUseCase = deleteDebtUseCase,
       super(const DebtFormInitial()) {
    on<InitializeDebtForm>(_onInitializeDebtForm);
    on<SaveDebt>(_onSaveDebt);
    on<DeleteDebt>(_onDeleteDebt);
  }

  Future<void> _onInitializeDebtForm(
    InitializeDebtForm event,
    Emitter<DebtFormState> emit,
  ) async {
    if (event.id != null) {
      emit(const DebtFormLoading());
      try {
        final debt = await _getDebtDetailUseCase.execute(event.id!);
        emit(DebtFormLoaded(initialDebt: debt));
      } catch (e) {
        emit(DebtFormError('Gagal memuat detail utang: $e'));
      }
    } else {
      emit(const DebtFormLoaded());
    }
  }

  Future<void> _onSaveDebt(SaveDebt event, Emitter<DebtFormState> emit) async {
    emit(const DebtFormLoading());
    try {
      await _saveDebtUseCase.execute(event.debt);
      GlobalEventBus.triggerDebtUpdate();
      GlobalEventBus.triggerTransactionUpdate();
      final msg = (event.debt.id == null || event.debt.id == 0)
          ? 'Catatan & Transaksi berhasil disimpan'
          : 'Catatan & Transaksi berhasil diperbarui';
      emit(DebtFormActionSuccess(msg));
    } catch (e) {
      emit(DebtFormError('Gagal menyimpan catatan: $e'));
    }
  }

  Future<void> _onDeleteDebt(
    DeleteDebt event,
    Emitter<DebtFormState> emit,
  ) async {
    emit(const DebtFormLoading());
    try {
      await _deleteDebtUseCase.execute(event.id);
      GlobalEventBus.triggerDebtUpdate();
      GlobalEventBus.triggerTransactionUpdate();
      emit(const DebtFormActionSuccess('Catatan berhasil dihapus'));
    } catch (e) {
      emit(DebtFormError('Gagal menghapus catatan: $e'));
    }
  }
}
