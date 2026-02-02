enum TransactionType {
  income,
  expense,
  transfer;

  String get value => name;

  static TransactionType fromString(String value) {
    return TransactionType.values.firstWhere(
      (e) => e.name == value.toLowerCase(),
      orElse: () => TransactionType.expense,
    );
  }
}
