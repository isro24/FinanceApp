import 'package:finance_app/domain/repositories/notification_repository.dart';

class CancelAllRemindersUseCase {
  final NotificationRepository _repository;

  CancelAllRemindersUseCase(this._repository);

  Future<void> execute() {
    return _repository.cancelAll();
  }
}
