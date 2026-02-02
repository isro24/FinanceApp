import 'package:equatable/equatable.dart';
import 'package:finance_app/domain/entities/debt_entity.dart';

sealed class DebtFormState extends Equatable {
  const DebtFormState();

  @override
  List<Object?> get props => [];
}

final class DebtFormInitial extends DebtFormState {
  const DebtFormInitial();
}

final class DebtFormLoading extends DebtFormState {
  const DebtFormLoading();
}

final class DebtFormLoaded extends DebtFormState {
  final DebtEntity? initialDebt;
  const DebtFormLoaded({this.initialDebt});

  @override
  List<Object?> get props => [initialDebt];
}

final class DebtFormActionSuccess extends DebtFormState {
  final String message;
  const DebtFormActionSuccess(this.message);

  @override
  List<Object> get props => [message];
}

final class DebtFormError extends DebtFormState {
  final String message;
  const DebtFormError(this.message);

  @override
  List<Object> get props => [message];
}
