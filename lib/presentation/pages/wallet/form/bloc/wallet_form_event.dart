import 'package:equatable/equatable.dart';
import 'package:finance_app/domain/entities/wallet_entity.dart';

sealed class WalletFormEvent extends Equatable {
  const WalletFormEvent();

  @override
  List<Object?> get props => [];
}

class InitializeWalletForm extends WalletFormEvent {
  final int? id;
  const InitializeWalletForm({this.id});

  @override
  List<Object?> get props => [id];
}

class SaveWallet extends WalletFormEvent {
  final WalletEntity wallet;
  const SaveWallet(this.wallet);

  @override
  List<Object?> get props => [wallet];
}

class DeleteWallet extends WalletFormEvent {
  final int id;
  const DeleteWallet(this.id);

  @override
  List<Object?> get props => [id];
}
