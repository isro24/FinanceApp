import 'package:equatable/equatable.dart';

abstract class WalletDetailEvent extends Equatable {
  const WalletDetailEvent();

  @override
  List<Object?> get props => [];
}

class LoadWalletDetail extends WalletDetailEvent {
  final int walletId;

  const LoadWalletDetail(this.walletId);

  @override
  List<Object?> get props => [walletId];
}

class DeleteWallet extends WalletDetailEvent {
  final int walletId;

  const DeleteWallet(this.walletId);

  @override
  List<Object?> get props => [walletId];
}
