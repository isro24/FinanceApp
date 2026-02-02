import 'package:finance_app/domain/entities/transaction_entity.dart';
import 'package:finance_app/domain/events/domain_event.dart';

sealed class TransactionEvent extends DomainEvent {
  TransactionEvent();
}

class TransactionCreated extends TransactionEvent {
  final TransactionEntity transaction;
  TransactionCreated(this.transaction);
}

class TransactionUpdated extends TransactionEvent {
  final TransactionEntity transaction;
  TransactionUpdated(this.transaction);
}

class TransactionDeleted extends TransactionEvent {
  final int transactionId;
  TransactionDeleted(this.transactionId);
}
