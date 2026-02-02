import 'package:finance_app/core/services/global_event_bus.dart';
import 'package:finance_app/domain/usecases/wallet/delete_wallet_usecase.dart';
import 'package:finance_app/domain/usecases/wallet/get_wallet_by_id_usecase.dart';
import 'package:finance_app/domain/usecases/wallet/save_wallet_usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'wallet_form_event.dart';
import 'wallet_form_state.dart';

class WalletFormBloc extends Bloc<WalletFormEvent, WalletFormState> {
  final GetWalletByIdUseCase _getWalletByIdUseCase;
  final SaveWalletUseCase _saveWalletUseCase;
  final DeleteWalletUseCase _deleteWalletUseCase;

  WalletFormBloc({
    required GetWalletByIdUseCase getWalletByIdUseCase,
    required SaveWalletUseCase saveWalletUseCase,
    required DeleteWalletUseCase deleteWalletUseCase,
  }) : _getWalletByIdUseCase = getWalletByIdUseCase,
       _saveWalletUseCase = saveWalletUseCase,
       _deleteWalletUseCase = deleteWalletUseCase,
       super(const WalletFormInitial()) {
    on<InitializeWalletForm>(_onInitializeWalletForm);
    on<SaveWallet>(_onSaveWallet);
    on<DeleteWallet>(_onDeleteWallet);
  }

  Future<void> _onInitializeWalletForm(
    InitializeWalletForm event,
    Emitter<WalletFormState> emit,
  ) async {
    if (event.id != null) {
      emit(const WalletFormLoading());
      try {
        final wallet = await _getWalletByIdUseCase.execute(event.id!);
        emit(WalletFormLoaded(initialWallet: wallet));
      } catch (e) {
        emit(WalletFormError('Gagal memuat detail dompet: $e'));
      }
    } else {
      emit(const WalletFormLoaded());
    }
  }

  Future<void> _onSaveWallet(
    SaveWallet event,
    Emitter<WalletFormState> emit,
  ) async {
    emit(const WalletFormLoading());
    try {
      await _saveWalletUseCase.execute(event.wallet);
      GlobalEventBus.triggerWalletUpdate();
      final msg = event.wallet.id > 0
          ? 'Dompet berhasil diperbarui'
          : 'Dompet baru berhasil ditambahkan';
      emit(WalletFormActionSuccess(msg));
    } catch (e) {
      emit(WalletFormError('Gagal menyimpan dompet: $e'));
    }
  }

  Future<void> _onDeleteWallet(
    DeleteWallet event,
    Emitter<WalletFormState> emit,
  ) async {
    emit(const WalletFormLoading());
    try {
      await _deleteWalletUseCase.execute(event.id);
      GlobalEventBus.triggerWalletUpdate();
      emit(const WalletFormActionSuccess('Dompet berhasil dihapus'));
    } catch (e) {
      emit(WalletFormError('Gagal menghapus dompet: $e'));
    }
  }
}
