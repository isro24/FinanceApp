import 'package:finance_app/domain/entities/budget_entity.dart';

class BudgetModel {
  final int id;
  final int categoryId;
  final int amount;
  final int spent;
  final int month;
  final int year;

  BudgetModel({
    required this.id,
    required this.categoryId,
    required this.amount,
    this.spent = 0,
    required this.month,
    required this.year,
  });

  factory BudgetModel.fromMap(Map<String, dynamic> map) {
    return BudgetModel(
      id: map['id'],
      categoryId: map['category_id'],
      amount: map['amount'],
      spent: map['spent'] ?? 0,
      month: map['month'],
      year: map['year'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id == 0 ? null : id,
      'category_id': categoryId,
      'amount': amount,
      'month': month,
      'year': year,
    };
  }

  BudgetEntity toEntity() {
    return BudgetEntity(
      id: id,
      categoryId: categoryId,
      amount: amount,
      spent: spent,
      month: month,
      year: year,
    );
  }

  factory BudgetModel.fromEntity(BudgetEntity entity) {
    return BudgetModel(
      id: entity.id,
      categoryId: entity.categoryId,
      amount: entity.amount,
      spent: entity.spent,
      month: entity.month,
      year: entity.year,
    );
  }
}

extension BudgetEntityMapper on BudgetEntity {
  BudgetModel toModel() => BudgetModel.fromEntity(this);
}
