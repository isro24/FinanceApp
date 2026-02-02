enum DebtType {
  debt,
  credit;

  String get value => name;

  static DebtType fromString(String value) {
    return DebtType.values.firstWhere(
      (e) => e.name == value.toLowerCase(),
      orElse: () => DebtType.debt,
    );
  }
}
