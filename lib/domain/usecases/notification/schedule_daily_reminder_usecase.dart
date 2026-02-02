import 'package:finance_app/domain/repositories/notification_repository.dart';

class ScheduleDailyReminderUseCase {
  final NotificationRepository _repository;

  ScheduleDailyReminderUseCase(this._repository);

  Future<void> execute(int hour, int minute) {
    return _repository.scheduleDailyReminder(hour, minute);
  }
}
