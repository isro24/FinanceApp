class BudgetEntity {
  final int id;
  final int categoryId;
  final int amount;
  final int spent;
  final int month;
  final int year;

  BudgetEntity({
    required this.id,
    required this.categoryId,
    required this.amount,
    this.spent = 0,
    required this.month,
    required this.year,
  });

  BudgetEntity copyWith({
    int? id,
    int? categoryId,
    int? amount,
    int? spent,
    int? month,
    int? year,
  }) {
    return BudgetEntity(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      amount: amount ?? this.amount,
      spent: spent ?? this.spent,
      month: month ?? this.month,
      year: year ?? this.year,
    );
  }
}
