import 'package:finance_app/core/enums/debt_type.dart';
import 'package:finance_app/domain/entities/debt_entity.dart';

class DebtModel {
  final int? id;
  final String title;
  final String personName;
  final int amount;
  final DateTime? dueDate;
  final DebtType type;
  final bool isPaid;
  final DateTime createdAt;

  DebtModel({
    this.id,
    required this.title,
    required this.personName,
    required this.amount,
    this.dueDate,
    required this.type,
    this.isPaid = false,
    required this.createdAt,
  });

  factory DebtModel.fromMap(Map<String, dynamic> map) {
    return DebtModel(
      id: map['id'],
      title: map['title'],
      personName: map['person_name'],
      amount: map['amount'],
      dueDate: map['due_date'] != null ? DateTime.parse(map['due_date']) : null,
      type: DebtType.fromString(map['type'] as String),
      isPaid: map['is_paid'] == 1,
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'person_name': personName,
      'amount': amount,
      'due_date': dueDate?.toIso8601String(),
      'type': type.value,
      'is_paid': isPaid ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  DebtEntity toEntity() {
    return DebtEntity(
      id: id,
      title: title,
      personName: personName,
      amount: amount,
      dueDate: dueDate,
      type: type,
      isPaid: isPaid,
      createdAt: createdAt,
    );
  }

  factory DebtModel.fromEntity(DebtEntity entity) {
    return DebtModel(
      id: entity.id,
      title: entity.title,
      personName: entity.personName,
      amount: entity.amount,
      dueDate: entity.dueDate,
      type: entity.type,
      isPaid: entity.isPaid,
      createdAt: entity.createdAt,
    );
  }
}

extension DebtEntityMapper on DebtEntity {
  DebtModel toModel() => DebtModel.fromEntity(this);
}
