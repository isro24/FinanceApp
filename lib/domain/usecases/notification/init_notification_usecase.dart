import 'package:finance_app/domain/repositories/notification_repository.dart';

class InitNotificationUseCase {
  final NotificationRepository _repository;

  InitNotificationUseCase(this._repository);

  Future<void> execute() {
    return _repository.init();
  }
}
