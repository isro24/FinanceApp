import 'package:equatable/equatable.dart';

sealed class AnalyticEvent extends Equatable {
  const AnalyticEvent();

  @override
  List<Object?> get props => [];
}

class LoadAnalyticData extends AnalyticEvent {
  const LoadAnalyticData();
}

class ChangeAnalyticBudgetMonth extends AnalyticEvent {
  final DateTime month;
  const ChangeAnalyticBudgetMonth(this.month);

  @override
  List<Object> get props => [month];
}
