import 'package:equatable/equatable.dart';

sealed class WalletListEvent extends Equatable {
  const WalletListEvent();

  @override
  List<Object?> get props => [];
}

class LoadWallets extends WalletListEvent {
  const LoadWallets();
}

class DeleteWallet extends WalletListEvent {
  final int id;
  const DeleteWallet(this.id);

  @override
  List<Object?> get props => [id];
}
