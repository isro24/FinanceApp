import 'package:equatable/equatable.dart';
import 'package:finance_app/domain/entities/budget_entity.dart';

sealed class BudgetEvent extends Equatable {
  const BudgetEvent();

  @override
  List<Object?> get props => [];
}

class LoadBudgets extends BudgetEvent {
  final DateTime date;
  const LoadBudgets(this.date);

  @override
  List<Object> get props => [date];
}

class UpdateSelectedMonth extends BudgetEvent {
  final int monthOffset;
  const UpdateSelectedMonth(this.monthOffset);

  @override
  List<Object> get props => [monthOffset];
}

class SaveBudget extends BudgetEvent {
  final BudgetEntity budget;
  const SaveBudget(this.budget);

  @override
  List<Object> get props => [budget];
}

class DeleteBudget extends BudgetEvent {
  final int id;
  const DeleteBudget(this.id);

  @override
  List<Object> get props => [id];
}
