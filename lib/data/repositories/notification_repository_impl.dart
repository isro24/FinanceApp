import 'package:finance_app/data/datasources/local/notification_local_datasource.dart';
import 'package:finance_app/domain/repositories/notification_repository.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final NotificationLocalDataSource dataSource;

  NotificationRepositoryImpl({required this.dataSource});

  @override
  Future<void> init() {
    return dataSource.init();
  }

  @override
  Future<bool> requestPermissions() {
    return dataSource.requestPermissions();
  }

  @override
  Future<void> scheduleDailyReminder(int hour, int minute) {
    return dataSource.scheduleDailyReminder(hour, minute);
  }

  @override
  Future<void> cancelAll() {
    return dataSource.cancelAll();
  }
}
