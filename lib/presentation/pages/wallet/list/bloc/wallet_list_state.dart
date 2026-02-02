import 'package:equatable/equatable.dart';
import 'package:finance_app/domain/entities/wallet_entity.dart';

sealed class WalletListState extends Equatable {
  const WalletListState();

  @override
  List<Object?> get props => [];
}

class WalletListInitial extends WalletListState {
  const WalletListInitial();
}

class WalletListLoading extends WalletListState {
  const WalletListLoading();
}

class WalletListLoaded extends WalletListState {
  final List<WalletEntity> wallets;

  const WalletListLoaded(this.wallets);

  @override
  List<Object?> get props => [wallets];
}

class WalletListError extends WalletListState {
  final String message;
  const WalletListError(this.message);

  @override
  List<Object?> get props => [message];
}
