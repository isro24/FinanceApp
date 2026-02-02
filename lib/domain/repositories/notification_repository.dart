abstract class NotificationRepository {
  Future<void> init();
  Future<bool> requestPermissions();
  Future<void> scheduleDailyReminder(int hour, int minute);
  Future<void> cancelAll();
}
