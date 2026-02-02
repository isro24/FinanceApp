import 'package:finance_app/core/enums/transaction_type.dart';

class TransactionEntity {
  final int id;
  final int amount;
  final TransactionType type;
  final int categoryId;
  final DateTime date;
  final String? note;
  final int walletId;
  final int? debtId;

  TransactionEntity({
    required this.id,
    required this.amount,
    required this.type,
    required this.categoryId,
    required this.walletId,
    required this.date,
    this.note,
    this.debtId,
  });

  TransactionEntity copyWith({
    int? id,
    int? amount,
    TransactionType? type,
    int? categoryId,
    int? walletId,
    DateTime? date,
    String? note,
    int? debtId,
  }) {
    return TransactionEntity(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      walletId: walletId ?? this.walletId,
      date: date ?? this.date,
      note: note ?? this.note,
      debtId: debtId ?? this.debtId,
    );
  }
}
