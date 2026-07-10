import '../repositories/settings_repository.dart';

class ResetApplication {
  final SettingsRepository _repository;
  const ResetApplication(this._repository);

  Future<void> call() {
    return _repository.resetApplication();
  }
}
