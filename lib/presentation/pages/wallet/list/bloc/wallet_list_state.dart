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
  final bool showBalance;

  const WalletListLoaded(this.wallets, {this.showBalance = true});

  @override
  List<Object?> get props => [wallets, showBalance];
}

class WalletListError extends WalletListState {
  final String message;
  const WalletListError(this.message);

  @override
  List<Object?> get props => [message];
}
