import 'package:equatable/equatable.dart';

sealed class DebtListEvent extends Equatable {
  const DebtListEvent();

  @override
  List<Object?> get props => [];
}

class LoadDebts extends DebtListEvent {
  final String query;
  final String sortOption;
  final String filterStatus;
  final String filterType;

  const LoadDebts({
    this.query = '',
    this.sortOption = 'newest',
    this.filterStatus = 'all',
    this.filterType = 'all',
  });

  @override
  List<Object?> get props => [query, sortOption, filterStatus, filterType];
}

class SearchDebts extends DebtListEvent {
  final String query;
  const SearchDebts(this.query);

  @override
  List<Object?> get props => [query];
}

class ChangeSort extends DebtListEvent {
  final String sortOption;
  const ChangeSort(this.sortOption);

  @override
  List<Object?> get props => [sortOption];
}

class ChangeFilterStatus extends DebtListEvent {
  final String filterStatus;
  const ChangeFilterStatus(this.filterStatus);

  @override
  List<Object?> get props => [filterStatus];
}

class UpdateDebtStatusEvent extends DebtListEvent {
  final int debtId;
  final bool isPaid;

  const UpdateDebtStatusEvent(this.debtId, this.isPaid);

  @override
  List<Object?> get props => [debtId, isPaid];
}
