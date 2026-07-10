import '../repositories/settings_repository.dart';

class UpdateNotifications {
  final SettingsRepository _repository;
  const UpdateNotifications(this._repository);

  Future<void> call({
    required bool reminders,
    required bool budgetAlerts,
    required bool goalReminders,
  }) {
    return _repository.updateNotificationPrefs(
      reminders: reminders,
      budgetAlerts: budgetAlerts,
      goalReminders: goalReminders,
    );
  }
}
