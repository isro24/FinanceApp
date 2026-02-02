import 'package:equatable/equatable.dart';

sealed class TransactionListEvent extends Equatable {
  const TransactionListEvent();

  @override
  List<Object?> get props => [];
}

class LoadTransactions extends TransactionListEvent {
  final String query;
  final DateTime? month;
  final DateTime? date;
  final String filterType;
  final String sortOption;

  const LoadTransactions({
    this.query = '',
    this.month,
    this.date,
    this.filterType = 'all',
    this.sortOption = 'date_desc',
  });

  @override
  List<Object?> get props => [query, month, date, filterType, sortOption];
}

class SearchTransactions extends TransactionListEvent {
  final String query;
  const SearchTransactions(this.query);

  @override
  List<Object> get props => [query];
}

class ChangeSort extends TransactionListEvent {
  final String sortOption;
  const ChangeSort(this.sortOption);

  @override
  List<Object> get props => [sortOption];
}

class DeleteTransaction extends TransactionListEvent {
  final int id;
  const DeleteTransaction(this.id);

  @override
  List<Object> get props => [id];
}
