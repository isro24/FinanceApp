import 'package:finance_app/core/services/global_event_bus.dart';
import 'package:finance_app/domain/usecases/wallet/delete_wallet_usecase.dart';
import 'package:finance_app/domain/usecases/wallet/get_wallets_usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'wallet_list_event.dart';
import 'wallet_list_state.dart';

class WalletListBloc extends Bloc<WalletListEvent, WalletListState> {
  final GetWalletsUseCase _getWalletsUseCase;
  final DeleteWalletUseCase _deleteWalletUseCase;

  WalletListBloc({
    required GetWalletsUseCase getWalletsUseCase,
    required DeleteWalletUseCase deleteWalletUseCase,
  }) : _getWalletsUseCase = getWalletsUseCase,
       _deleteWalletUseCase = deleteWalletUseCase,
       super(const WalletListInitial()) {
    on<LoadWallets>(_onLoadWallets);
    on<DeleteWallet>(_onDeleteWallet);
  }

  Future<void> _onLoadWallets(
    LoadWallets event,
    Emitter<WalletListState> emit,
  ) async {
    emit(const WalletListLoading());
    try {
      final wallets = await _getWalletsUseCase.execute();
      final prefs = await SharedPreferences.getInstance();
      final isPrivacyMode = prefs.getBool('privacy_mode') ?? false;

      emit(WalletListLoaded(wallets, showBalance: !isPrivacyMode));
    } catch (e) {
      emit(WalletListError('Gagal memuat daftar dompet: $e'));
    }
  }

  Future<void> _onDeleteWallet(
    DeleteWallet event,
    Emitter<WalletListState> emit,
  ) async {
    try {
      await _deleteWalletUseCase.execute(event.id);
      GlobalEventBus.triggerWalletUpdate();
      add(const LoadWallets());
    } catch (e) {
      emit(WalletListError('Gagal menghapus dompet: $e'));
    }
  }
}
