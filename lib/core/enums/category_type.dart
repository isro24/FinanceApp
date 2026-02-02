enum CategoryType {
  income,
  expense;

  String get value => name;

  static CategoryType fromString(String value) {
    return CategoryType.values.firstWhere(
      (e) => e.name == value.toLowerCase(),
      orElse: () => CategoryType.expense,
    );
  }
}
