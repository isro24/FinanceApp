import 'package:finance_app/core/enums/transaction_type.dart';
import '../../domain/entities/transaction_entity.dart';

class TransactionModel {
  final int id;
  final int amount;
  final TransactionType type;
  final int categoryId;
  final DateTime date;
  final String? note;
  final int walletId;
  final int? debtId;
  final DateTime? createdAt;

  TransactionModel({
    required this.id,
    required this.amount,
    required this.type,
    required this.categoryId,
    required this.walletId,
    required this.date,
    this.note,
    this.debtId,
    this.createdAt,
  });

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as int,
      amount: map['amount'] as int,
      type: TransactionType.fromString(map['type'] as String),
      categoryId: map['category_id'] as int,
      walletId: map['wallet_id'] != null ? map['wallet_id'] as int : 1,
      date: DateTime.parse(map['date'] as String),
      note: map['note'] as String?,
      debtId: map['debt_id'] as int?,
      createdAt:
          map['created_at'] !=
              null
          ? DateTime.parse(map['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id == 0 ? null : id,
      'amount': amount,
      'type': type.value,
      'category_id': categoryId,
      'wallet_id': walletId,
      'date': date.toIso8601String(),
      'note': note,
      'debt_id': debtId,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  TransactionEntity toEntity() {
    return TransactionEntity(
      id: id,
      amount: amount,
      type: type,
      categoryId: categoryId,
      walletId: walletId,
      date: date,
      note: note,
      debtId: debtId,
    );
  }

  factory TransactionModel.fromEntity(TransactionEntity entity) {
    return TransactionModel(
      id: entity.id,
      amount: entity.amount,
      type: entity.type,
      categoryId: entity.categoryId,
      walletId: entity.walletId,
      date: entity.date,
      note: entity.note,
      debtId: entity.debtId,
    );
  }
}

extension TransactionEntityMapper on TransactionEntity {
  TransactionModel toModel() => TransactionModel.fromEntity(this);
}
