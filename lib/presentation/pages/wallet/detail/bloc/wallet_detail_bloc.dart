import 'package:finance_app/core/services/global_event_bus.dart';
import 'package:finance_app/domain/usecases/wallet/delete_wallet_usecase.dart';
import 'package:finance_app/domain/usecases/wallet/get_wallet_detail_usecase.dart';
import 'package:finance_app/presentation/pages/wallet/detail/bloc/wallet_detail_event.dart';
import 'package:finance_app/presentation/pages/wallet/detail/bloc/wallet_detail_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class WalletDetailBloc extends Bloc<WalletDetailEvent, WalletDetailState> {
  final GetWalletDetailUseCase _getWalletDetailUseCase;
  final DeleteWalletUseCase _deleteWalletUseCase;

  WalletDetailBloc({
    required GetWalletDetailUseCase getWalletDetailUseCase,
    required DeleteWalletUseCase deleteWalletUseCase,
  }) : _getWalletDetailUseCase = getWalletDetailUseCase,
       _deleteWalletUseCase = deleteWalletUseCase,
       super(WalletDetailInitial()) {
    on<LoadWalletDetail>(_onLoadWalletDetail);
    on<DeleteWallet>(_onDeleteWallet);
  }

  Future<void> _onLoadWalletDetail(
    LoadWalletDetail event,
    Emitter<WalletDetailState> emit,
  ) async {
    emit(WalletDetailLoading());
    try {
      final data = await _getWalletDetailUseCase.execute(event.walletId);
      if (data == null) {
        emit(const WalletDetailError('Dompet tidak ditemukan'));
        return;
      }

      emit(
        WalletDetailLoaded(
          wallet: data.wallet,
          transactions: data.transactions,
          categories: data.categories,
          totalIncome: data.totalIncome.toInt(),
          totalExpense: data.totalExpense.toInt(),
        ),
      );
    } catch (e) {
      emit(WalletDetailError('Gagal memuat detail dompet: $e'));
    }
  }

  Future<void> _onDeleteWallet(
    DeleteWallet event,
    Emitter<WalletDetailState> emit,
  ) async {
    try {
      await _deleteWalletUseCase.execute(event.walletId);
      GlobalEventBus.triggerWalletUpdate();
      emit(const WalletDetailActionSuccess('Dompet berhasil dihapus'));
    } catch (e) {
      emit(WalletDetailError('Gagal menghapus dompet: $e'));
    }
  }
}
