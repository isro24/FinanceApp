import 'package:finance_app/domain/repositories/notification_repository.dart';

class RequestNotificationPermissionUseCase {
  final NotificationRepository _repository;

  RequestNotificationPermissionUseCase(this._repository);

  Future<bool> execute() {
    return _repository.requestPermissions();
  }
}
