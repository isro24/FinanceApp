import 'package:equatable/equatable.dart';
import 'package:finance_app/domain/entities/wallet_entity.dart';

sealed class WalletFormState extends Equatable {
  const WalletFormState();

  @override
  List<Object?> get props => [];
}

class WalletFormInitial extends WalletFormState {
  const WalletFormInitial();
}

class WalletFormLoading extends WalletFormState {
  const WalletFormLoading();
}

class WalletFormLoaded extends WalletFormState {
  final WalletEntity? initialWallet;
  const WalletFormLoaded({this.initialWallet});

  @override
  List<Object?> get props => [initialWallet];
}

class WalletFormActionSuccess extends WalletFormState {
  final String message;
  const WalletFormActionSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class WalletFormError extends WalletFormState {
  final String message;
  const WalletFormError(this.message);

  @override
  List<Object?> get props => [message];
}
