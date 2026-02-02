import 'package:finance_app/core/enums/debt_type.dart';

class DebtEntity {
  final int? id;
  final String title;
  final String personName;
  final int amount;
  final DateTime? dueDate;
  final DebtType type;
  final bool isPaid;
  final DateTime createdAt;

  DebtEntity({
    this.id,
    required this.title,
    required this.personName,
    required this.amount,
    this.dueDate,
    required this.type,
    this.isPaid = false,
    required this.createdAt,
  });

  DebtEntity copyWith({
    int? id,
    String? title,
    String? personName,
    int? amount,
    DateTime? dueDate,
    DebtType? type,
    bool? isPaid,
    DateTime? createdAt,
  }) {
    return DebtEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      personName: personName ?? this.personName,
      amount: amount ?? this.amount,
      dueDate: dueDate ?? this.dueDate,
      type: type ?? this.type,
      isPaid: isPaid ?? this.isPaid,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
