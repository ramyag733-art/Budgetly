import '../repositories/settings_repository.dart';

class ExportBackup {
  final SettingsRepository _repository;
  const ExportBackup(this._repository);

  Future<String> call() {
    return _repository.exportBackup();
  }
}
