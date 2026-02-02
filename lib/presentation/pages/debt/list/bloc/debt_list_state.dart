import 'package:equatable/equatable.dart';
import 'package:finance_app/domain/entities/debt_entity.dart';

sealed class DebtListState extends Equatable {
  const DebtListState();

  @override
  List<Object?> get props => [];
}

final class DebtListInitial extends DebtListState {
  const DebtListInitial();
}

final class DebtListLoading extends DebtListState {
  const DebtListLoading();
}

final class DebtListLoaded extends DebtListState {
  final List<DebtEntity> debts;
  final double totalDebt;
  final double totalCredit;
  final String query;
  final String sortOption;
  final String filterStatus;

  const DebtListLoaded({
    required this.debts,
    required this.totalDebt,
    required this.totalCredit,
    this.query = '',
    this.sortOption = 'newest',
    this.filterStatus = 'all',
  });

  DebtListLoaded copyWith({
    List<DebtEntity>? debts,
    double? totalDebt,
    double? totalCredit,
    String? query,
    String? sortOption,
    String? filterStatus,
  }) {
    return DebtListLoaded(
      debts: debts ?? this.debts,
      totalDebt: totalDebt ?? this.totalDebt,
      totalCredit: totalCredit ?? this.totalCredit,
      query: query ?? this.query,
      sortOption: sortOption ?? this.sortOption,
      filterStatus: filterStatus ?? this.filterStatus,
    );
  }

  @override
  List<Object> get props => [
    debts,
    totalDebt,
    totalCredit,
    query,
    sortOption,
    filterStatus,
  ];
}

final class DebtListError extends DebtListState {
  final String message;
  const DebtListError(this.message);

  @override
  List<Object> get props => [message];
}
