import 'package:equatable/equatable.dart';
import 'package:finance_app/domain/entities/category_entity.dart';

sealed class CategoryState extends Equatable {
  const CategoryState();

  @override
  List<Object?> get props => [];
}

final class CategoryInitial extends CategoryState {
  const CategoryInitial();
}

final class CategoryLoading extends CategoryState {
  const CategoryLoading();
}

final class CategoryLoaded extends CategoryState {
  final List<CategoryEntity> incomeCategories;
  final List<CategoryEntity> expenseCategories;

  const CategoryLoaded({
    required this.incomeCategories,
    required this.expenseCategories,
  });

  @override
  List<Object> get props => [incomeCategories, expenseCategories];

  CategoryLoaded copyWith({
    List<CategoryEntity>? incomeCategories,
    List<CategoryEntity>? expenseCategories,
  }) {
    return CategoryLoaded(
      incomeCategories: incomeCategories ?? this.incomeCategories,
      expenseCategories: expenseCategories ?? this.expenseCategories,
    );
  }
}

final class CategoryActionSuccess extends CategoryState {
  final String message;
  const CategoryActionSuccess(this.message);

  @override
  List<Object> get props => [message];
}

final class CategoryError extends CategoryState {
  final String message;
  const CategoryError(this.message);

  @override
  List<Object> get props => [message];
}
