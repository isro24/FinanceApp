import 'package:equatable/equatable.dart';
import 'package:finance_app/domain/entities/debt_entity.dart';

sealed class DebtFormEvent extends Equatable {
  const DebtFormEvent();

  @override
  List<Object?> get props => [];
}

class InitializeDebtForm extends DebtFormEvent {
  final int? id;
  const InitializeDebtForm({this.id});

  @override
  List<Object?> get props => [id];
}

class SaveDebt extends DebtFormEvent {
  final DebtEntity debt;
  const SaveDebt(this.debt);

  @override
  List<Object> get props => [debt];
}

class DeleteDebt extends DebtFormEvent {
  final int id;
  const DeleteDebt(this.id);

  @override
  List<Object> get props => [id];
}
